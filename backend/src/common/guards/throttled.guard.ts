import { Injectable } from '@nestjs/common';
import { ThrottlerGuard } from '@nestjs/throttler';

@Injectable()
export class ThrottledGuard extends ThrottlerGuard {
  protected async throwThrottlingException(): Promise<void> {
    // No-op - let throttler set proper response
  }
}