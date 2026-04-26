import { Test, TestingModule } from '@nestjs/testing';
import { AnalyticsService } from './analytics.service';
import { PrismaService } from '../common/prisma/prisma.service';

describe('AnalyticsService', () => {
  let service: AnalyticsService;
  let prisma: PrismaService;

  const mockStreaks = [
    {
      user: { id: 'user-1', displayName: 'Alice' },
      currentDays: 10,
    },
    {
      user: { id: 'user-2', displayName: 'Bob' },
      currentDays: 5,
    },
  ];

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        AnalyticsService,
        {
          provide: PrismaService,
          useValue: {
            analyticsEvent: {
              create: jest.fn().mockResolvedValue({ id: 'event-1' }),
            },
            learningTrail: {
              findMany: jest.fn().mockResolvedValue([{ streaks: mockStreaks }]),
              count: jest.fn().mockResolvedValue(50),
            },
            user: {
              count: jest.fn().mockResolvedValue(100),
            },
            progress: {
              count: jest.fn().mockResolvedValue(500),
            },
            quizAttempt: {
              aggregate: jest.fn().mockResolvedValue({ _avg: { scorePct: 75 } }),
            },
          },
        },
      ],
    }).compile();

    service = module.get<AnalyticsService>(AnalyticsService);
    prisma = module.get<PrismaService>(PrismaService);
  });

  describe('getLeaderboard', () => {
    it('should return leaderboard for trail', async () => {
      const result = await service.getLeaderboard('trail-1');

      expect(result).toHaveLength(2);
      expect(result[0].rank).toBe(1);
      expect(result[0].displayName).toBe('Alice');
    });
  });

  describe('getAdminStats', () => {
    it('should return admin statistics', async () => {
      const result = await service.getAdminStats();

      expect(result.totalUsers).toBe(100);
      expect(result.totalLessonsCompleted).toBe(500);
      expect(result.avgQuizScore).toBe(75);
    });
  });
});