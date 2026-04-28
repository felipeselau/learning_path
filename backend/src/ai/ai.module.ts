import { Module } from '@nestjs/common';
import { GroqService } from './groq.service';
import { AiService } from './ai.service';
import { AiController } from './ai.controller';
import { DocsService } from './docs.service';

@Module({
  providers: [GroqService, AiService, DocsService],
  controllers: [AiController],
  exports: [AiService],
})
export class AiModule {}