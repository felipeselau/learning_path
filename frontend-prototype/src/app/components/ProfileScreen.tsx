import { Card } from './ui/card';
import { Badge } from './ui/badge';
import { Star, Trophy, Flame, Zap, Award, Target } from 'lucide-react';
import { Progress } from './ui/progress';

interface BadgeItem {
  id: string;
  name: string;
  description: string;
  icon: any;
  earned: boolean;
  color: string;
}

const mockBadges: BadgeItem[] = [
  {
    id: '1',
    name: 'Sequência 7 Dias',
    description: 'Complete lições por 7 dias seguidos',
    icon: Flame,
    earned: true,
    color: 'text-streak-flame',
  },
  {
    id: '2',
    name: 'Aprendiz Poderoso',
    description: 'Complete 3 lições em um único dia',
    icon: Zap,
    earned: true,
    color: 'text-xp-gold',
  },
  {
    id: '3',
    name: 'Mestre dos Quizzes',
    description: 'Acerte 95%+ em 5 quizzes',
    icon: Award,
    earned: false,
    color: 'text-primary',
  },
  {
    id: '4',
    name: 'Primeiro Passos',
    description: 'Complete sua primeira trilha',
    icon: Target,
    earned: true,
    color: 'text-success',
  },
];

export function ProfileScreen() {
  const userLevel = 5;
  const totalXP = 475;
  const streakDays = 7;
  const completedTrails = 1;
  const activeTrails = 3;
  const quizzesCompleted = 8;

  return (
    <div className="flex flex-col pb-24 px-4 pt-6 max-w-2xl mx-auto">
      <div className="flex flex-col items-center mb-8">
        <div className="w-24 h-24 rounded-full bg-gradient-to-br from-purple-gradient-start to-purple-gradient-end flex items-center justify-center text-white text-3xl mb-4">
          JD
        </div>
        <h2 className="text-foreground mb-2">João Developer</h2>
        <div className="flex items-center gap-2">
          <Badge variant="outline" className="px-3 py-1 bg-primary/10 text-primary border-primary/20">
            <Star className="w-4 h-4 mr-1 fill-current" />
            Level {userLevel}
          </Badge>
        </div>
      </div>

      <div className="grid grid-cols-3 gap-3 mb-8">
        <Card className="p-4 text-center">
          <div className="text-2xl text-foreground mb-1">{totalXP}</div>
          <div className="text-xs text-muted-foreground">Total XP</div>
        </Card>
        <Card className="p-4 text-center">
          <div className="text-2xl text-foreground mb-1">{streakDays}</div>
          <div className="text-xs text-muted-foreground">Sequência</div>
        </Card>
        <Card className="p-4 text-center">
          <div className="text-2xl text-foreground mb-1">{completedTrails}</div>
          <div className="text-xs text-muted-foreground">Concluídas</div>
        </Card>
      </div>

      <div className="mb-8">
        <h3 className="mb-4 text-foreground">Estatísticas</h3>
        <Card className="p-5 space-y-4">
          <div className="flex items-center justify-between">
            <div className="flex items-center gap-3">
              <div className="w-10 h-10 rounded-full bg-primary/10 flex items-center justify-center">
                <Trophy className="w-5 h-5 text-primary" />
              </div>
              <div>
                <div className="text-sm text-foreground">Trilhas Ativas</div>
                <div className="text-xs text-muted-foreground">Em progresso</div>
              </div>
            </div>
            <div className="text-xl text-foreground">{activeTrails}</div>
          </div>

          <div className="flex items-center justify-between">
            <div className="flex items-center gap-3">
              <div className="w-10 h-10 rounded-full bg-success/10 flex items-center justify-center">
                <Target className="w-5 h-5 text-success" />
              </div>
              <div>
                <div className="text-sm text-foreground">Quizzes Completados</div>
                <div className="text-xs text-muted-foreground">Total realizado</div>
              </div>
            </div>
            <div className="text-xl text-foreground">{quizzesCompleted}</div>
          </div>

          <div className="flex items-center justify-between">
            <div className="flex items-center gap-3">
              <div className="w-10 h-10 rounded-full bg-streak-flame/10 flex items-center justify-center">
                <Flame className="w-5 h-5 text-streak-flame fill-current" />
              </div>
              <div>
                <div className="text-sm text-foreground">Maior Sequência</div>
                <div className="text-xs text-muted-foreground">Dias consecutivos</div>
              </div>
            </div>
            <div className="text-xl text-foreground">{streakDays}</div>
          </div>
        </Card>
      </div>

      <div>
        <h3 className="mb-4 text-foreground">Conquistas</h3>
        <div className="grid grid-cols-2 gap-3">
          {mockBadges.map((badge) => {
            const Icon = badge.icon;
            return (
              <Card
                key={badge.id}
                className={`p-4 text-center ${
                  badge.earned ? '' : 'opacity-40'
                }`}
              >
                <div className={`w-16 h-16 rounded-full ${badge.earned ? 'bg-gradient-to-br from-purple-gradient-start to-purple-gradient-end' : 'bg-muted'} flex items-center justify-center mx-auto mb-3`}>
                  <Icon className={`w-8 h-8 ${badge.earned ? 'text-white' : 'text-muted-foreground'}`} />
                </div>
                <div className="text-sm text-foreground mb-1">{badge.name}</div>
                <div className="text-xs text-muted-foreground">{badge.description}</div>
              </Card>
            );
          })}
        </div>
      </div>
    </div>
  );
}
