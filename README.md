# Learning Mesh

Trilhas de aprendizado geradas por IA com gamificação.

## Stack

### Backend
- **NestJS 10** + Prisma 5 + PostgreSQL 16
- **Auth:** JWT com refresh tokens
- **AI:** Groq (Llama) para geração de trilhas
- **Features:** Trails, Lessons, Quizzes, Progress, Streaks, XP, Badges

### Mobile (em desenvolvimento)
- **Flutter** + MobX + GoRouter + dio

## Getting Started

### Backend

```bash
cd backend
cp .env.example .env
docker compose up -d
npm install
npx prisma migrate dev --name init
npx tsx prisma/seed.ts  # Dados de teste
npm run start:dev
```

API disponível em `http://localhost:3000/api`

### Credenciais de Teste
- **Email:** dev@learningmesh.com
- **Senha:** devpassword123

## API Endpoints

| Prefix | Recursos |
|--------|----------|
| `/api/auth` | Register, Login, Refresh |
| `/api/trails` | Listar, Detalhes |
| `/api/lessons` | Iniciar, Completar |
| `/api/quizzes` | Responder |
| `/api/ai` | Gerar trilhas (chat flow) |
| `/api/progress` | XP, Level, Streaks |
| `/api/badges` | Conquistas |
| `/api/notifications` | Preferências |

## Architecture

```
User → LearningTrail → Path → Module → Lesson [→ Quiz]
                                       └─→ [Quiz checkpoint do Module]
+ QuizAttempt, Progress, Streak (per-trail), XPEvent, AiSession, Badge
```

## Commits

```
docs: add BACKEND_API.md documentation
feat: add global error handling, rate limiting and health check
feat: add trails, lessons, quizzes, progress, badges, notifications modules
feat(auth): add JWT authentication with refresh tokens
feat(ai): add trail generation with Groq integration
chore: add NestJS base configuration with Prisma schema
```

## Documentação

- [BACKEND_API.md](./BACKEND_API.md) - Referência completa da API
- [PRD - Learning Mesh MVP 1](https://github.com/felipeselau/learning_path/wiki) - Especificação do produto