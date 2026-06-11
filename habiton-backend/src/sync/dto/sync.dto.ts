import { ApiProperty } from '@nestjs/swagger';

export class SyncDto {
  @ApiProperty({ example: '2023-10-27T10:00:00.000Z', description: 'Timestamp of the last sync' })
  lastSyncTimestamp?: string;

  @ApiProperty({ example: 'user-123', description: 'ID of the user' })
  userId: string;

  @ApiProperty({ type: [Object], description: 'List of habits to sync' })
  habits: any[];

  @ApiProperty({ type: [Object], description: 'List of habit completions to sync' })
  habitCompletions: any[];

  @ApiProperty({ type: [Object], description: 'List of challenges to sync' })
  challenges: any[];

  @ApiProperty({ type: [Object], description: 'List of challenge completions to sync' })
  challengeCompletions: any[];
}

export class SyncPullRequestDto {
  @ApiProperty({ example: 'user-123', description: 'ID of the user' })
  userId: string;

  @ApiProperty({ type: [Object], description: 'List of habits with their last update timestamp' })
  habits: { id: string; updatedAt: string }[];

  @ApiProperty({ type: [Object], description: 'List of habit completions with their last update timestamp' })
  habitCompletions: { id: string; updatedAt: string }[];

  @ApiProperty({ type: [Object], description: 'List of challenges with their last update timestamp' })
  challenges: { id: string; updatedAt: string }[];

  @ApiProperty({ type: [Object], description: 'List of challenge completions with their last update timestamp' })
  challengeCompletions: { id: string; updatedAt: string }[];
}

export class PushSyncResponseDto {
  @ApiProperty({ example: '2023-10-27T10:00:00.000Z', description: 'Current server timestamp' })
  timestamp: string;

  @ApiProperty({ description: 'List of conflicts found during sync' })
  conflicts: any[];

  @ApiProperty({ description: 'List of accepted entities' })
  accepted: any[];
}

export class PullSyncResponseDto {
  @ApiProperty({ example: '2023-10-27T10:00:00.000Z', description: 'Current server timestamp' })
  timestamp: string;

  @ApiProperty({ description: 'List of updated habits' })
  habits: any[];

  @ApiProperty({ description: 'List of updated habit completions' })
  habitCompletions: any[];

  @ApiProperty({ description: 'List of updated challenges' })
  challenges: any[];

  @ApiProperty({ description: 'List of updated challenge completions' })
  challengeCompletions: any[];
}
