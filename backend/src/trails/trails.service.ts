import { ForbiddenException, Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../common/prisma/prisma.service';

@Injectable()
export class TrailsService {
  constructor(private readonly prisma: PrismaService) {}

  list(userId: string) {
    return this.prisma.learningTrail.findMany({
      where: { createdById: userId },
      orderBy: { updatedAt: 'desc' },
      include: {
        paths: {
          orderBy: { order: 'asc' },
          include: { modules: { orderBy: { order: 'asc' } } },
        },
        streaks: { where: { userId } },
      },
    });
  }

  async getById(userId: string, trailId: string) {
    const trail = await this.prisma.learningTrail.findUnique({
      where: { id: trailId },
      include: {
        paths: {
          orderBy: { order: 'asc' },
          include: {
            modules: {
              orderBy: { order: 'asc' },
              include: {
                lessons: {
                  orderBy: { order: 'asc' },
                  include: {
                    progress: { where: { userId } },
                    quizzes: { select: { id: true, title: true, isCheckpoint: true } },
                  },
                },
                quizzes: { select: { id: true, title: true, isCheckpoint: true } },
              },
            },
          },
        },
        streaks: { where: { userId } },
      },
    });
    if (!trail) throw new NotFoundException('Trail not found');

    if (trail.visibility === 'PRIVATE' && trail.createdById !== userId) {
      throw new ForbiddenException('Trail is private');
    }
    return trail;
  }

  async delete(userId: string, trailId: string) {
    const trail = await this.prisma.learningTrail.findUnique({
      where: { id: trailId },
      select: { createdById: true },
    });
    if (!trail) throw new NotFoundException('Trail not found');
    if (trail.createdById !== userId) throw new ForbiddenException('Not your trail');

    await this.prisma.$transaction([
      this.prisma.streak.deleteMany({ where: { trailId } }),
      this.prisma.learningTrail.delete({ where: { id: trailId } }),
    ]);
  }
}
