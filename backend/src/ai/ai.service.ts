import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../common/prisma/prisma.service';
import { GroqService, ChatMessage } from './groq.service';
import { AiTrailOutput } from './types';
import {
  TRAIL_GATHERING_PROMPT,
  TRAIL_GENERATION_PROMPT,
} from './prompts';

@Injectable()
export class AiService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly groq: GroqService,
  ) {}

  async createSession(userId: string) {
    const messages = JSON.stringify([
      { role: 'system', content: TRAIL_GATHERING_PROMPT },
    ]);
    const session = await this.prisma.aiSession.create({
      data: {
        userId,
        state: 'GATHERING',
        messages,
      },
    });
    return { id: session.id, state: session.state };
  }

  async getSession(userId: string, sessionId: string) {
    const session = await this.prisma.aiSession.findFirst({
      where: { id: sessionId, userId },
    });
    if (!session) throw new NotFoundException('Session not found');
    return session;
  }

  async sendMessage(userId: string, sessionId: string, content: string) {
    const session = await this.getSession(userId, sessionId);
    const existingMessages: ChatMessage[] = typeof session.messages === 'string'
      ? JSON.parse(session.messages)
      : [];
    const messages = existingMessages.concat({
      role: 'user',
      content,
    });

    const reply = await this.groq.chat(messages);

    const newMessages = messages.concat({ role: 'assistant', content: reply });
    const isReady = GroqService.isReady(reply);
    const newState = isReady ? 'READY' : session.state;

    await this.prisma.aiSession.update({
      where: { id: sessionId },
      data: { state: newState, messages: JSON.stringify(newMessages) },
    });

    return {
      state: newState,
      reply: isReady ? this.parseReadyReply(reply) : reply,
    };
  }

  async generateTrail(userId: string, sessionId: string, retries = 0): Promise<{ trailId: string }> {
    const session = await this.getSession(userId, sessionId);
    if (session.state !== 'READY') {
      throw new Error('Session not ready for generation');
    }

    const existingMessages: ChatMessage[] = typeof session.messages === 'string'
      ? JSON.parse(session.messages)
      : [];
    
    const trailMessages = existingMessages.filter(m => {
      if (m.role === 'system') return false;
      if (m.role === 'assistant' && m.content.startsWith('[READY]')) return false;
      return true;
    });
    
    const messages: ChatMessage[] = [
      {
        role: 'system',
        content: TRAIL_GENERATION_PROMPT,
      },
      ...trailMessages,
    ];

    const raw = await this.groq.chat(messages, { temperature: 0.7, maxTokens: 4000 });

    let trailOutput: AiTrailOutput;
    try {
      const json = GroqService.extractJson(raw);
      trailOutput = JSON.parse(json);
    } catch {
      throw new Error('Invalid JSON from AI');
    }

    const validationError = this.validateTrail(trailOutput);
    if (validationError) {
      if (retries < 2) {
        messages.push(
          { role: 'assistant', content: raw },
          { role: 'user', content: `Sua resposta anterior não seguiu as regras. Corrija: ${validationError}. Gere o JSON novamente.` },
        );
        return this.generateTrail(userId, sessionId, retries + 1);
      }
      throw new Error('Trail generation failed: ' + validationError);
    }

    const trail = await this.saveTrail(userId, sessionId, trailOutput);

    await this.prisma.aiSession.update({
      where: { id: sessionId },
      data: { state: 'DONE' },
    });

    return { trailId: trail.id };
  }

  private parseReadyReply(content: string): { topic: string; level: string; hours: number; focus: string } {
    const match = content.match(/\[READY\]\s*topic="([^"]+)"\s*level="([^"]+)"\s*hours=(\d+)\s*(?:focus="([^"]*)")?/);
    if (!match) {
      return { topic: 'unknown', level: 'beginner', hours: 1, focus: '' };
    }
    return {
      topic: match[1],
      level: match[2],
      hours: parseInt(match[3], 10),
      focus: match[4] || '',
    };
  }

  private validateTrail(output: AiTrailOutput): string | null {
    if (!output.paths || output.paths.length < 1) {
      return 'Trail must have at least 1 path';
    }
    for (const path of output.paths) {
      if (!path.modules || path.modules.length < 2) {
        return 'Each path must have at least 2 modules';
      }
      for (const mod of path.modules) {
        if (!mod.lessons || mod.lessons.length < 3) {
          return 'Each module must have at least 3 lessons';
        }
        for (const lesson of mod.lessons) {
          if (!lesson.quiz) {
            return `Lesson "${lesson.title}" is missing a quiz`;
          }
          if (!lesson.quiz.questions || lesson.quiz.questions.length < 2) {
            return `Lesson "${lesson.title}" must have at least 2 questions in quiz`;
          }
          for (const q of lesson.quiz.questions) {
            if (!q.explanation || q.explanation.trim().length === 0) {
              return 'Every question must have a non-empty explanation';
            }
            if (!q.options || q.options.length < 2) {
              return 'Every question must have at least 2 options';
            }
            if (!q.options.includes(q.correctAnswer)) {
              return `Correct answer "${q.correctAnswer}" must be one of the options`;
            }
          }
        }
      }
    }
    return null;
  }

  private async saveTrail(userId: string, sessionId: string, output: AiTrailOutput) {
    return this.prisma.$transaction(async (tx) => {
      const trail = await tx.learningTrail.create({
        data: {
          title: output.title,
          topic: output.topic,
          description: output.description,
          difficulty: output.difficulty,
          durationHours: output.durationHours,
          prerequisites: output.prerequisites,
          createdById: userId,
          generatedFromAiSessionId: sessionId,
        },
      });

      for (const pathData of output.paths) {
        const path = await tx.path.create({
          data: {
            trailId: trail.id,
            title: pathData.title,
            description: pathData.description,
            order: output.paths.indexOf(pathData),
          },
        });

        for (const modData of pathData.modules) {
          const mod = await tx.module.create({
            data: {
              pathId: path.id,
              title: modData.title,
              description: modData.description,
              order: pathData.modules.indexOf(modData),
            },
          });

          for (const lessonData of modData.lessons) {
            const lesson = await tx.lesson.create({
              data: {
                moduleId: mod.id,
                title: lessonData.title,
                content: lessonData.content,
                order: modData.lessons.indexOf(lessonData),
              },
            });

            if (lessonData.quiz) {
              const quiz = await tx.quiz.create({
                data: {
                  title: lessonData.quiz.title,
                  passingScore: lessonData.quiz.passingScore || 60,
                  lessonId: lesson.id,
                },
              });

              for (const q of lessonData.quiz.questions) {
                const optionsValue = q.options 
                  ? JSON.stringify(q.options) 
                  : undefined;
                await tx.question.create({
                  data: {
                    quizId: quiz.id,
                    type: q.type,
                    prompt: q.prompt,
                    options: optionsValue,
                    correctAnswer: q.correctAnswer,
                    explanation: q.explanation,
                    order: lessonData.quiz.questions.indexOf(q),
                  },
                });
              }
            }
          }
        }
      }

      return trail;
    });
  }
}