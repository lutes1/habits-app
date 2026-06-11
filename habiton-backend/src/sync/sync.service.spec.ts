import { Test, TestingModule } from '@nestjs/testing';
import { SyncService } from './sync.service';
import { getRepositoryToken } from '@nestjs/typeorm';
import { Habit } from './entities/habit.entity';
import { HabitCompletion } from './entities/habit-completion.entity';
import { Challenge } from './entities/challenge.entity';
import { ChallengeCompletion } from './entities/challenge-completion.entity';
import { Repository } from 'typeorm';

describe('SyncService', () => {
  let service: SyncService;
  let habitRepository: Repository<Habit>;
  let completionRepository: Repository<HabitCompletion>;
  let challengeRepository: Repository<Challenge>;
  let challengeCompletionRepository: Repository<ChallengeCompletion>;

  const mockRepository = {
    find: jest.fn(),
    findOne: jest.fn(),
    save: jest.fn(),
    update: jest.fn(),
  };

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        SyncService,
        {
          provide: getRepositoryToken(Habit),
          useValue: mockRepository,
        },
        {
          provide: getRepositoryToken(HabitCompletion),
          useValue: mockRepository,
        },
        {
          provide: getRepositoryToken(Challenge),
          useValue: mockRepository,
        },
        {
          provide: getRepositoryToken(ChallengeCompletion),
          useValue: mockRepository,
        },
      ],
    }).compile();

    service = module.get<SyncService>(SyncService);
    habitRepository = module.get<Repository<Habit>>(getRepositoryToken(Habit));
    completionRepository = module.get<Repository<HabitCompletion>>(getRepositoryToken(HabitCompletion));
    challengeRepository = module.get<Repository<Challenge>>(getRepositoryToken(Challenge));
    challengeCompletionRepository = module.get<Repository<ChallengeCompletion>>(getRepositoryToken(ChallengeCompletion));

    jest.clearAllMocks();
  });

  it('should be defined', () => {
    expect(service).toBeDefined();
  });

  describe('push - HabitCompletion', () => {
    const userId = 'user-1';
    const habitId = 'habit-1';
    const date = '2025-12-07';
    
    // Client sending a completion
    const clientCompletion = {
      id: 'client-compl-id',
      habitId,
      date,
      isCompleted: true,
      updatedAt: '2025-12-07T10:00:00.000Z',
      createdAt: '2025-12-07T10:00:00.000Z',
      isDeleted: false,
    };

    const syncDto = {
      userId,
      habits: [],
      habitCompletions: [clientCompletion],
      challenges: [],
      challengeCompletions: [],
    };

    it('Scenario 1: Standard Insert - should save new completion when no conflict exists', async () => {
      // Mock: No existing completion by ID, no existing completion by composite key
      mockRepository.findOne.mockResolvedValue(null); 
      mockRepository.save.mockResolvedValue(clientCompletion);

      const result = await service.push(syncDto as any);

      expect(mockRepository.findOne).toHaveBeenCalledTimes(2); // By ID, then by Composite
      expect(mockRepository.save).toHaveBeenCalledWith(expect.objectContaining({
        id: clientCompletion.id,
        userId: userId,
      }));
      expect(result.accepted).toContainEqual({ entityType: 'HabitCompletion', entityId: clientCompletion.id });
      expect(result.conflicts).toHaveLength(0);
    });

    it('Scenario 2: Standard Update - should update existing completion when incoming is newer', async () => {
      // Mock: No existing by ID (client generated a new ID?), but existing by Composite Key (same day/habit)
      const existingCompletion = {
        id: 'server-compl-id',
        habitId,
        date,
        userId,
        isCompleted: false,
        updatedAt: '2025-12-07T09:00:00.000Z', // Older than client
      };

      // 1. findOne(id) -> null
      // 2. findOne(composite) -> existing
      mockRepository.findOne
        .mockResolvedValueOnce(null)
        .mockResolvedValueOnce(existingCompletion);
      
      const result = await service.push(syncDto as any);

      // Should update the EXISTING record (server ID) with new data
      expect(mockRepository.update).toHaveBeenCalledWith(
        { id: existingCompletion.id },
        expect.objectContaining({
          isCompleted: clientCompletion.isCompleted,
          updatedAt: clientCompletion.updatedAt,
        })
      );
      
      // Should return a conflict telling client to swap IDs
      expect(result.conflicts).toHaveLength(1);
      expect(result.conflicts[0]).toMatchObject({
        entityType: 'HabitCompletion',
        entityId: clientCompletion.id, // Client ID is "wrong"
        resolution: 'server_wins',
        entity: expect.objectContaining({
            id: existingCompletion.id, // Server ID is "right"
            isCompleted: clientCompletion.isCompleted // But content is from client (newer)
        })
      });
    });

    it('Scenario 3: Standard Conflict - should reject incoming when it is older', async () => {
       const existingCompletion = {
        id: 'server-compl-id',
        habitId,
        date,
        userId,
        isCompleted: false,
        updatedAt: '2025-12-07T11:00:00.000Z', // Newer than client
      };

      // 1. findOne(id) -> null
      // 2. findOne(composite) -> existing
      mockRepository.findOne
        .mockResolvedValueOnce(null)
        .mockResolvedValueOnce(existingCompletion);

      const result = await service.push(syncDto as any);

      expect(mockRepository.update).not.toHaveBeenCalled();
      expect(mockRepository.save).not.toHaveBeenCalled();

      expect(result.conflicts).toHaveLength(1);
      expect(result.conflicts[0]).toMatchObject({
        entityType: 'HabitCompletion',
        entityId: clientCompletion.id,
        resolution: 'server_wins',
        entity: expect.objectContaining({
            id: existingCompletion.id, // Keep server ID
            updatedAt: existingCompletion.updatedAt // Keep server data
        })
      });
    });

    it('Scenario 4: Race Condition (Postgres) - should catch 23505 and resolve correctly', async () => {
       // Mock: 
       // 1. findOne(id) -> null
       // 2. findOne(composite) -> null (At check time, nothing existed)
       // 3. save -> THROWS '23505' (Simulating concurrent insert happened between check and save)
       
       const error = new Error('Unique constraint failed');
       (error as any).code = '23505'; // Postgres unique violation code

       mockRepository.findOne.mockReturnValue(null);
       mockRepository.save.mockRejectedValueOnce(error); // Fail the save

       // After failure, it re-fetches. We must return the "winner" of the race here.
       const racedCompletion = {
           id: 'race-winner-id',
           habitId,
           date,
           userId,
           isCompleted: true,
           updatedAt: '2025-12-07T09:59:59.000Z', // Slightly older than our client insert
       };
       
       // Re-mock findOne for the recovery phase
       // The code calls findOne again in the catch block
       mockRepository.findOne
        .mockReturnValueOnce(null) // ID check
        .mockReturnValueOnce(null) // Composite check
        .mockReturnValueOnce(racedCompletion); // Recovery check

       // If client (10:00) is newer than race-winner (09:59), we should update the race-winner
       const result = await service.push(syncDto as any);

       // Expect update on the entity that "won" the race to insert
       expect(mockRepository.update).toHaveBeenCalledWith(
           { id: racedCompletion.id },
           expect.objectContaining({
               updatedAt: clientCompletion.updatedAt
           })
       );

       expect(result.conflicts).toHaveLength(1);
       // We tell client to switch to the race-winner-id
       expect(result.conflicts[0]).toMatchObject({
           entityId: clientCompletion.id,
           resolution: 'server_wins',
           entity: expect.objectContaining({
               id: racedCompletion.id
           })
       });
    });

    it('Scenario 5: Update on deleted entity (orphan case)', async () => {
         // Existing ID found
         const existingCompletion = {
             id: clientCompletion.id,
             habitId,
             date,
             userId,
             updatedAt: '2025-12-06T00:00:00.000Z',
         };
         
         mockRepository.findOne.mockResolvedValueOnce(existingCompletion);
         mockRepository.save.mockResolvedValue(clientCompletion);

         const result = await service.push(syncDto as any);

         // Should just save/update normally
         expect(mockRepository.save).toHaveBeenCalled();
         expect(result.accepted).toContainEqual({ entityType: 'HabitCompletion', entityId: clientCompletion.id });
    });
  });
});
