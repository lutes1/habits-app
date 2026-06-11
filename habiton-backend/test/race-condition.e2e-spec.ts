import { Test, TestingModule } from '@nestjs/testing';
import { INestApplication } from '@nestjs/common';
import request from 'supertest';
import { TypeOrmModule } from '@nestjs/typeorm';
import { SyncModule } from './../src/sync/sync.module';
import { DataSource } from 'typeorm';
import { Habit } from '../src/sync/entities/habit.entity';
import { HabitCompletion } from '../src/sync/entities/habit-completion.entity';

describe('SyncController Race Condition (e2e)', () => {
  let app: INestApplication;
  let dataSource: DataSource;

  beforeEach(async () => {
    const moduleFixture: TestingModule = await Test.createTestingModule({
      imports: [
        TypeOrmModule.forRoot({
          type: 'sqlite',
          database: ':memory:',
          entities: [Habit, HabitCompletion],
          synchronize: true,
          logging: false,
        }),
        SyncModule,
      ],
    }).compile();

    app = moduleFixture.createNestApplication();
    await app.init();

    dataSource = app.get(DataSource);
  });

  afterEach(async () => {
    await app.close();
  });

  it('should deduplicate completions from two devices (Last-Write-Wins)', async () => {
    const userId = 'user-123';
    const habitId = 'habit-abc';
    const date = '2025-11-29';
    
    // Device A creates completion
    const completionA = {
      id: 'completion-A',
      habitId,
      date,
      isCompleted: true,
      updatedAt: '2025-11-29T10:00:01.000Z',
      createdAt: '2025-11-29T10:00:01.000Z',
      isDeleted: false,
      userId
    };
    
    // Device B creates completion with later timestamp
    const completionB = {
      id: 'completion-B',
      habitId,
      date,
      isCompleted: true,
      updatedAt: '2025-11-29T10:00:05.000Z',
      createdAt: '2025-11-29T10:00:05.000Z',
      isDeleted: false,
      userId
    };
    
    // Device A syncs first
    await request(app.getHttpServer())
      .post('/sync/push')
      .send({ userId, habitCompletions: [completionA] })
      .expect(201);
    
    // Verify A is in database
    const completionRepo = dataSource.getRepository(HabitCompletion);
    let completions = await completionRepo.find({ where: { userId, habitId, date } });
    expect(completions).toHaveLength(1);
    expect(completions[0].id).toBe('completion-A');
    
    // Device B syncs - should replace A because B is newer
    await request(app.getHttpServer())
      .post('/sync/push')
      .send({ userId, habitCompletions: [completionB] })
      .expect(201);
    
    // Verify only B exists in database
    completions = await completionRepo.find({ where: { userId, habitId, date } });
    expect(completions).toHaveLength(1);
    expect(completions[0].id).toBe('completion-B');
    
    // Verify A is NOT in database
    const deletedA = await completionRepo.findOne({ where: { id: 'completion-A' } });
    expect(deletedA).toBeNull();
  });

  it('should reject older completion when newer exists (Conflict)', async () => {
    const userId = 'user-123';
    const habitId = 'habit-abc';
    const date = '2025-11-29';
    
    // Device A creates newer completion
    const completionA = {
      id: 'completion-A',
      habitId,
      date,
      isCompleted: true,
      updatedAt: '2025-11-29T10:00:10.000Z',
      createdAt: '2025-11-29T10:00:10.000Z',
      isDeleted: false,
      userId
    };
    
    // Device B creates older completion
    const completionB = {
      id: 'completion-B',
      habitId,
      date,
      isCompleted: false,
      updatedAt: '2025-11-29T10:00:05.000Z',
      createdAt: '2025-11-29T10:00:05.000Z',
      isDeleted: false,
      userId
    };
    
    // Device A syncs first
    await request(app.getHttpServer())
      .post('/sync/push')
      .send({ userId, habitCompletions: [completionA] })
      .expect(201);
    
    // Device B syncs - should be rejected with conflict
    const response = await request(app.getHttpServer())
      .post('/sync/push')
      .send({ userId, habitCompletions: [completionB] })
      .expect(201);
    
    expect(response.body.conflicts).toHaveLength(1);
    expect(response.body.conflicts[0].entityId).toBe('completion-B');
    expect(response.body.conflicts[0].entity.id).toBe('completion-A');
    
    // Verify only A exists
    const completionRepo = dataSource.getRepository(HabitCompletion);
    const completions = await completionRepo.find({ where: { userId, habitId, date } });
    expect(completions).toHaveLength(1);
    expect(completions[0].id).toBe('completion-A');
  });
});
