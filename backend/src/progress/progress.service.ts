import { Injectable } from '@nestjs/common';
import { Prisma, XpEventType } from '@prisma/client';
import { PrismaService } from '../common/prisma/prisma.service';

const XP_AMOUNT: Record<XpEventType, number> = {
  LESSON_COMPLETE: 10,
  QUIZ_PASS: 20,
  STREAK_DAY: 5,
};

const XP_PER_LEVEL = 100;

@Injectable()
export class ProgressService {
  constructor(private readonly prisma: PrismaService) {}

  /**
   * Concede XP, com anti-gaming: 1 evento por (userId, type, sourceId, dia).
   * Atualiza totalXp e level no User em transação.
   * Retorna o evento criado ou null se já houve evento equivalente hoje.
   */
  async grantXp(params: {
    userId: string;
    type: XpEventType;
    sourceId: string | null;
  }) {
    const { userId, type, sourceId } = params;
    const amount = XP_AMOUNT[type];

    return this.prisma.$transaction(async (tx) => {
      const startOfDay = new Date();
      startOfDay.setHours(0, 0, 0, 0);

      const already = await tx.xPEvent.findFirst({
        where: { userId, type, sourceId, createdAt: { gte: startOfDay } },
      });
      if (already) return { event: null, granted: 0 };

      const event = await tx.xPEvent.create({
        data: { userId, type, sourceId, amount },
      });

      const user = await tx.user.update({
        where: { id: userId },
        data: { totalXp: { increment: amount } },
      });
      const newLevel = Math.max(1, Math.floor(user.totalXp / XP_PER_LEVEL) + 1);
      if (newLevel !== user.level) {
        await tx.user.update({
          where: { id: userId },
          data: { level: newLevel },
        });
      }

      return { event, granted: amount };
    });
  }

  /**
   * Atualiza streak per-trail. Se a última atividade foi ontem, soma 1.
   * Se foi hoje, mantém. Caso contrário, reseta para 1.
   * Concede STREAK_DAY XP no primeiro registro do dia.
   */
  async touchStreak(params: { userId: string; trailId: string }) {
    const { userId, trailId } = params;
    const now = new Date();
    const today = new Date(now); today.setHours(0, 0, 0, 0);

    return this.prisma.$transaction(async (tx) => {
      const existing = await tx.streak.findUnique({
        where: { userId_trailId: { userId, trailId } },
      });

      let next: Prisma.StreakUpdateInput | Prisma.StreakCreateInput;
      let isFirstActivityToday = true;

      if (!existing) {
        next = {
          user: { connect: { id: userId } },
          trail: { connect: { id: trailId } },
          currentDays: 1,
          longestDays: 1,
          lastActivityAt: now,
        };
        await tx.streak.create({ data: next as Prisma.StreakCreateInput });
      } else {
        const last = existing.lastActivityAt
          ? new Date(existing.lastActivityAt)
          : null;
        const lastDay = last ? new Date(last) : null;
        if (lastDay) lastDay.setHours(0, 0, 0, 0);

        if (lastDay && lastDay.getTime() === today.getTime()) {
          isFirstActivityToday = false;
        }

        let current = existing.currentDays;
        if (isFirstActivityToday) {
          if (lastDay) {
            const diffDays = Math.round(
              (today.getTime() - lastDay.getTime()) / 86400000,
            );
            current = diffDays === 1 ? current + 1 : 1;
          } else {
            current = 1;
          }
        }

        await tx.streak.update({
          where: { userId_trailId: { userId, trailId } },
          data: {
            currentDays: current,
            longestDays: Math.max(existing.longestDays, current),
            lastActivityAt: now,
          },
        });
      }

      let granted = 0;
      if (isFirstActivityToday) {
        // Concede XP de streak (anti-gaming já trata duplicados no mesmo dia).
        const result = await tx.xPEvent.findFirst({
          where: {
            userId,
            type: 'STREAK_DAY',
            sourceId: trailId,
            createdAt: { gte: today },
          },
        });
        if (!result) {
          await tx.xPEvent.create({
            data: {
              userId,
              type: 'STREAK_DAY',
              sourceId: trailId,
              amount: XP_AMOUNT.STREAK_DAY,
            },
          });
          await tx.user.update({
            where: { id: userId },
            data: { totalXp: { increment: XP_AMOUNT.STREAK_DAY } },
          });
          granted = XP_AMOUNT.STREAK_DAY;
        }
      }

      const updated = await tx.streak.findUnique({
        where: { userId_trailId: { userId, trailId } },
      });
      return { streak: updated!, grantedStreakXp: granted };
    });
  }

  async summary(userId: string) {
    const user = await this.prisma.user.findUniqueOrThrow({
      where: { id: userId },
      select: { totalXp: true, level: true },
    });
    const xpToNextLevel = XP_PER_LEVEL - (user.totalXp % XP_PER_LEVEL);
    const streaks = await this.prisma.streak.findMany({
      where: { userId },
      include: { trail: { select: { id: true, title: true } } },
    });
    return {
      totalXp: user.totalXp,
      level: user.level,
      xpToNextLevel,
      xpPerLevel: XP_PER_LEVEL,
      streaks,
    };
  }
}
