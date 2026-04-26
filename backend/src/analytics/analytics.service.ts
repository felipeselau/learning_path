import { Injectable } from '@nestjs/common';
import { PrismaService } from '../common/prisma/prisma.service';
import { AnalyticsEventType } from '@prisma/client';

@Injectable()
export class AnalyticsService {
  constructor(private readonly prisma: PrismaService) {}

  async logEvent(event: {
    userId?: string;
    type: AnalyticsEventType;
    trailId?: string;
    sourceId?: string;
    metadata?: Record<string, unknown>;
  }) {
    return this.prisma.analyticsEvent.create({
      data: {
        userId: event.userId,
        eventType: event.type,
        trailId: event.trailId,
        sourceId: event.sourceId,
        metadata: event.metadata ? JSON.stringify(event.metadata) : undefined,
      },
    });
  }

  async getLeaderboard(trailId: string, limit = 100) {
    const trails = await this.prisma.learningTrail.findMany({
      where: { id: trailId },
      include: {
        streaks: {
          orderBy: { currentDays: 'desc' },
          take: limit,
          include: {
            user: { select: { id: true, displayName: true } },
          },
        },
      },
    });

    if (!trails.length) return [];

    const trail = trails[0];
    return trail.streaks.map((s, index) => ({
      rank: index + 1,
      userId: s.user.id,
      displayName: s.user.displayName,
      currentDays: s.currentDays,
      totalXp: 0,
    }));
  }

  async getAdminStats() {
    const now = new Date();
    const day1 = new Date(now);
    day1.setDate(day1.getDate() - 1);
    const day7 = new Date(now);
    day7.setDate(day7.getDate() - 7);

    const [totalUsers, d1Retention, d7Retention, totalTrails, totalLessons, avgQuizScore] =
      await Promise.all([
        this.prisma.user.count(),
        this.prisma.user.count({
          where: { createdAt: { gte: day1 } },
        }),
        this.prisma.user.count({
          where: { createdAt: { gte: day7 } },
        }),
        this.prisma.learningTrail.count(),
        this.prisma.progress.count({
          where: { status: 'COMPLETED' },
        }),
        this.prisma.quizAttempt.aggregate({
          _avg: { scorePct: true },
        }),
      ]);

    return {
      totalUsers,
      d1Retention,
      d7Retention,
      totalTrails,
      totalLessonsCompleted: totalLessons,
      avgQuizScore: avgQuizScore._avg.scorePct || 0,
    };
  }
}