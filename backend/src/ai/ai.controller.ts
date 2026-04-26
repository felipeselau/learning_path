import { Body, Controller, Get, Param, Post, UseGuards } from '@nestjs/common';
import { AuthUser, CurrentUser } from '../auth/decorators/current-user.decorator';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { AiService } from './ai.service';
import { SendMessageDto } from './dto/send-message.dto';

@Controller('ai')
@UseGuards(JwtAuthGuard)
export class AiController {
  constructor(private readonly ai: AiService) {}

  @Post('session')
  createSession(@CurrentUser() user: AuthUser) {
    return this.ai.createSession(user.id);
  }

  @Get('session/:id')
  getSession(@CurrentUser() user: AuthUser, @Param('id') id: string) {
    return this.ai.getSession(user.id, id);
  }

  @Post('session/:id/message')
  sendMessage(
    @CurrentUser() user: AuthUser,
    @Param('id') id: string,
    @Body() dto: SendMessageDto,
  ) {
    return this.ai.sendMessage(user.id, id, dto.content);
  }

  @Post('session/:id/generate')
  generateTrail(@CurrentUser() user: AuthUser, @Param('id') id: string) {
    return this.ai.generateTrail(user.id, id);
  }
}