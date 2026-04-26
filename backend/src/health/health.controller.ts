import { Controller, Get, UseGuards } from '@nestjs/common';
import { Throttle } from '@nestjs/throttler';
import { HealthService } from './health.service';
import { ThrottledGuard } from '../common/guards/throttled.guard';

@Controller('health')
@UseGuards(ThrottledGuard)
export class HealthController {
  constructor(private readonly health: HealthService) {}

  @Get()
  @Throttle({ default: { limit: 1000, ttl: 60000 } })
  check() {
    return this.health.check();
  }
}