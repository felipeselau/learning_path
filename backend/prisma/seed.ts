import { PrismaClient, BadgeType } from '@prisma/client';
import * as bcrypt from 'bcrypt';

const prisma = new PrismaClient();

async function main() {
  await prisma.badge.upsert({
    where: { type: BadgeType.STREAK_7_DAYS },
    update: {},
    create: {
      type: BadgeType.STREAK_7_DAYS,
      name: 'Fogo 7 Dias de Sequencia',
      description: 'Complete 7 dias de estudo sem pausa',
      icon: 'fogo',
    },
  });

  await prisma.badge.upsert({
    where: { type: BadgeType.POWER_LEARNER },
    update: {},
    create: {
      type: BadgeType.POWER_LEARNER,
      name: 'Aprendiz Power',
      description: 'Complete 3 lições em um dia',
      icon: 'raio',
    },
  });

  await prisma.badge.upsert({
    where: { type: BadgeType.QUIZ_MASTER },
    update: {},
    create: {
      type: BadgeType.QUIZ_MASTER,
      name: 'Mestre dos Quizzes',
      description: 'Acerte 95% em 5 quizzes consecutivos',
      icon: 'chapeu',
    },
  });

  const passwordHash = await bcrypt.hash('devpassword123', 10);
  const testUser = await prisma.user.upsert({
    where: { email: 'dev@learningmesh.com' },
    update: {},
    create: {
      email: 'dev@learningmesh.com',
      passwordHash,
      displayName: 'Dev User',
      timezone: 'America/Sao_Paulo',
      notificationPrefs: { create: {} },
    },
  });

  const existingTrail = await prisma.learningTrail.findFirst({
    where: { title: 'JavaScript Fundamentals' },
  });

  if (!existingTrail) {
    const trail = await prisma.learningTrail.create({
      data: {
        title: 'JavaScript Fundamentals',
        topic: 'JavaScript',
        description: 'Aprenda os fundamentos da linguagem mais popular do mundo',
        difficulty: 'BEGINNER',
        durationHours: 10,
        prerequisites: [],
        createdById: testUser.id,
        visibility: 'PUBLIC',
        moderationStatus: 'APPROVED',
        paths: {
          create: [{
            title: 'Fundamentos',
            description: 'Conceitos basicos do JavaScript',
            order: 0,
            modules: {
              create: [{
                title: 'Variaveis e Tipos',
                description: 'Aprenda sobre var, let, const e tipos de dados',
                order: 0,
                lessons: {
                  create: [
                    {
                      title: 'O que sao Variaveis',
                      content: 'Variaveis sao containers para armazenar dados. Em JavaScript, temos tres formas: var (escopo de funcao, legacy), let (escopo de bloco), e const (nao pode ser reatribuido). Use const por padrao, let quando precisar reatribuir.',
                      order: 0,
                    },
                    {
                      title: 'Tipos de Dados',
                      content: 'Tipos primitivos em JavaScript: String (textos), Number (numeros), Boolean (true/false), undefined (nao atribuido), null (intencionalmente vazio). Arrays e objetos sao do tipo object.',
                      order: 1,
                    },
                    {
                      title: 'Operadores',
                      content: 'Operadores: Aritmeticos (+, -, *, /, %), Comparacao (==, ===, !=, >, <), Logicos (&&, ||, !), Ternario (condicao ? a : b). Use === ao inves de == para comparacao estrita.',
                      order: 2,
                    },
                  ],
                },
              }],
            },
          }],
        },
      },
      include: {
        paths: {
          include: {
            modules: {
              include: {
                lessons: true,
              },
            },
          },
        },
      },
    });

    const lesson1 = trail.paths[0].modules[0].lessons[0];
    const lesson2 = trail.paths[0].modules[0].lessons[1];
    const lesson3 = trail.paths[0].modules[0].lessons[2];

    await prisma.quiz.create({
      data: {
        title: 'Teste: Variaveis',
        passingScore: 70,
        lessonId: lesson1.id,
        questions: {
          create: [
            {
              type: 'MULTIPLE_CHOICE',
              prompt: 'Qual palavra-chave deve ser usada para declarar uma constante em JavaScript?',
              options: ['var', 'let', 'const', 'constant'],
              correctAnswer: 'const',
              explanation: 'A palavra-chave const e usada para declarar constantes em JavaScript. Ela impede a reatribuicao do valor.',
              order: 0,
            },
            {
              type: 'MULTIPLE_CHOICE',
              prompt: 'Qual e a principal diferenca entre let e var?',
              options: ['let e mais rapido que var', 'let tem escopo de bloco, var tem escopo de funcao', 'let so pode ser usado em arrays', 'var nao existe mais'],
              correctAnswer: 'let tem escopo de bloco, var tem escopo de funcao',
              explanation: 'A principal diferenca e que let tem escopo de bloco (apenas dentro do onde foi definido), enquanto var tem escopo de funcao.',
              order: 1,
            },
          ],
        },
      },
    });

    await prisma.quiz.create({
      data: {
        title: 'Teste: Tipos de Dados',
        passingScore: 70,
        lessonId: lesson2.id,
        questions: {
          create: [
            {
              type: 'MULTIPLE_CHOICE',
              prompt: 'Qual e o typeof de uma array vazia []?',
              options: ['array', 'object', 'undefined', 'null'],
              correctAnswer: 'object',
              explanation: 'Arrays sao objetos em JavaScript. Por isso typeof [] retorna object. Use Array.isArray() para verificar arrays.',
              order: 0,
            },
            {
              type: 'MULTIPLE_CHOICE',
              prompt: 'Qual a diferenca entre null e undefined?',
              options: ['Sao iguais', 'null e intencional, undefined e nao atribuido', 'undefined e para strings', 'null e mais rapido'],
              correctAnswer: 'null e intencional, undefined e nao atribuido',
              explanation: 'null representa ausencia intencional de valor, enquanto undefined indica que uma variavel foi declarada mas nenhum valor foi atribuido.',
              order: 1,
            },
          ],
        },
      },
    });

    await prisma.quiz.create({
      data: {
        title: 'Teste: Operadores',
        passingScore: 70,
        lessonId: lesson3.id,
        questions: {
          create: [
            {
              type: 'MULTIPLE_CHOICE',
              prompt: 'Qual e o resultado de 5 === "5"?',
              options: ['true', 'false', 'undefined', 'Erro'],
              correctAnswer: 'false',
              explanation: 'O operador === verifica igualdade estrita, comparando valor E tipo. Como 5 e number e "5" e string, o resultado e false.',
              order: 0,
            },
          ],
        },
      },
    });

    console.log('Trail "' + trail.title + '" created');
  }

  console.log('Seed completed');
  console.log('Test user: dev@learningmesh.com / devpassword123');
}

main()
  .catch((e) => console.error(e))
  .finally(() => prisma.$disconnect());