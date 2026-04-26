# Learning Mesh — Backend

NestJS 10 + Prisma 5 + PostgreSQL 16 + JWT

## Setup

```bash
# 1. Criar .env a partir do exemplo
cp .env.example .env

# 2. Subir Postgres
docker compose up -d

# 3. Instalar dependências
npm install

# 4. Gerar Prisma Client e rodar migrations
npm run prisma:generate
DATABASE_URL="postgresql://learning_mesh:learning_mesh@localhost:5432/learning_mesh?schema=public" npx prisma migrate dev --name init

# 5. Rodar servidor
npm run start:dev
```

A API estará disponível em `http://localhost:3000/api`

## Scripts

| Comando | Descrição |
|---------|-----------|
| `npm run start:dev` | Desenvolvimento com hot-reload |
| `npm run start:prod` | Produção |
| `npm run lint` | Linting |
| `npm test` | Testes unitários |
| `npm run prisma:studio` | Prisma Studio (GUI) |
| `npm run db:seed` | Seed do banco |

## API Endpoints

| Método | Path | Descrição | Auth |
|--------|------|-----------|------|
| POST | `/auth/register` | Criar conta | ✗ |
| POST | `/auth/login` | Login | ✗ |
| GET | `/health` | Health check | ✗ |

Protegidos (JWT):
- GET `/trails` — Listar trilhas do usuário
- GET `/trails/:id` — Detalhar trilha
- GET `/lessons/:id` — Ver lição
- POST `/lessons/:id/start` — Iniciar lição
- POST `/lessons/:id/complete` — Completar lição
- GET `/quizzes/:id` — Ver quiz
- POST `/quizzes/:id/submit` — Enviar quiz
- GET `/progress/summary` — Dashboard usuário
- GET `/users/me` — Perfil usuário

## Variáveis de Ambiente

| Variável | Descrição | Padrão |
|----------|-----------|--------|
| `DATABASE_URL` | Conexão PostgreSQL | — |
| `PORT` | Porta do servidor | 3000 |
| `JWT_SECRET` | Segredo JWT | — |
| `JWT_EXPIRES_IN` | Expiração token | 7d |
| `GROQ_API_KEY` | Chave Groq AI | — |
| `GROQ_MODEL` | Modelo Groq | llama-3.1-8b-instant |

## Stack

- NestJS 10
- Prisma 5
- PostgreSQL 16
- Passport JWT
- Bcrypt
- Groq (Llama)