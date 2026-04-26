import { Module } from '@nestjs/common';
import { AnalyticsService } from './analytics.service';
import { AnalyticsController, AdminController } from './analytics.controller';

@Module({
  providers: [AnalyticsService],
  controllers: [AnalyticsController, AdminController],
})
export class AnalyticsModule {}