import { Controller, Delete, Get, Param, UseGuards } from '@nestjs/common';
import { AuthUser, CurrentUser } from '../auth/decorators/current-user.decorator';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { TrailsService } from './trails.service';

@UseGuards(JwtAuthGuard)
@Controller('trails')
export class TrailsController {
  constructor(private readonly trails: TrailsService) {}

  @Get()
  list(@CurrentUser() user: AuthUser) {
    return this.trails.list(user.id);
  }

  @Get(':id')
  getOne(@CurrentUser() user: AuthUser, @Param('id') id: string) {
    return this.trails.getById(user.id, id);
  }

  @Delete(':id')
  delete(@CurrentUser() user: AuthUser, @Param('id') id: string) {
    return this.trails.delete(user.id, id);
  }
}
