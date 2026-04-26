import { Test, TestingModule } from '@nestjs/testing';
import { BadgesService } from './badges.service';
import { PrismaService } from '../common/prisma/prisma.service';
import { BadgeType } from '@prisma/client';

describe('BadgesService', () => {
  let service: BadgesService;
  let prisma: PrismaService;

  const mockBadges = [
    {
      id: 'badge-1',
      type: BadgeType.STREAK_7_DAYS,
      name: '7 Dias de Sequência',
      description: 'Complete 7 dias',
      icon: '🔥',
    },
    {
      id: 'badge-2',
      type: BadgeType.POWER_LEARNER,
      name: 'Aprendiz Power',
      description: '3 lições em 1 dia',
      icon: '⚡',
    },
  ];

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        BadgesService,
        {
          provide: PrismaService,
          useValue: {
            badge: {
              findMany: jest.fn().mockResolvedValue(mockBadges),
            },
            userBadge: {
              findMany: jest.fn().mockResolvedValue([]),
              findUnique: jest.fn().mockResolvedValue(null),
              create: jest.fn().mockResolvedValue({ id: 'user-badge-1' }),
            },
            streak: {
              findMany: jest.fn().mockResolvedValue([]),
            },
            progress: {
              count: jest.fn().mockResolvedValue(0),
            },
            quizAttempt: {
              findMany: jest.fn().mockResolvedValue([]),
            },
          },
        },
      ],
    }).compile();

    service = module.get<BadgesService>(BadgesService);
    prisma = module.get<PrismaService>(PrismaService);
  });

  describe('list', () => {
    it('should return all badges with earned status', async () => {
      const result = await service.list('user-1');

      expect(result).toHaveLength(2);
      expect(result[0].earned).toBe(false);
      expect(prisma.badge.findMany).toHaveBeenCalled();
    });
  });

  describe('checkAndAward', () => {
    it('should award 7-day streak badge when earned', async () => {
      (prisma.streak.findMany as jest.Mock).mockResolvedValue([
        { id: 'streak-1', currentDays: 7 },
      ]);

      await service.checkAndAward('user-1', { type: 'streak_updated' });

      expect(prisma.userBadge.create).toHaveBeenCalled();
    });

    it('should not award duplicate badges', async () => {
      (prisma.userBadge.findUnique as jest.Mock).mockResolvedValue({
        id: 'existing',
        badgeType: BadgeType.STREAK_7_DAYS,
      });

      await service.checkAndAward('user-1', { type: 'streak_updated' });

      expect(prisma.userBadge.create).not.toHaveBeenCalled();
    });

    it('should not award power learner for less than 3 lessons', async () => {
      (prisma.progress.count as jest.Mock).mockResolvedValue(2);

      await service.checkAndAward('user-1', { type: 'lesson_completed' });

      expect(prisma.userBadge.create).not.toHaveBeenCalled();
    });
  });
});