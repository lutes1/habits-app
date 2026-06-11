import { Test, TestingModule } from '@nestjs/testing';
import { INestApplication } from '@nestjs/common';
import request from 'supertest';
import { TypeOrmModule } from '@nestjs/typeorm';
import { SyncModule } from './../src/sync/sync.module';
import { DataSource } from 'typeorm';
import { Habit } from '../src/sync/entities/habit.entity';
import { HabitCompletion } from '../src/sync/entities/habit-completion.entity';

describe('SyncController (e2e)', () => {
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
          logging: true,
        }),
        SyncModule,
      ],
    }).compile();

    app = moduleFixture.createNestApplication();
    await app.init();

    dataSource = app.get(DataSource);
    // No need to clear DB explicitly as :memory: is fresh, but good practice if we reused the app
    // await dataSource.getRepository(Habit).clear(); 
    // await dataSource.getRepository(HabitCompletion).clear();
  });

  afterEach(async () => {
    await app.close();
  });

  it('/sync/push (POST) - Create new habit', async () => {
    const habit = {
      id: 'habit-1',
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString(),
      isDeleted: false,
      title: 'Test Habit',
      order: 0,
      activeDays: ['Mon', 'Tue', 'Wed'],
      userId: 'user-1',
    };

    return request(app.getHttpServer())
      .post('/sync/push')
      .send({
        userId: 'user-1',
        habits: [habit],
      })
      .expect(201)
      .expect((res) => {
        expect(res.body.accepted).toHaveLength(1);
        expect(res.body.accepted[0].entityId).toBe('habit-1');
        expect(res.body.conflicts).toHaveLength(0);
        expect(res.body.timestamp).toBeDefined();
        // Verify timestamp format (ISO 8601)
        expect(new Date(res.body.timestamp).toISOString()).toBe(res.body.timestamp);
      });
  });

  it('/sync/pull (POST) - Pull changes', async () => {
    // First push a habit
    const habit = {
      id: 'habit-1',
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString(),
      isDeleted: false,
      title: 'Test Habit',
      order: 0,
      activeDays: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'], // Active every day to ensure it's picked up
      userId: 'user-1',
    };

    await request(app.getHttpServer())
      .post('/sync/push')
      .send({
        userId: 'user-1',
        habits: [habit],
      });

    // Then pull
    return request(app.getHttpServer())
      .post('/sync/pull')
      .send({
        userId: 'user-1',
        habits: [], // Client has nothing
        habitCompletions: []
      })
      .expect(201) // POST returns 201 by default in NestJS
      .expect((res) => {
        expect(res.body.habits).toHaveLength(1);
        expect(res.body.habits[0].id).toBe('habit-1');
        expect(res.body.timestamp).toBeDefined();
        // Verify timestamp format (ISO 8601)
        expect(new Date(res.body.timestamp).toISOString()).toBe(res.body.timestamp);
      });
  });
});
