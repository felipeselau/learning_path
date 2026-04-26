import { Injectable } from '@nestjs/common';
import { PrismaService } from '../common/prisma/prisma.service';
import { BadgeType } from '@prisma/client';

@Injectable()
export class BadgesService {
  constructor(private readonly prisma: PrismaService) {}

  async list(userId: string) {
    const allBadges = await this.prisma.badge.findMany();
    const userBadges = await this.prisma.userBadge.findMany({
      where: { userId },
    });

    const earnedTypes = new Set(userBadges.map((ub) => ub.badgeType));

    return allBadges.map((badge) => ({
      ...badge,
      earned: earnedTypes.has(badge.type),
      earnedAt: userBadges.find((ub) => ub.badgeType === badge.type)?.earnedAt,
    }));
  }

  async checkAndAward(userId: string, event: { type: string; data?: unknown }) {
    const badges: Array<{ type: BadgeType; check: (data: { userId: string }) => Promise<boolean> }> = [
      {
        type: 'STREAK_7_DAYS',
        check: async ({ userId }) => {
          const streaks = await this.prisma.streak.findMany({
            where: { userId, currentDays: { gte: 7 } },
          });
          return streaks.length > 0;
        },
      },
      {
        type: 'POWER_LEARNER',
        check: async ({ userId }) => {
          const today = new Date();
          today.setHours(0, 0, 0, 0);
          const completedToday = await this.prisma.progress.count({
            where: {
              userId,
              status: 'COMPLETED',
              completedAt: { gte: today },
            },
          });
          return completedToday >= 3;
        },
      },
      {
        type: 'QUIZ_MASTER',
        check: async ({ userId }) => {
          const recentAttempts = await this.prisma.quizAttempt.findMany({
            where: { userId, passed: true },
            orderBy: { completedAt: 'desc' },
            take: 5,
          });
          if (recentAttempts.length < 5) return false;
          return recentAttempts.every((a) => a.scorePct >= 95);
        },
      },
    ];

    for (const badge of badges) {
      const alreadyEarned = await this.prisma.userBadge.findUnique({
        where: { userId_badgeType: { userId, badgeType: badge.type } },
      });
      if (alreadyEarned) continue;

      const earned = await badge.check({ userId });
      if (earned) {
        await this.prisma.userBadge.create({
          data: { userId, badgeType: badge.type },
        });
      }
    }
  }
}