# Habiton Synchronization Specification

This document describes the synchronization architecture, data flow, and conflict resolution strategies used in the Habiton ecosystem (iOS Client and NestJS Backend).

## 1. Overview
The sync system is designed to support an **offline-first** experience, ensuring that users can interact with the app without an internet connection. Data is synchronized across devices (e.g., iPhone, iPad) eventually consistent, using a central backend as the source of truth.

## 2. Core Concepts

### 2.1. Entities
The following entities are synchronized:
- **Habits**: Definitions of habits (title, frequency, etc.).
- **Habit Completions**: Records of completing a habit on a specific date.
- **Challenges**: Definitions of challenges.
- **Challenge Completions**: Records of completing a challenge on a specific date.

### 2.2. Identification
- **UUIDs**: All entities use UUIDs (strings) as primary keys (`id`).
- **Composite Keys (Logical Uniqueness)**:
    - Completions are logically unique by `(habitId/challengeId, date, userId)`.
    - The backend enforces this uniqueness via database constraints.

### 2.3. Timestamps
- `updatedAt`: Critical for conflict resolution (Last-Write-Wins).
- `deletedAt` / `isDeleted`: Used for **Soft Deletes**. Records are never physically removed from the database during normal sync to ensure deletion propagates to other devices.

---

## 3. Sync Flow

The synchronization process is initiated by the client and consists of two phases: **Push** and **Pull**.

### 3.1. Pull (Server -> Client)
The client requests updates from the server that have occurred since its last sync.

- **Endpoint**: `POST /sync/pull`
- **Request**:
  ```json
  {
    "lastSyncedAt": "2023-10-27T10:00:00Z"
  }
  ```
- **Server Logic**:
  - Queries all entities where `updatedAt > lastSyncedAt`.
  - **Optimization**: For completions, typically only recent history (e.g., "today") or changed records are sent to minimize payload, depending on implementation.
- **Response**: List of created/updated/deleted entities.
  ```json
  {
    "habits": [...],
    "habitCompletions": [...]
  }
  ```
- **Client Handling**: Upserts local records.

### 3.2. Push (Client -> Server)
The client sends its local changes (created, updated, or soft-deleted records) to the server.

- **Endpoint**: `POST /sync/push`
- **Request**:
  ```json
  {
    "habits": [...],
    "habitCompletions": [...]
  }
  ```
- **Server Logic**:
  - Iterates through incoming entities.
  - Checks for conflicts (see Section 4).
  - Persists accepted changes.
  - Returns a list of conflicts for the client to resolve.

---

## 4. Conflict Resolution Strategy

The system uses a **Last-Write-Wins (LWW)** strategy with **Server ID Preservation**.

### 4.1. The "Race Condition" Problem
Since multiple devices can mark the same habit as completed on the same day (e.g., Device A offline, Device B online), both might generate a new Completion record with **different local IDs**.
To prevent duplicates, the backend enforces a unique constraint on `(habitId, date, userId)`.

### 4.2. Resolution Logic (Server-Side)

When the server receives an entity `Incoming` from the Client:

1.  **Check for Existence**:
    - Does an entity with the same `id` exist?
    - Does an entity with the same **Logical Key** (`habitId` + `date` + `userId`) exist?

2.  **Scenario A: No Conflict**
    - **Condition**: No existing record found by ID or Logical Key.
    - **Action**: Insert `Incoming`.
    - **Result**: `Accepted`.

3.  **Scenario B: Logical Conflict (Duplicate Completion)**
    - **Condition**: A record `Existing` exists with the same Logical Key (Habit X, Date Y) but a **different ID** than `Incoming`.
    
    *Sub-case B1: Client is Newer (Update)*
    - **Condition**: `Incoming.updatedAt > Existing.updatedAt`
    - **Action**: 
        1. **Update** `Existing` in the DB with fields from `Incoming` (e.g., `isCompleted`, `updatedAt`).
        2. **Preserve** `Existing.id` (Server ID).
        3. **Reject** `Incoming.id`.
    - **Response**: Return `Conflict` with `resolution: 'server_wins'`. The payload contains the **Server ID** combined with the **Newer Data**.
    - **Client Side**: Client deletes its local entity (`Incoming.id`) and replaces it with the server entity (`Existing.id`).

    *Sub-case B2: Client is Older (Stale)*
    - **Condition**: `Incoming.updatedAt <= Existing.updatedAt`
    - **Action**: Ignore `Incoming`.
    - **Response**: Return `Conflict` with `resolution: 'server_wins'`. Payload contains `Existing` (Server Data).
    - **Client Side**: Client adopts Server Data.

### 4.3. Code Example (Conceptual)

```typescript
// Server-side pseudocode
if (incoming.updatedAt > existing.updatedAt) {
    // 1. Update existing DB record
    await repo.update({ id: existing.id }, { ...incomingData });
    
    // 2. Tell client to swap IDs
    return Conflict({
        oldId: incoming.id,
        newEntity: { ...existing, ...incomingData } // Server ID + Client Data
    });
} else {
    // 1. Ignore incoming
    return Conflict({
        oldId: incoming.id,
        newEntity: existing // Server ID + Server Data
    });
}
```

## 5. Edge Case Handling

### 5.1. Concurrent Requests
If two requests hit the server simultaneously for the same new completion:
1.  Both checks might pass as "does not exist".
2.  Database **Unique Constraint** (`UNIQUE(habitId, date, userId)`) catches the second insert.
3.  The service catches the `SQLITE_CONSTRAINT` error.
4.  **Retry Logic**: The service waits briefly (polling) for the first transaction to commit, then re-fetches the now-existing entity.
5.  It proceeds to standard Conflict Resolution (Section 4.2), treating it as a Logical Conflict.

## 6. Future Considerations
- **Audit Logs**: Currently not implemented.
- **Batching**: Large sync payloads might need pagination.
