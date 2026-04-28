import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../common/prisma/prisma.service';
import { ProgressService } from '../progress/progress.service';

@Injectable()
export class LessonsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly progress: ProgressService,
  ) {}

  async getOne(userId: string, lessonId: string) {
    const lesson = await this.prisma.lesson.findUnique({
      where: { id: lessonId },
      include: {
        module: { include: { path: { select: { trailId: true } } } },
        progress: { where: { userId } },
        quizzes: {
          include: {
            questions: { orderBy: { order: 'asc' } },
            attempts: {
              where: { userId },
              select: { passed: true, scorePct: true },
              take: 1,
            },
          },
        },
      },
    });
    if (!lesson) throw new NotFoundException('Lesson not found');
    return lesson;
  }

  async start(userId: string, lessonId: string) {
    const existing = await this.prisma.progress.findUnique({
      where: { userId_lessonId: { userId, lessonId } },
    });
    if (existing && existing.status !== 'NOT_STARTED') return existing;
    return this.prisma.progress.upsert({
      where: { userId_lessonId: { userId, lessonId } },
      update: { status: 'IN_PROGRESS', startedAt: new Date() },
      create: {
        userId,
        lessonId,
        status: 'IN_PROGRESS',
        startedAt: new Date(),
      },
    });
  }

  async complete(userId: string, lessonId: string, timeSpentSeconds: number) {
    const lesson = await this.prisma.lesson.findUnique({
      where: { id: lessonId },
      include: { module: { include: { path: true } } },
    });
    if (!lesson) throw new NotFoundException('Lesson not found');

    const progress = await this.prisma.progress.upsert({
      where: { userId_lessonId: { userId, lessonId } },
      update: {
        status: 'COMPLETED',
        completedAt: new Date(),
        timeSpentSeconds: { increment: timeSpentSeconds },
      },
      create: {
        userId,
        lessonId,
        status: 'COMPLETED',
        startedAt: new Date(),
        completedAt: new Date(),
        timeSpentSeconds,
      },
    });

    const xp = await this.progress.grantXp({
      userId,
      type: 'LESSON_COMPLETE',
      sourceId: lessonId,
    });
    const streak = await this.progress.touchStreak({
      userId,
      trailId: lesson.module.path.trailId,
    });

    return { progress, xpGranted: xp.granted, streak: streak.streak };
  }
}
