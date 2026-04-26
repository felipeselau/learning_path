import { Test, TestingModule } from '@nestjs/testing';
import { NotFoundException } from '@nestjs/common';
import { AiService } from './ai.service';
import { GroqService } from './groq.service';
import { PrismaService } from '../common/prisma/prisma.service';

describe('AiService', () => {
  let service: AiService;
  let prisma: PrismaService;
  let groq: GroqService;

  const mockSession = {
    id: 'session-1',
    userId: 'user-1',
    state: 'GATHERING',
    messages: '[]',
    createdAt: new Date(),
    updatedAt: new Date(),
  };

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        AiService,
        {
          provide: PrismaService,
          useValue: {
            aiSession: {
              create: jest.fn().mockResolvedValue(mockSession),
              findFirst: jest.fn().mockResolvedValue(mockSession),
              update: jest.fn().mockResolvedValue(mockSession),
            },
            learningTrail: {
              create: jest.fn(),
            },
            $transaction: jest.fn((fn) => fn({})),
          },
        },
        {
          provide: GroqService,
          useValue: {
            chat: jest.fn().mockResolvedValue('Understood. What topic do you want to learn about?'),
            isReady: jest.fn(),
            extractJson: jest.fn(),
          },
        },
      ],
    }).compile();

    service = module.get<AiService>(AiService);
    prisma = module.get<PrismaService>(PrismaService);
    groq = module.get<GroqService>(GroqService);
  });

  describe('createSession', () => {
    it('should create a new AI session', async () => {
      const result = await service.createSession('user-1');

      expect(result.id).toBeDefined();
      expect(result.state).toBe('GATHERING');
      expect(prisma.aiSession.create).toHaveBeenCalled();
    });
  });

  describe('getSession', () => {
    it('should return session if found', async () => {
      const result = await service.getSession('user-1', 'session-1');

      expect(result.id).toBe('session-1');
    });

    it('should throw if not found', async () => {
      (prisma.aiSession.findFirst as jest.Mock).mockResolvedValue(null);

      await expect(service.getSession('user-1', 'invalid')).rejects.toThrow(
        NotFoundException,
      );
    });
  });
});