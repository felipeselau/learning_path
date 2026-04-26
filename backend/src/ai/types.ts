// Schema do JSON que o modelo deve retornar em /generate.
// Validamos manualmente no service para garantir invariantes do PRD.

export type Difficulty = 'BEGINNER' | 'INTERMEDIATE' | 'ADVANCED';
export type QuestionType = 'MULTIPLE_CHOICE' | 'SHORT_ANSWER' | 'CODE';

export interface AiQuestion {
  type: QuestionType;
  prompt: string;
  options?: string[] | null;
  correctAnswer: string;
  explanation: string;
}

export interface AiQuiz {
  title: string;
  passingScore?: number;
  questions: AiQuestion[];
}

export interface AiLesson {
  title: string;
  content: string;
  quiz?: AiQuiz;
}

export interface AiModule {
  title: string;
  description?: string;
  lessons: AiLesson[];
}

export interface AiPath {
  title: string;
  description?: string;
  modules: AiModule[];
}

export interface AiTrailOutput {
  title: string;
  topic: string;
  description?: string;
  difficulty: Difficulty;
  durationHours: number;
  prerequisites: string[];
  paths: AiPath[];
}
