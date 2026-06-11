import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository, Not, ObjectLiteral } from 'typeorm';
import { Habit } from './entities/habit.entity';
import { HabitCompletion } from './entities/habit-completion.entity';
import { Challenge } from './entities/challenge.entity';
import { ChallengeCompletion } from './entities/challenge-completion.entity';
import { SyncDto, PushSyncResponseDto, PullSyncResponseDto, SyncPullRequestDto } from './dto/sync.dto';

@Injectable()
export class SyncService {
  constructor(
    @InjectRepository(Habit)
    private habitRepository: Repository<Habit>,
    @InjectRepository(HabitCompletion)
    private completionRepository: Repository<HabitCompletion>,
    @InjectRepository(Challenge)
    private challengeRepository: Repository<Challenge>,
    @InjectRepository(ChallengeCompletion)
    private challengeCompletionRepository: Repository<ChallengeCompletion>,
  ) {}

  async pull(pullDto: SyncPullRequestDto): Promise<PullSyncResponseDto> {
    try {
      const { 
        userId, 
        habits: clientHabits = [], 
        habitCompletions: clientCompletions = [],
        challenges: clientChallenges = [],
        challengeCompletions: clientChallengeCompletions = []
      } = pullDto;
      console.log(`SyncService: Pulling changes for user ${userId}`);
      
      // 1. Fetch all server data for user
      const serverHabits = await this.habitRepository.find({ where: { userId } });
      const serverCompletions = await this.completionRepository.find({ where: { userId } });
      const serverChallenges = await this.challengeRepository.find({ where: { userId } });
      const serverChallengeCompletions = await this.challengeCompletionRepository.find({ where: { userId } });

      const responseHabits: Habit[] = [];
      const responseCompletions: HabitCompletion[] = [];
      const responseChallenges: Challenge[] = [];
      const responseChallengeCompletions: ChallengeCompletion[] = [];

      // 2. Process Habits
      const today = new Date().toLocaleDateString('en-US', { weekday: 'short' });
      const clientHabitMap = new Map<string, string>(clientHabits.map(h => [h.id, h.updatedAt]));

      for (const serverHabit of serverHabits) {
        const isForToday = serverHabit.activeDays.includes(today) && !serverHabit.isDeleted;
        const clientVersion = clientHabitMap.get(serverHabit.id);

        if (isForToday) {
          if (!clientVersion) {
            responseHabits.push(serverHabit);
          } else {
            if (new Date(serverHabit.updatedAt) > new Date(clientVersion as string)) {
              responseHabits.push(serverHabit);
            }
          }
        } else {
          if (clientVersion) {
            // Client thinks it's for today, but it's not -> Send update (so client removes/updates it)
            responseHabits.push(serverHabit);
          }
        }
      }

      // 3. Process Habit Completions
      const todayDate = new Date().toISOString().split('T')[0];
      const clientCompletionMap = new Map<string, string>(clientCompletions.map(c => [c.id, c.updatedAt]));

      for (const serverCompletion of serverCompletions) {
        const isForToday = serverCompletion.date === todayDate && !serverCompletion.isDeleted;
        const clientVersion = clientCompletionMap.get(serverCompletion.id);

        if (isForToday) {
          if (!clientVersion) {
            responseCompletions.push(serverCompletion);
          } else {
            if (new Date(serverCompletion.updatedAt) > new Date(clientVersion as string)) {
              responseCompletions.push(serverCompletion);
            }
          }
        } else {
          if (clientVersion) {
            responseCompletions.push(serverCompletion);
          }
        }
      }

      // 4. Process Challenges (all non-deleted challenges, no active days filtering)
      const clientChallengeMap = new Map<string, string>(clientChallenges.map(c => [c.id, c.updatedAt]));

      for (const serverChallenge of serverChallenges) {
        const clientVersion = clientChallengeMap.get(serverChallenge.id);

        if (!serverChallenge.isDeleted) {
          if (!clientVersion) {
            responseChallenges.push(serverChallenge);
          } else {
            if (new Date(serverChallenge.updatedAt) > new Date(clientVersion as string)) {
              responseChallenges.push(serverChallenge);
            }
          }
        } else {
          if (clientVersion) {
            responseChallenges.push(serverChallenge);
          }
        }
      }

      // 5. Process Challenge Completions (today only, like habit completions)
      const clientChallengeCompletionMap = new Map<string, string>(clientChallengeCompletions.map(c => [c.id, c.updatedAt]));

      for (const serverChallengeCompletion of serverChallengeCompletions) {
        const isForToday = serverChallengeCompletion.date === todayDate && !serverChallengeCompletion.isDeleted;
        const clientVersion = clientChallengeCompletionMap.get(serverChallengeCompletion.id);

        if (isForToday) {
          if (!clientVersion) {
            responseChallengeCompletions.push(serverChallengeCompletion);
          } else {
            if (new Date(serverChallengeCompletion.updatedAt) > new Date(clientVersion as string)) {
              responseChallengeCompletions.push(serverChallengeCompletion);
            }
          }
        } else {
          if (clientVersion) {
            responseChallengeCompletions.push(serverChallengeCompletion);
          }
        }
      }

      console.log(`SyncService: Returning ${responseHabits.length} habits, ${responseCompletions.length} completions, ${responseChallenges.length} challenges, ${responseChallengeCompletions.length} challenge completions`);

      return {
        timestamp: new Date().toISOString(),
        habits: responseHabits,
        habitCompletions: responseCompletions,
        challenges: responseChallenges,
        challengeCompletions: responseChallengeCompletions,
      };
    } catch (error) {
      console.error('SyncService: Pull failed', error);
      throw error;
    }
  }

  async push(syncDto: SyncDto): Promise<PushSyncResponseDto> {
    try {
      const { 
        userId, 
        habits = [], 
        habitCompletions = [],
        challenges = [],
        challengeCompletions = []
      } = syncDto;
      console.log(`SyncService: Pushing changes for user ${userId}: ${habits.length} habits, ${habitCompletions.length} completions, ${challenges.length} challenges, ${challengeCompletions.length} challenge completions`);
      
      const conflicts: any[] = [];
      const accepted: any[] = [];

      // Process Habits
      for (const habit of habits) {
        const existing = await this.habitRepository.findOne({ where: { id: habit.id } });

        if (!existing) {
          await this.habitRepository.save({
            id: habit.id,
            userId: userId,
            title: habit.title,
            description: habit.description ?? null,
            order: habit.order,
            activeDays: habit.activeDays,
            createdAt: habit.createdAt,
            updatedAt: habit.updatedAt,
            isDeleted: habit.isDeleted,
            deletedAt: habit.deletedAt ?? null,
          });
          accepted.push({ entityType: 'Habit', entityId: habit.id });
        } else {
          if (new Date(habit.updatedAt) > new Date(existing.updatedAt)) {
            await this.habitRepository.save({
              id: habit.id,
              userId: userId,
              title: habit.title,
              description: habit.description ?? null,
              order: habit.order,
              activeDays: habit.activeDays,
              createdAt: habit.createdAt,
              updatedAt: habit.updatedAt,
              isDeleted: habit.isDeleted,
              deletedAt: habit.deletedAt ?? null,
            });
            accepted.push({ entityType: 'Habit', entityId: habit.id });
          } else {
            const { userId, ...habitEntity } = existing;
            conflicts.push({
              entityType: 'Habit',
              entityId: habit.id,
              clientUpdatedAt: habit.updatedAt,
              serverUpdatedAt: existing.updatedAt,
              resolution: 'server_wins',
              entity: habitEntity,
            });
          }
        }
      }

      // Process Habit Completions
      for (const completion of habitCompletions) {
        try {
          const existingById = await this.completionRepository.findOne({ where: { id: completion.id } });

          const existingByCompositeKey = await this.completionRepository.findOne({
            where: {
              habitId: completion.habitId,
              date: completion.date,
              userId: userId,
              id: Not(completion.id)
            }
          });

          if (existingByCompositeKey) {
            const incomingUpdatedAt = new Date(completion.updatedAt);
            const existingUpdatedAt = new Date(existingByCompositeKey.updatedAt);

            if (incomingUpdatedAt > existingUpdatedAt) {
              // The incoming data is newer, but we must preserve the Server ID.
              // UPDATE the existing entity with the new data.
              await this.completionRepository.update(
                 { id: existingByCompositeKey.id },
                 {
                     isCompleted: completion.isCompleted,
                     updatedAt: completion.updatedAt,
                     isDeleted: completion.isDeleted,
                     deletedAt: completion.deletedAt ?? null,
                 }
              );

              // Return CONFLICT so the client knows to replace its ID with the Server ID
              const updatedEntity = {
                 ...existingByCompositeKey,
                 isCompleted: completion.isCompleted,
                 updatedAt: completion.updatedAt,
                 isDeleted: completion.isDeleted,
                 deletedAt: completion.deletedAt ?? null
              };
              const { userId, ...safeEntity } = updatedEntity;

              conflicts.push({
                 entityType: 'HabitCompletion',
                 entityId: completion.id, // Client's ID (loser)
                 clientUpdatedAt: completion.updatedAt,
                 serverUpdatedAt: existingByCompositeKey.updatedAt,
                 resolution: 'server_wins',
                 entity: safeEntity, // Data to adopt (Server ID + New Content)
              });
            } else {
              const { userId, ...completionEntity } = existingByCompositeKey;
              conflicts.push({
                entityType: 'HabitCompletion',
                entityId: completion.id,
                clientUpdatedAt: completion.updatedAt,
                serverUpdatedAt: existingByCompositeKey.updatedAt,
                resolution: 'server_wins',
                entity: completionEntity,
              });
            }
          } else {
            if (!existingById) {
              await this.completionRepository.save({
                id: completion.id,
                userId: userId,
                habitId: completion.habitId,
                date: completion.date,
                isCompleted: completion.isCompleted,
                createdAt: completion.createdAt,
                updatedAt: completion.updatedAt,
                isDeleted: completion.isDeleted,
                deletedAt: completion.deletedAt ?? null,
              });
              accepted.push({ entityType: 'HabitCompletion', entityId: completion.id });
            } else {
              if (new Date(completion.updatedAt) > new Date(existingById.updatedAt)) {
                await this.completionRepository.save({
                  id: completion.id,
                  userId: userId,
                  habitId: completion.habitId,
                  date: completion.date,
                  isCompleted: completion.isCompleted,
                  createdAt: completion.createdAt,
                  updatedAt: completion.updatedAt,
                  isDeleted: completion.isDeleted,
                  deletedAt: completion.deletedAt ?? null,
                });
                accepted.push({ entityType: 'HabitCompletion', entityId: completion.id });
              } else {
                const { userId, ...completionEntity } = existingById;
                conflicts.push({
                  entityType: 'HabitCompletion',
                  entityId: completion.id,
                  clientUpdatedAt: completion.updatedAt,
                  serverUpdatedAt: existingById.updatedAt,
                  resolution: 'server_wins',
                  entity: completionEntity,
                });
              }
            }
          }
        } catch (error: any) {
          if (error.code === 'SQLITE_CONSTRAINT' || error.code === '23505' || (error.message && error.message.includes('UNIQUE constraint failed')) || (error.driverError && error.driverError.code === 'SQLITE_CONSTRAINT')) {
            // Race condition hit: Another completion was inserted for this habit/date/user while we were processing
            // Re-fetch the conflicting entity (it must exist now) and resolve conflict
            let conflictEntity = await this.completionRepository.findOne({
              where: {
                habitId: completion.habitId,
                date: completion.date,
                userId: userId
              }
            });

            if (!conflictEntity) {
               conflictEntity = await this._waitForEntity(this.completionRepository, {
                  habitId: completion.habitId,
                  date: completion.date,
                  userId: userId
               });
            }

            if (conflictEntity) {
               const incomingUpdatedAt = new Date(completion.updatedAt);
               const existingUpdatedAt = new Date(conflictEntity.updatedAt);

               if (incomingUpdatedAt > existingUpdatedAt) {
                 // The incoming data is newer, but we must preserve the Server ID to avoid orphans on other devices.
                 // UPDATE the existing entity with the new data.
                 
                 await this.completionRepository.update(
                    { id: conflictEntity.id },
                    {
                        isCompleted: completion.isCompleted,
                        updatedAt: completion.updatedAt,
                        // We do NOT update created_at usually, or maybe we do if the "new" one is the source of truth? 
                        // Usually preserve server created_at, update modification fields.
                        // Assuming completion structure, update relevant fields:
                        isDeleted: completion.isDeleted,
                        deletedAt: completion.deletedAt ?? null,
                    }
                 );

                 // Return CONFLICT so the client knows to replace its ID (completion.id) with the Server ID (conflictEntity.id)
                 // Construct the "winner" entity which is the server entity (ID A) but with the new values we just applied.
                 const updatedEntity = {
                    ...conflictEntity,
                    isCompleted: completion.isCompleted,
                    updatedAt: completion.updatedAt,
                    isDeleted: completion.isDeleted,
                    deletedAt: completion.deletedAt ?? null
                 };
                 const { userId, ...safeEntity } = updatedEntity; // remove userId from response if needed/consistent

                 conflicts.push({
                    entityType: 'HabitCompletion',
                    entityId: completion.id, // The ID the client sent (loser ID)
                    clientUpdatedAt: completion.updatedAt,
                    serverUpdatedAt: conflictEntity.updatedAt, // Technically previous time, but resolution is server_wins
                    resolution: 'server_wins', // "Server Wins" in terms of ID authority
                    entity: safeEntity, // The data the client should adopt
                 });
               } else {
                 const { userId, ...completionEntity } = conflictEntity;
                 conflicts.push({
                    entityType: 'HabitCompletion',
                    entityId: completion.id,
                    clientUpdatedAt: completion.updatedAt,
                    serverUpdatedAt: conflictEntity.updatedAt,
                    resolution: 'server_wins',
                    entity: completionEntity,
                 });
               }
            } else {
               // Should not happen if it was a unique constraint violation
               console.error('Values: ', { habitId: completion.habitId, date: completion.date, userId: userId });
               console.error('SyncService: Unique constraint violation but entity not found', error);
               throw error;
            }
          } else {
            throw error;
          }
        }
      }

      // Process Challenges
      for (const challenge of challenges) {
        const existing = await this.challengeRepository.findOne({ where: { id: challenge.id } });

        if (!existing) {
          await this.challengeRepository.save({
            id: challenge.id,
            userId: userId,
            title: challenge.title,
            description: challenge.description ?? null,
            order: challenge.order,
            days: challenge.days,
            createdAt: challenge.createdAt,
            updatedAt: challenge.updatedAt,
            isDeleted: challenge.isDeleted,
            deletedAt: challenge.deletedAt ?? null,
          });
          accepted.push({ entityType: 'Challenge', entityId: challenge.id });
        } else {
          if (new Date(challenge.updatedAt) > new Date(existing.updatedAt)) {
            await this.challengeRepository.save({
              id: challenge.id,
              userId: userId,
              title: challenge.title,
              description: challenge.description ?? null,
              order: challenge.order,
              days: challenge.days,
              createdAt: challenge.createdAt,
              updatedAt: challenge.updatedAt,
              isDeleted: challenge.isDeleted,
              deletedAt: challenge.deletedAt ?? null,
            });
            accepted.push({ entityType: 'Challenge', entityId: challenge.id });
          } else {
            const { userId, ...challengeEntity } = existing;
            conflicts.push({
              entityType: 'Challenge',
              entityId: challenge.id,
              clientUpdatedAt: challenge.updatedAt,
              serverUpdatedAt: existing.updatedAt,
              resolution: 'server_wins',
              entity: challengeEntity,
            });
          }
        }
      }

      // Process Challenge Completions
      for (const completion of challengeCompletions) {
        try {
          const existingById = await this.challengeCompletionRepository.findOne({ where: { id: completion.id } });

          const existingByCompositeKey = await this.challengeCompletionRepository.findOne({
            where: {
              challengeId: completion.challengeId,
              date: completion.date,
              userId: userId,
              id: Not(completion.id)
            }
          });

          if (existingByCompositeKey) {
            const incomingUpdatedAt = new Date(completion.updatedAt);
            const existingUpdatedAt = new Date(existingByCompositeKey.updatedAt);

            if (incomingUpdatedAt > existingUpdatedAt) {
              // The incoming data is newer. Update existing entity (preserve ID).
              await this.challengeCompletionRepository.update(
                 { id: existingByCompositeKey.id },
                 {
                     isCompleted: completion.isCompleted,
                     updatedAt: completion.updatedAt,
                     isDeleted: completion.isDeleted,
                     deletedAt: completion.deletedAt ?? null,
                 }
              );

              const updatedEntity = {
                 ...existingByCompositeKey,
                 isCompleted: completion.isCompleted,
                 updatedAt: completion.updatedAt,
                 isDeleted: completion.isDeleted,
                 deletedAt: completion.deletedAt ?? null
              };
              const { userId, ...safeEntity } = updatedEntity;

              conflicts.push({
                 entityType: 'ChallengeCompletion',
                 entityId: completion.id,
                 clientUpdatedAt: completion.updatedAt,
                 serverUpdatedAt: existingByCompositeKey.updatedAt,
                 resolution: 'server_wins',
                 entity: safeEntity,
              });
            } else {
              const { userId, ...completionEntity } = existingByCompositeKey;
              conflicts.push({
                entityType: 'ChallengeCompletion',
                entityId: completion.id,
                clientUpdatedAt: completion.updatedAt,
                serverUpdatedAt: existingByCompositeKey.updatedAt,
                resolution: 'server_wins',
                entity: completionEntity,
              });
            }
          } else {
            if (!existingById) {
              await this.challengeCompletionRepository.save({
                id: completion.id,
                userId: userId,
                challengeId: completion.challengeId,
                date: completion.date,
                isCompleted: completion.isCompleted,
                createdAt: completion.createdAt,
                updatedAt: completion.updatedAt,
                isDeleted: completion.isDeleted,
                deletedAt: completion.deletedAt ?? null,
              });
              accepted.push({ entityType: 'ChallengeCompletion', entityId: completion.id });
            } else {
              if (new Date(completion.updatedAt) > new Date(existingById.updatedAt)) {
                await this.challengeCompletionRepository.save({
                  id: completion.id,
                  userId: userId,
                  challengeId: completion.challengeId,
                  date: completion.date,
                  isCompleted: completion.isCompleted,
                  createdAt: completion.createdAt,
                  updatedAt: completion.updatedAt,
                  isDeleted: completion.isDeleted,
                  deletedAt: completion.deletedAt ?? null,
                });
                accepted.push({ entityType: 'ChallengeCompletion', entityId: completion.id });
              } else {
                const { userId, ...completionEntity } = existingById;
                conflicts.push({
                  entityType: 'ChallengeCompletion',
                  entityId: completion.id,
                  clientUpdatedAt: completion.updatedAt,
                  serverUpdatedAt: existingById.updatedAt,
                  resolution: 'server_wins',
                  entity: completionEntity,
                });
              }
            }
          }
        } catch (error: any) {
             if (error.code === 'SQLITE_CONSTRAINT' || error.code === '23505' || (error.message && error.message.includes('UNIQUE constraint failed')) || (error.driverError && error.driverError.code === 'SQLITE_CONSTRAINT')) {
             // Race condition hit: Another completion was inserted for this challenge/date/user while we were processing
            // Re-fetch the conflicting entity
            let conflictEntity = await this.challengeCompletionRepository.findOne({
              where: {
                challengeId: completion.challengeId,
                date: completion.date,
                userId: userId
              }
            });

            if (!conflictEntity) {
               conflictEntity = await this._waitForEntity(this.challengeCompletionRepository, {
                  challengeId: completion.challengeId,
                  date: completion.date,
                  userId: userId
               });
            }

            if (conflictEntity) {
               const incomingUpdatedAt = new Date(completion.updatedAt);
               const existingUpdatedAt = new Date(conflictEntity.updatedAt);

               if (incomingUpdatedAt > existingUpdatedAt) {
                 // The incoming data is newer. Update existing entity (preserve ID).
                 
                 await this.challengeCompletionRepository.update(
                    { id: conflictEntity.id },
                    {
                        isCompleted: completion.isCompleted,
                        updatedAt: completion.updatedAt,
                        isDeleted: completion.isDeleted,
                        deletedAt: completion.deletedAt ?? null,
                    }
                 );

                 const updatedEntity = {
                    ...conflictEntity,
                    isCompleted: completion.isCompleted,
                    updatedAt: completion.updatedAt,
                    isDeleted: completion.isDeleted,
                    deletedAt: completion.deletedAt ?? null
                 };
                 const { userId, ...safeEntity } = updatedEntity;

                 conflicts.push({
                    entityType: 'ChallengeCompletion',
                    entityId: completion.id,
                    clientUpdatedAt: completion.updatedAt,
                    serverUpdatedAt: conflictEntity.updatedAt,
                    resolution: 'server_wins',
                    entity: safeEntity,
                 });
               } else {
                 const { userId, ...completionEntity } = conflictEntity;
                 conflicts.push({
                    entityType: 'ChallengeCompletion',
                    entityId: completion.id,
                    clientUpdatedAt: completion.updatedAt,
                    serverUpdatedAt: conflictEntity.updatedAt,
                    resolution: 'server_wins',
                    entity: completionEntity,
                 });
               }
            } else {
               console.error('SyncService: Unique constraint violation but entity not found for ChallengeCompletion', error);
               throw error;
            }
          } else {
            throw error;
          }
        }
      }

      console.log(`SyncService: Push completed. Accepted: ${accepted.length}, Conflicts: ${conflicts.length}`);

      return {
        timestamp: new Date().toISOString(),
        conflicts,
        accepted,
      };
    } catch (error) {
      console.error('SyncService: Push failed', error);
      throw error;
    }
  }

  private async _waitForEntity<T extends ObjectLiteral>(repository: Repository<T>, whereCallback: any, retries = 5, delay = 200): Promise<T | null> {
      for (let i = 0; i < retries; i++) {
          await new Promise(resolve => setTimeout(resolve, delay));
          const entity = await repository.findOne({ where: whereCallback });
          if (entity) {
              return entity;
          }
      }
      return null;
  }
}
