import { Test, TestingModule } from '@nestjs/testing';
import { NotificationsService } from './notifications.service';
import { PrismaService } from '../common/prisma/prisma.service';

describe('NotificationsService', () => {
  let service: NotificationsService;
  let prisma: PrismaService;

  const mockPrefs = {
    userId: 'user-1',
    pushEnabled: true,
    dailyReminderEnabled: true,
    dailyReminderHourLocal: 9,
    streakRiskAlertsEnabled: true,
    unfinishedTrailNudgeEnabled: true,
    unfinishedTrailNudgeHour: 19,
  };

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        NotificationsService,
        {
          provide: PrismaService,
          useValue: {
            notificationPreference: {
              findUnique: jest.fn().mockResolvedValue(mockPrefs),
              create: jest.fn().mockResolvedValue(mockPrefs),
              update: jest.fn().mockResolvedValue({ ...mockPrefs, dailyReminderEnabled: false }),
            },
          },
        },
      ],
    }).compile();

    service = module.get<NotificationsService>(NotificationsService);
    prisma = module.get<PrismaService>(PrismaService);
  });

  describe('getPrefs', () => {
    it('should return notification preferences', async () => {
      const result = await service.getPrefs('user-1');

      expect(result.pushEnabled).toBe(true);
    });

    it('should create prefs if not exist', async () => {
      (prisma.notificationPreference.findUnique as jest.Mock).mockResolvedValue(null);

      const result = await service.getPrefs('user-1');

      expect(result.userId).toBe('user-1');
      expect(prisma.notificationPreference.create).toHaveBeenCalled();
    });
  });

  describe('updatePrefs', () => {
    it('should update notification preferences', async () => {
      const result = await service.updatePrefs('user-1', {
        dailyReminderEnabled: false,
      });

      expect(result.dailyReminderEnabled).toBe(false);
      expect(prisma.notificationPreference.update).toHaveBeenCalled();
    });
  });
});