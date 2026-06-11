import { Controller, Get, Post, Body, Query } from '@nestjs/common';
import { SyncService } from './sync.service';
import { SyncDto, PushSyncResponseDto, PullSyncResponseDto, SyncPullRequestDto } from './dto/sync.dto';
import { ApiTags, ApiOperation, ApiResponse, ApiBody } from '@nestjs/swagger';

@ApiTags('sync')
@Controller('sync')
export class SyncController {
  constructor(private readonly syncService: SyncService) {}

  @Post('pull')
  @ApiOperation({ summary: 'Pull changes from the server' })
  @ApiResponse({ status: 200, description: 'Changes pulled successfully', type: PullSyncResponseDto })
  @ApiBody({ type: SyncPullRequestDto })
  async pull(@Body() pullDto: SyncPullRequestDto): Promise<PullSyncResponseDto> {
    return this.syncService.pull(pullDto);
  }

  @Post('push')
  @ApiOperation({ summary: 'Push changes to the server' })
  @ApiResponse({ status: 201, description: 'Changes pushed successfully', type: PushSyncResponseDto })
  @ApiBody({ type: SyncDto })
  async push(@Body() syncDto: SyncDto): Promise<PushSyncResponseDto> {
    return this.syncService.push(syncDto);
  }
}
