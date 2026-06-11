import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { SyncController } from './sync.controller';
import { SyncService } from './sync.service';
import { Habit } from './entities/habit.entity';
import { HabitCompletion } from './entities/habit-completion.entity';
import { Challenge } from './entities/challenge.entity';
import { ChallengeCompletion } from './entities/challenge-completion.entity';

@Module({
  imports: [
    TypeOrmModule.forFeature([Habit, HabitCompletion, Challenge, ChallengeCompletion]),
  ],
  controllers: [SyncController],
  providers: [SyncService],
})
export class SyncModule {}
