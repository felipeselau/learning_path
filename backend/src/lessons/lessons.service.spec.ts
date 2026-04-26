import { Test, TestingModule } from '@nestjs/testing';
import { NotFoundException } from '@nestjs/common';
import { LessonsService } from './lessons.service';
import { ProgressService } from '../progress/progress.service';
import { PrismaService } from '../common/prisma/prisma.service';

describe('LessonsService', () => {
  let service: LessonsService;
  let prisma: PrismaService;
  let progress: ProgressService;

  const mockLesson = {
    id: 'lesson-1',
    title: 'Intro to TypeScript',
    content: '# Hello World',
    moduleId: 'module-1',
    order: 0,
    module: {
      id: 'module-1',
      path: { trailId: 'trail-1' },
    },
    progress: [],
    quizzes: [],
  };

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        LessonsService,
        {
          provide: PrismaService,
          useValue: {
            lesson: {
              findUnique: jest.fn().mockResolvedValue(mockLesson),
            },
            progress: {
              findUnique: jest.fn().mockResolvedValue(null),
              upsert: jest.fn().mockResolvedValue({ status: 'IN_PROGRESS' }),
            },
          },
        },
        {
          provide: ProgressService,
          useValue: {
            grantXp: jest.fn().mockResolvedValue({ granted: 10 }),
            touchStreak: jest.fn().mockResolvedValue({
              streak: { currentDays: 1 },
              grantedStreakXp: 5,
            }),
          },
        },
      ],
    }).compile();

    service = module.get<LessonsService>(LessonsService);
    prisma = module.get<PrismaService>(PrismaService);
    progress = module.get<ProgressService>(ProgressService);
  });

  describe('getOne', () => {
    it('should return lesson by id', async () => {
      const result = await service.getOne('user-1', 'lesson-1');

      expect(result.id).toBe('lesson-1');
      expect(prisma.lesson.findUnique).toHaveBeenCalled();
    });

    it('should throw NotFoundException if lesson not found', async () => {
      (prisma.lesson.findUnique as jest.Mock).mockResolvedValue(null);

      await expect(service.getOne('user-1', 'invalid')).rejects.toThrow(
        NotFoundException,
      );
    });
  });

  describe('start', () => {
    it('should create progress with IN_PROGRESS status', async () => {
      const result = await service.start('user-1', 'lesson-1');

      expect(result.status).toBe('IN_PROGRESS');
    });
  });

  describe('complete', () => {
    it('should mark lesson as COMPLETED and grant XP', async () => {
      (prisma.progress.upsert as jest.Mock).mockResolvedValue({ status: 'COMPLETED' });

      const result = await service.complete('user-1', 'lesson-1', 120);

      expect(result.progress.status).toBe('COMPLETED');
      expect(result.xpGranted).toBe(10);
      expect(progress.grantXp).toHaveBeenCalledWith({
        userId: 'user-1',
        type: 'LESSON_COMPLETE',
        sourceId: 'lesson-1',
      });
    });
  });
});