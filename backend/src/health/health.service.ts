import { Injectable } from '@nestjs/common';

@Injectable()
export class HealthService {
  private readonly start = new Date();

  check() {
    return {
      status: 'ok',
      timestamp: new Date().toISOString(),
      uptime: Math.floor((Date.now() - this.start.getTime()) / 1000),
    };
  }
}