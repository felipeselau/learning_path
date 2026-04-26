import { Injectable } from '@nestjs/common';
import { PrismaService } from '../common/prisma/prisma.service';
import { UpdateNotificationPrefsDto } from './dto/update-notification-prefs.dto';

@Injectable()
export class NotificationsService {
  constructor(private readonly prisma: PrismaService) {}

  async getPrefs(userId: string) {
    let prefs = await this.prisma.notificationPreference.findUnique({
      where: { userId },
    });

    if (!prefs) {
      prefs = await this.prisma.notificationPreference.create({
        data: { userId },
      });
    }

    return prefs;
  }

  async updatePrefs(userId: string, dto: UpdateNotificationPrefsDto) {
    const prefs = await this.getPrefs(userId);

    return this.prisma.notificationPreference.update({
      where: { userId: prefs.userId },
      data: dto,
    });
  }
}