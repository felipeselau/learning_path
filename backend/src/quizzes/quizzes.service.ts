import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../common/prisma/prisma.service';
import { ProgressService } from '../progress/progress.service';

interface SubmitQuizDto {
  answers: Record<string, string>;
}

@Injectable()
export class QuizzesService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly progress: ProgressService,
  ) {}

  async getOne(quizId: string) {
    const quiz = await this.prisma.quiz.findUnique({
      where: { id: quizId },
      include: {
        questions: {
          orderBy: { order: 'asc' },
          select: {
            id: true,
            type: true,
            prompt: true,
            options: true,
            order: true,
          },
        },
      },
    });
    if (!quiz) throw new NotFoundException('Quiz not found');
    return quiz;
  }

  async submit(userId: string, quizId: string, dto: SubmitQuizDto) {
    const quiz = await this.prisma.quiz.findUnique({
      where: { id: quizId },
      include: {
        questions: { orderBy: { order: 'asc' } },
        lesson: { include: { module: { include: { path: true } } } },
        module: { include: { path: true } },
      },
    });
    if (!quiz) throw new NotFoundException('Quiz not found');

    const answersByQ = new Map(Object.entries(dto.answers));
    const corrected = quiz.questions.map((q) => {
      const value = (answersByQ.get(q.id) ?? '').trim();
      const correct =
        value.localeCompare(q.correctAnswer.trim(), undefined, {
          sensitivity: 'accent',
        }) === 0;
      return {
        questionId: q.id,
        value,
        correct,
        explanation: q.explanation,
        correctAnswer: q.correctAnswer,
      };
    });
    const correctCount = corrected.filter((c) => c.correct).length;
    const scorePct = Math.round((correctCount / quiz.questions.length) * 100);
    const passed = scorePct >= quiz.passingScore;

    const attempt = await this.prisma.quizAttempt.create({
      data: {
        userId,
        quizId,
        answers: corrected as unknown as object,
        scorePct,
        passed,
      },
    });

    // Recompensas
    let xpGranted = 0;
    let streak = null as null | Awaited<
      ReturnType<ProgressService['touchStreak']>
    >['streak'];
    if (passed) {
      const xp = await this.progress.grantXp({
        userId,
        type: 'QUIZ_PASS',
        sourceId: quizId,
      });
      xpGranted = xp.granted;

      const trailId =
        quiz.lesson?.module.path.trailId ?? quiz.module?.path.trailId;
      if (trailId) {
        const r = await this.progress.touchStreak({ userId, trailId });
        streak = r.streak;
      }
    }

    return {
      attempt,
      scorePct,
      passed,
      passingScore: quiz.passingScore,
      feedback: corrected,
      xpGranted,
      streak,
    };
  }
}
