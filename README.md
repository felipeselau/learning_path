# Learning Mesh

Trilhas de aprendizado geradas por IA com gamificação.

## Stack

### Backend
- **NestJS 10** + Prisma 5 + PostgreSQL 16
- **Auth:** JWT com refresh tokens
- **AI:** Groq (Llama) para geração de trilhas com docs service
- **Features:** Trails, Lessons, Quizzes, Progress, Streaks, XP, Badges, Notifications

### Frontend Prototype
- **React + shadcn/ui + Vite** (em `frontend-prototype/`)
- Protótipo da UI baseado no design Figma

### Mobile
- **Flutter** + MobX + GoRouter + dio
- Estrutura por features: auth, trails, lessons, quizzes, AI chat, leaderboard, progress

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
| `/api/trails` | Listar, Detalhes, Deletar |
| `/api/lessons` | Iniciar, Completar, Quiz attempts |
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

## Frontend Prototype

Protótipo da UI construído com React + shadcn/ui + Vite, baseado no design Figma.

```bash
cd frontend-prototype
npm install  # ou pnpm install
npm run dev
```

Acesse `http://localhost:5173`

---

## Mobile App

App Flutter com arquitetura por features (clean architecture):

```bash
cd mobile
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

### Features implementadas (scaffold):
- Auth (login/register)
- Trails (list, detail)
- Lessons (player)
- Quizzes
- AI Chat (geração de trilhas)
- Leaderboard
- Progress tracking

---

## Documentação

- [BACKEND_API.md](./BACKEND_API.md) - Referência completa da API
- [PRD - Learning Mesh MVP 1](https://github.com/felipeselau/learning_path/wiki) - Especificação do produto