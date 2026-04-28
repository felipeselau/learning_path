import { useState } from 'react';
import { Tabs, TabsContent, TabsList, TabsTrigger } from './ui/tabs';
import { Card } from './ui/card';
import { Progress } from './ui/progress';
import { ArrowRight, Flame, BookOpen, Target } from 'lucide-react';

interface Trail {
  id: string;
  title: string;
  difficulty: 'Básico' | 'Intermediário' | 'Avançado';
  progress: number;
  totalModules: number;
  completedModules: number;
  streak: number;
  nextLesson: string;
}

const mockActiveTrails: Trail[] = [
  {
    id: '1',
    title: 'React Hooks Avançados',
    difficulty: 'Intermediário',
    progress: 50,
    totalModules: 12,
    completedModules: 6,
    streak: 3,
    nextLesson: 'useCallback e useMemo',
  },
  {
    id: '2',
    title: 'TypeScript para Iniciantes',
    difficulty: 'Básico',
    progress: 25,
    totalModules: 8,
    completedModules: 2,
    streak: 7,
    nextLesson: 'Tipos Básicos',
  },
  {
    id: '3',
    title: 'Design Patterns em JavaScript',
    difficulty: 'Avançado',
    progress: 75,
    totalModules: 10,
    completedModules: 7,
    streak: 5,
    nextLesson: 'Observer Pattern',
  },
];

const mockCompletedTrails: Trail[] = [
  {
    id: '4',
    title: 'Fundamentos de HTML e CSS',
    difficulty: 'Básico',
    progress: 100,
    totalModules: 6,
    completedModules: 6,
    streak: 0,
    nextLesson: '',
  },
];

function TrailCard({ trail }: { trail: Trail }) {
  const difficultyColors = {
    Básico: 'bg-success/10 text-success',
    Intermediário: 'bg-primary/10 text-primary',
    Avançado: 'bg-streak-flame/10 text-streak-flame',
  };

  return (
    <Card className="p-5 hover:shadow-md transition-shadow cursor-pointer">
      <div className="flex items-start justify-between mb-3">
        <div className="flex-1">
          <div className={`inline-block px-2 py-1 rounded-md text-xs mb-2 ${difficultyColors[trail.difficulty]}`}>
            {trail.difficulty}
          </div>
          <h4 className="text-foreground">{trail.title}</h4>
          {trail.nextLesson && (
            <p className="text-sm text-muted-foreground mt-1">
              Próximo: {trail.nextLesson}
            </p>
          )}
        </div>
        <ArrowRight className="w-5 h-5 text-muted-foreground flex-shrink-0 ml-2" />
      </div>

      <div className="flex items-center gap-4 mb-3">
        <div className="relative w-16 h-16">
          <svg className="w-16 h-16 transform -rotate-90">
            <circle
              cx="32"
              cy="32"
              r="28"
              stroke="currentColor"
              strokeWidth="4"
              fill="none"
              className="text-muted/30"
            />
            <circle
              cx="32"
              cy="32"
              r="28"
              stroke="currentColor"
              strokeWidth="4"
              fill="none"
              strokeDasharray={`${2 * Math.PI * 28}`}
              strokeDashoffset={`${2 * Math.PI * 28 * (1 - trail.progress / 100)}`}
              className="text-primary transition-all duration-500"
              strokeLinecap="round"
            />
          </svg>
          <div className="absolute inset-0 flex items-center justify-center">
            <span className="text-sm">{trail.progress}%</span>
          </div>
        </div>

        <div className="flex-1 space-y-2">
          <div className="flex items-center gap-2">
            <BookOpen className="w-4 h-4 text-muted-foreground" />
            <span className="text-sm text-muted-foreground">
              {trail.completedModules}/{trail.totalModules} módulos
            </span>
          </div>
          {trail.streak > 0 && (
            <div className="flex items-center gap-2">
              <Flame className="w-4 h-4 text-streak-flame fill-current" />
              <span className="text-sm text-muted-foreground">
                {trail.streak} dias consecutivos
              </span>
            </div>
          )}
        </div>
      </div>

      {trail.progress < 100 && (
        <Progress value={trail.progress} className="h-2" />
      )}
    </Card>
  );
}

export function TrailsScreen() {
  const [activeTab, setActiveTab] = useState('active');

  return (
    <div className="flex flex-col pb-24 px-4 pt-6 max-w-2xl mx-auto">
      <div className="mb-6">
        <h1 className="text-foreground mb-2">Minhas Trilhas</h1>
        <p className="text-muted-foreground">Acompanhe seu progresso de aprendizado</p>
      </div>

      <Tabs value={activeTab} onValueChange={setActiveTab} className="w-full">
        <TabsList className="w-full grid grid-cols-2 mb-6">
          <TabsTrigger value="active">Ativas</TabsTrigger>
          <TabsTrigger value="completed">Concluídas</TabsTrigger>
        </TabsList>

        <TabsContent value="active" className="space-y-4 mt-0">
          {mockActiveTrails.map((trail) => (
            <TrailCard key={trail.id} trail={trail} />
          ))}
        </TabsContent>

        <TabsContent value="completed" className="space-y-4 mt-0">
          {mockCompletedTrails.map((trail) => (
            <TrailCard key={trail.id} trail={trail} />
          ))}
          {mockCompletedTrails.length === 0 && (
            <div className="text-center py-12">
              <Target className="w-12 h-12 text-muted-foreground mx-auto mb-4 opacity-50" />
              <p className="text-muted-foreground">Nenhuma trilha concluída ainda</p>
              <p className="text-sm text-muted-foreground mt-2">
                Complete suas primeiras trilhas para vê-las aqui!
              </p>
            </div>
          )}
        </TabsContent>
      </Tabs>
    </div>
  );
}
