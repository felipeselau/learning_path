import { Module } from '@nestjs/common';
import { GroqService } from './groq.service';
import { AiService } from './ai.service';
import { AiController } from './ai.controller';

@Module({
  providers: [GroqService, AiService],
  controllers: [AiController],
  exports: [AiService],
})
export class AiModule {}