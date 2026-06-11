import { Module } from '@nestjs/common';
import { DatabaseModule } from './database/database.module';
import { ConfigModule, ConfigService } from '@nestjs/config';
import { AppController } from './app.controller';

import { AppService } from './app.service';
import { SyncModule } from './sync/sync.module';


@Module({
  imports: [
    ConfigModule.forRoot({
      isGlobal: true,
      envFilePath: '.env',
    }),
    DatabaseModule,
    SyncModule,
  ],
  controllers: [AppController],
  providers: [AppService],
})
export class AppModule {
  constructor() {
    if (process.env.NODE_ENV === 'test') {
      throw new Error('AppModule should NOT be loaded in test environment! Use a mock module or isolated testing module.');
    }
  }
}
