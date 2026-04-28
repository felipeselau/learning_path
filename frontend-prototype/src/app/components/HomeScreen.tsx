import { Flame, Plus, ArrowRight, Star, Zap, Sparkles } from 'lucide-react';
import { Button } from './ui/button';
import { Card } from './ui/card';
import { Progress } from './ui/progress';

export function HomeScreen({ onGenerateTrail }: { onGenerateTrail: () => void }) {
  const userLevel = 5;
  const currentXP = 75;
  const xpForNextLevel = 100;
  const totalXP = 475;
  const streakDays = 7;
  const progressPercent = (currentXP / xpForNextLevel) * 100;

  return (
    <div className="relative flex flex-col gap-6 pb-24 px-4 pt-6 max-w-2xl mx-auto">
      <div className="flex items-start justify-between">
        <div className="flex items-center gap-4">
          <div className="w-16 h-16 rounded-full bg-gradient-to-br from-purple-gradient-start to-purple-gradient-end flex items-center justify-center text-white text-xl">
            JD
          </div>
          <div>
            <h2 className="text-foreground">João Developer</h2>
            <div className="flex items-center gap-2 mt-1">
              <div className="px-3 py-1 rounded-full bg-primary/10 text-primary text-sm flex items-center gap-1">
                <Star className="w-4 h-4 fill-current" />
                Level {userLevel}
              </div>
            </div>
          </div>
        </div>
      </div>

      <Card className="p-5 bg-gradient-to-br from-purple-gradient-start to-purple-gradient-end text-white border-0 shadow-lg">
        <div className="flex items-center justify-between mb-3">
          <div>
            <div className="text-sm opacity-90">Seu Progresso</div>
            <div className="text-2xl mt-1">
              Level {userLevel}
            </div>
          </div>
          <div className="text-right">
            <div className="text-3xl">{currentXP}/{xpForNextLevel}</div>
            <div className="text-sm opacity-90">XP</div>
          </div>
        </div>
        <Progress value={progressPercent} className="h-3 bg-white/20" />
      </Card>

      <div className="grid grid-cols-2 gap-4">
        <Card className="p-4 flex items-center gap-3">
          <div className="w-12 h-12 rounded-full bg-xp-gold/10 flex items-center justify-center">
            <Zap className="w-6 h-6 text-xp-gold fill-current" />
          </div>
          <div>
            <div className="text-2xl text-foreground">{totalXP}</div>
            <div className="text-sm text-muted-foreground">Total XP</div>
          </div>
        </Card>

        <Card className="p-4 flex items-center gap-3">
          <div className="w-12 h-12 rounded-full bg-streak-flame/10 flex items-center justify-center">
            <Flame className="w-6 h-6 text-streak-flame fill-current" />
          </div>
          <div>
            <div className="text-2xl text-foreground">{streakDays} dias</div>
            <div className="text-sm text-muted-foreground">Sequência</div>
          </div>
        </Card>
      </div>

      <div>
        <h3 className="mb-4 text-foreground">Continue Aprendendo</h3>
        <Card className="p-5 hover:shadow-md transition-shadow cursor-pointer">
          <div className="flex items-start justify-between mb-3">
            <div>
              <div className="inline-block px-2 py-1 rounded-md bg-primary/10 text-primary text-xs mb-2">
                Intermediário
              </div>
              <h4 className="text-foreground">React Hooks Avançados</h4>
              <p className="text-sm text-muted-foreground mt-1">
                Próximo: useCallback e useMemo
              </p>
            </div>
            <ArrowRight className="w-5 h-5 text-muted-foreground flex-shrink-0" />
          </div>
          <div className="space-y-2">
            <div className="flex items-center justify-between text-sm">
              <span className="text-muted-foreground">Progresso</span>
              <span className="text-foreground">6/12 módulos</span>
            </div>
            <Progress value={50} className="h-2" />
          </div>
        </Card>
      </div>

      <div>
        <div className="flex items-center justify-between mb-4">
          <h3 className="text-foreground">Ações Rápidas</h3>
        </div>
        <div className="grid gap-3">
          <Button
            onClick={onGenerateTrail}
            className="w-full h-auto py-4 bg-primary hover:bg-primary/90 text-white rounded-xl flex items-center justify-between"
          >
            <div className="flex items-center gap-3">
              <div className="w-10 h-10 rounded-full bg-white/20 flex items-center justify-center">
                <Plus className="w-5 h-5" />
              </div>
              <div className="text-left">
                <div>Gerar Nova Trilha</div>
                <div className="text-sm opacity-90">Crie um caminho de aprendizado</div>
              </div>
            </div>
            <ArrowRight className="w-5 h-5" />
          </Button>
        </div>
      </div>

      <button
        onClick={onGenerateTrail}
        className="fixed bottom-24 right-4 md:right-8 w-14 h-14 rounded-full bg-gradient-to-br from-purple-gradient-start to-purple-gradient-end text-white shadow-lg hover:shadow-xl transition-all hover:scale-110 flex items-center justify-center z-10"
        aria-label="Gerar nova trilha"
      >
        <Sparkles className="w-6 h-6" />
      </button>
    </div>
  );
}
