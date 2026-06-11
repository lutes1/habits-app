import { NestFactory } from '@nestjs/core';
import { AppModule } from './app.module';
import { DataSource } from 'typeorm';
import { Habit } from './sync/entities/habit.entity';
import { HabitCompletion } from './sync/entities/habit-completion.entity';
import { v4 as uuidv4 } from 'uuid';

async function bootstrap() {
  const app = await NestFactory.createApplicationContext(AppModule);
  const dataSource = app.get(DataSource);

  if (!dataSource.isInitialized) {
    console.error('DataSource is not initialized!');
    process.exit(1);
  }

  console.log('Database connected successfully!');

  const habitRepo = dataSource.getRepository(Habit);
  const completionRepo = dataSource.getRepository(HabitCompletion);

  const userId = 'test-user-' + uuidv4();
  const habitId = uuidv4();
  const completionId = uuidv4();
  const now = new Date().toISOString();

  const habit = new Habit();
  habit.id = habitId;
  habit.title = 'Test Habit ' + habitId.substring(0, 8);
  habit.description = 'Created by test script';
  habit.userId = userId;
  habit.createdAt = now;
  habit.updatedAt = now;
  habit.isDeleted = false;
  habit.deletedAt = null;
  habit.order = 1;
  habit.activeDays = ['MONDAY', 'WEDNESDAY', 'FRIDAY'];

  console.log('Saving Habit...');
  await habitRepo.save(habit);
  console.log('Habit saved:', habit);

  const completion = new HabitCompletion();
  completion.id = completionId;
  completion.habitId = habitId;
  completion.userId = userId;
  completion.date = '2025-11-25';
  completion.isCompleted = true;
  completion.createdAt = now;
  completion.updatedAt = now;
  completion.isDeleted = false;
  completion.deletedAt = null;

  console.log('Saving HabitCompletion...');
  await completionRepo.save(completion);
  console.log('HabitCompletion saved:', completion);

  console.log('Verification successful!');
  await app.close();
}

bootstrap().catch((err) => {
  console.error('Error during verification:', err);
  process.exit(1);
});
