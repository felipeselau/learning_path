import { Controller, Get, Param, Query, UseGuards } from '@nestjs/common';
import { AuthUser, CurrentUser } from '../auth/decorators/current-user.decorator';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { AnalyticsService } from './analytics.service';

@Controller('analytics')
export class AnalyticsController {
  constructor(private readonly analytics: AnalyticsService) {}

  @Get('leaderboard/:trailId')
  getLeaderboard(
    @Param('trailId') trailId: string,
    @Query('limit') limit?: string,
  ) {
    return this.analytics.getLeaderboard(trailId, limit ? parseInt(limit, 10) : 100);
  }
}

@Controller('admin')
@UseGuards(JwtAuthGuard)
export class AdminController {
  constructor(private readonly analytics: AnalyticsService) {}

  @Get('stats')
  getStats() {
    return this.analytics.getAdminStats();
  }
}