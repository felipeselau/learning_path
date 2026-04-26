# API Reference — Learning Mesh Backend

Base URL: `http://localhost:3000/api`

Autenticação: JWT Bearer token no header `Authorization: Bearer <token>`

---

## Auth

### `POST /auth/register`
Registra novo usuário.

**Body:**
```json
{
  "email": "string (email válido)",
  "password": "string (min 8 caracteres)",
  "displayName": "string (min 2 caracteres)",
  "timezone": "string (opcional)",
  "mainGoal": "string (opcional)"
}
```

**Resposta:** `{ "accessToken": "string", "user": {...} }`

---

### `POST /auth/login`
Login com email e senha.

**Body:**
```json
{
  "email": "string",
  "password": "string"
}
```

**Resposta:**
```json
{
  "accessToken": "string",
  "refreshToken": "string",
  "user": { "id": "string", "email": "string", "displayName": "string" }
}
```

---

### `POST /auth/refresh`
Renova access token usando refresh token (com rotação).

**Body:**
```json
{
  "refreshToken": "string"
}
```

**Resposta:** Mesmo formato de `/auth/login`

**Nota:** Refresh tokens são de uso único (rotação automática).

---

### `GET /auth/me`
Retorna dados do usuário autenticado.

**Auth:** Required

**Resposta:** `{ "id": "string", "email": "string", "displayName": "string", ... }`

---

## Users

### `GET /users/me`
Retorna dados do usuário autenticado (redundante com `/auth/me`).

**Auth:** Required

---

## Trails

### `GET /trails`
Lista todas as trilhas do usuário.

**Auth:** Required

**Resposta:** `Trails[]`

---

### `GET /trails/:id`
Retorna detalhes de uma trilha específica.

**Auth:** Required

**Resposta:** `Trail` com módulos e lições

---

## Lessons

### `GET /lessons/:id`
Retorna detalhes de uma lição.

**Auth:** Required

---

### `POST /lessons/:id/start`
Marca o início de uma lição (cria registro de progresso).

**Auth:** Required

---

### `POST /lessons/:id/complete`
Completa uma lição e registra tempo gasto.

**Auth:** Required

**Body:**
```json
{
  "timeSpentSeconds": "number (opcional)"
}
```

**Efeito colateral:** +10 XP, atualização de streak

---

## Quizzes

### `GET /quizzes/:id`
Retorna questões do quiz (sem gabarito).

**Auth:** Required

---

### `POST /quizzes/:id/submit`
Submete respostas do quiz.

**Auth:** Required

**Body:**
```json
{
  "answers": { "questionId": "selectedOptionId" }
}
```

**Efeito colateral:** +20 XP se aprovado (≥70%), registro de tentativa

---

## AI (Geração de Trilha)

Fluxo de geração de trilha via chat:

1. `POST /ai/session` → Cria sessão
2. `POST /ai/session/:id/message` → Troca mensagens
3. `POST /ai/session/:id/generate` → Gera trilha final

### `POST /ai/session`
Cria nova sessão de geração de trilha.

**Auth:** Required

**Resposta:** `{ "id": "string", "status": "gathering" }`

---

### `GET /ai/session/:id`
Retorna estado atual da sessão.

**Auth:** Required

**Status:** `gathering` | `ready` | `done`

---

### `POST /ai/session/:id/message`
Envia mensagem para a IA durante o chat de gathering.

**Auth:** Required

**Body:**
```json
{
  "content": "string (min 1 caractere)"
}
```

---

### `POST /ai/session/:id/generate`
Gera a trilha final baseada no contexto da sessão.

**Auth:** Required

---

## Progress

### `GET /progress/me`
Retorna resumo de progresso do usuário.

**Auth:** Required

**Resposta:**
```json
{
  "totalXp": "number",
  "level": "number",
  "streaks": [{ "trailId": "string", "currentStreak": "number", "lastActivityDate": "date" }],
  "lessonsCompleted": "number",
  "quizzesPassed": "number"
}
```

---

## Badges

### `GET /badges`
Lista badges conquistados pelo usuário.

**Auth:** Required

---

## Notifications

### `GET /notifications/prefs`
Retorna preferências de notificação do usuário.

**Auth:** Required

---

### `PUT /notifications/prefs`
Atualiza preferências de notificação.

**Auth:** Required

**Body:**
```json
{
  "pushEnabled": "boolean",
  "reminderDays": ["number"],
  "reminderTime": "string (HH:MM)"
}
```

---

## Analytics

### `GET /analytics/leaderboard/:trailId`
Retorna leaderboard de uma trilha.

**Auth:** Não requerida

**Query:** `?limit=number` (default: 100)

---

## Admin

### `GET /admin/stats`
Estatísticas globais do sistema.

**Auth:** Required (JWT)

---

## Health

### `GET /health`
Health check público.

**Resposta:**
```json
{
  "status": "ok",
  "timestamp": "ISO string",
  "uptime": "number (segundos)"
}
```

---

## DTOs de Request

### RegisterDto
```typescript
{
  email: string;         // @IsEmail
  password: string;      // @IsString @MinLength(8)
  displayName: string;  // @IsString @MinLength(2)
  timezone?: string;    // @IsOptional @IsString
  mainGoal?: string;    // @IsOptional @IsString
}
```

### LoginDto
```typescript
{
  email: string;    // @IsEmail
  password: string; // @IsString @MinLength(8)
}
```

### RefreshTokenDto
```typescript
{
  refreshToken: string; // @IsString
}
```

### SendMessageDto
```typescript
{
  content: string; // @IsString @MinLength(1)
}
```

### CompleteLessonDto
```typescript
{
  timeSpentSeconds?: number;
}
```

### SubmitQuizDto
```typescript
{
  answers: Record<string, string>; // questionId -> selectedOptionId
}
```

### UpdateNotificationPrefsDto
```typescript
{
  pushEnabled?: boolean;
  reminderDays?: number[];
  reminderTime?: string;
}
```

---

## Modelo de Domínio

```
User
 └─ LearningTrail
     └─ Path (ordem dentro da trail)
         └─ Module
             └─ Lesson
                 └─ Quiz (por lição ou checkpoint)
```

**Entidades relacionadas:**
- `QuizAttempt` — tentativas de quiz por usuário
- `Progress` — progresso por lição
- `Streak` — streak por trail (reset à meia-noite no timezone do user)
- `XPEvent` — eventos de XP (anti-gaming: 1 por dia por tipo/fonte)
- `AiSession` — sessão de geração de trilha
- `Badge`, `UserBadge` — badges
- `NotificationPreference` — preferências de notificação
- `RefreshToken` — tokens de renovação (uso único)

---

## Códigos de Erro HTTP

| Código | Significado |
|--------|-------------|
| 400 | Bad Request — DTO inválido ou payload malformado |
| 401 | Unauthorized — Token inválido, expirado ou refresh token inválido |
| 403 | Forbidden — Acesso negado ao recurso |
| 404 | Not Found — Recurso não encontrado |
| 409 | Conflict — Email já registrado |
| 429 | Too Many Requests — Rate limit excedido |
| 500 | Internal Server Error — Erro inesperado |
| 503 | Service Unavailable — API externa (Groq) indisponível |

**Formato de erro:**
```json
{
  "statusCode": 400,
  "message": "Descrição do erro",
  "error": "Bad Request"
}
```

---

## Rate Limiting

- **Geral:** 100 requests por minuto por IP
- **AI endpoints:** Sujeito a limites adicionais da API Groq
- Header `Retry-After` enviado quando rate limit excedido

---

## Development

### Credenciais de Teste
- **Email:** dev@learningmesh.com
- **Senha:** devpassword123

### Seed Data
Executar `npm run seed` para popular banco com dados de teste.

### Variáveis de Ambiente
```bash
DATABASE_URL=postgresql://...
GROQ_API_KEY=...
JWT_SECRET=...
PORT=3000
```