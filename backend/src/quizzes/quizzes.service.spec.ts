import { Test, TestingModule } from '@nestjs/testing';
import { NotFoundException } from '@nestjs/common';
import { QuizzesService } from './quizzes.service';
import { ProgressService } from '../progress/progress.service';
import { PrismaService } from '../common/prisma/prisma.service';

describe('QuizzesService', () => {
  let service: QuizzesService;
  let prisma: PrismaService;
  let progress: ProgressService;

  const mockQuiz = {
    id: 'quiz-1',
    title: 'Quiz Test',
    isCheckpoint: false,
    passingScore: 60,
    lessonId: 'lesson-1',
    questions: [
      {
        id: 'q1',
        type: 'MULTIPLE_CHOICE',
        prompt: 'What is 2+2?',
        options: '["3","4","5","6"]',
        correctAnswer: '4',
        explanation: '2+2 = 4',
        order: 0,
      },
      {
        id: 'q2',
        type: 'MULTIPLE_CHOICE',
        prompt: 'What is 1+1?',
        options: '["1","2","3","4"]',
        correctAnswer: '2',
        explanation: '1+1 = 2',
        order: 1,
      },
    ],
    lesson: {
      module: {
        path: { trailId: 'trail-1' },
      },
    },
    module: null,
  };

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        QuizzesService,
        {
          provide: PrismaService,
          useValue: {
            quiz: {
              findUnique: jest.fn().mockResolvedValue(mockQuiz),
            },
            quizAttempt: {
              create: jest.fn().mockResolvedValue({ id: 'attempt-1' }),
            },
          },
        },
        {
          provide: ProgressService,
          useValue: {
            grantXp: jest.fn().mockResolvedValue({ granted: 20 }),
            touchStreak: jest.fn().mockResolvedValue({
              streak: { currentDays: 1 },
              grantedStreakXp: 5,
            }),
          },
        },
      ],
    }).compile();

    service = module.get<QuizzesService>(QuizzesService);
    prisma = module.get<PrismaService>(PrismaService);
    progress = module.get<ProgressService>(ProgressService);
  });

  describe('getOne', () => {
    it('should return quiz without correctAnswer in questions if not provided in select', async () => {
      const quizWithoutCorrect = {
        ...mockQuiz,
        questions: mockQuiz.questions.map(({ correctAnswer, explanation, ...rest }) => rest),
      };
      (prisma.quiz.findUnique as jest.Mock).mockResolvedValue(quizWithoutCorrect);

      const result = await service.getOne('quiz-1');

      expect(result.id).toBe('quiz-1');
      expect(result.questions[0]).not.toHaveProperty('correctAnswer');
    });

    it('should throw NotFoundException if not found', async () => {
      (prisma.quiz.findUnique as jest.Mock).mockResolvedValue(null);

      await expect(service.getOne('invalid')).rejects.toThrow(
        NotFoundException,
      );
    });
  });

  describe('submit', () => {
    it('should return correct score and feedback', async () => {
      const result = await service.submit('user-1', 'quiz-1', {
        answers: { q1: '4', q2: '2' },
      });

      expect(result.scorePct).toBe(100);
      expect(result.passed).toBe(true);
      expect(result.feedback).toHaveLength(2);
      expect(result.feedback[0].explanation).toBeDefined();
    });

    it('should grant XP if passed', async () => {
      const result = await service.submit('user-1', 'quiz-1', {
        answers: { q1: '4', q2: '2' },
      });

      expect(result.xpGranted).toBe(20);
      expect(progress.grantXp).toHaveBeenCalledWith({
        userId: 'user-1',
        type: 'QUIZ_PASS',
        sourceId: 'quiz-1',
      });
    });

    it('should not grant XP if failed', async () => {
      const result = await service.submit('user-1', 'quiz-1', {
        answers: { q1: '3', q2: '1' },
      });

      expect(result.passed).toBe(false);
      expect(result.xpGranted).toBe(0);
    });
  });
});