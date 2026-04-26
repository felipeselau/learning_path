import { Test, TestingModule } from '@nestjs/testing';
import { ProgressService } from './progress.service';
import { PrismaService } from '../common/prisma/prisma.service';

describe('ProgressService', () => {
  let service: ProgressService;

  const mockUser = {
    id: 'user-1',
    totalXp: 150,
    level: 2,
  };

  const mockStreaks = [
    {
      id: 'streak-1',
      userId: 'user-1',
      trailId: 'trail-1',
      currentDays: 5,
      longestDays: 7,
      lastActivityAt: new Date(),
      recoveriesUsed: 1,
      trail: { id: 'trail-1', title: 'TypeScript Basics' },
    },
  ];

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        ProgressService,
        {
          provide: PrismaService,
          useValue: {
            user: {
              findUniqueOrThrow: jest.fn().mockResolvedValue(mockUser),
            },
            streak: {
              findMany: jest.fn().mockResolvedValue(mockStreaks),
            },
          },
        },
      ],
    }).compile();

    service = module.get<ProgressService>(ProgressService);
  });

  describe('summary', () => {
    it('should return user progress summary', async () => {
      const result = await service.summary('user-1');

      expect(result.totalXp).toBe(150);
      expect(result.level).toBe(2);
      expect(result.xpPerLevel).toBe(100);
      expect(result.streaks).toHaveLength(1);
    });

    it('should calculate xp to next level correctly', async () => {
      const result = await service.summary('user-1');

      expect(result.xpToNextLevel).toBe(50);
    });

    it('should include streak info for each trail', async () => {
      const result = await service.summary('user-1');

      expect(result.streaks[0].trail.title).toBe('TypeScript Basics');
      expect(result.streaks[0].currentDays).toBe(5);
    });
  });
});