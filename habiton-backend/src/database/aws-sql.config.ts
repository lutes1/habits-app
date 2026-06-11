import { TypeOrmModuleOptions } from '@nestjs/typeorm';
import { ConfigService } from '@nestjs/config';
import { Habit } from '../sync/entities/habit.entity';
import { HabitCompletion } from '../sync/entities/habit-completion.entity';

import { Challenge } from '../sync/entities/challenge.entity';
import { ChallengeCompletion } from '../sync/entities/challenge-completion.entity';

export const getAwsSqlConfig = (configService: ConfigService): TypeOrmModuleOptions => {
  return {
    type: 'postgres',
    host: configService.get<string>('DB_HOST'),
    port: parseInt(configService.get<string>('DB_PORT') || '5432', 10),
    username: configService.get<string>('DB_USERNAME'),
    password: configService.get<string>('DB_PASSWORD'),
    database: configService.get<string>('DB_DATABASE'),
    entities: [Habit, HabitCompletion, Challenge, ChallengeCompletion],
    synchronize: true, // Auto-create tables (dev only)
    ssl: {
      rejectUnauthorized: false, // Often needed for AWS RDS if CA is not set up locally
    },
  };
};
