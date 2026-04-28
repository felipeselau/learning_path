import { useState } from 'react';
import { Dialog, DialogContent, DialogHeader, DialogTitle } from './ui/dialog';
import { Button } from './ui/button';
import { Input } from './ui/input';
import { Label } from './ui/label';
import { Sparkles, BookOpen, Target } from 'lucide-react';

interface GenerateTrailModalProps {
  open: boolean;
  onClose: () => void;
}

export function GenerateTrailModal({ open, onClose }: GenerateTrailModalProps) {
  const [topic, setTopic] = useState('');
  const [difficulty, setDifficulty] = useState<'Básico' | 'Intermediário' | 'Avançado'>('Intermediário');
  const [isGenerating, setIsGenerating] = useState(false);

  const handleGenerate = async () => {
    if (!topic.trim()) return;

    setIsGenerating(true);
    setTimeout(() => {
      setIsGenerating(false);
      onClose();
      setTopic('');
    }, 2000);
  };

  return (
    <Dialog open={open} onOpenChange={onClose}>
      <DialogContent className="max-w-md">
        <DialogHeader>
          <DialogTitle className="flex items-center gap-2 text-foreground">
            <Sparkles className="w-5 h-5 text-primary" />
            Gerar Nova Trilha
          </DialogTitle>
        </DialogHeader>

        <div className="space-y-5 py-4">
          <div>
            <Label htmlFor="topic" className="text-foreground mb-2 block">
              O que você quer aprender?
            </Label>
            <Input
              id="topic"
              placeholder="Ex: React Hooks, Python para Data Science..."
              value={topic}
              onChange={(e) => setTopic(e.target.value)}
              className="w-full"
            />
          </div>

          <div>
            <Label className="text-foreground mb-3 block">Nível de Dificuldade</Label>
            <div className="grid grid-cols-3 gap-2">
              {(['Básico', 'Intermediário', 'Avançado'] as const).map((level) => (
                <button
                  key={level}
                  onClick={() => setDifficulty(level)}
                  className={`px-4 py-3 rounded-lg border-2 transition-all ${
                    difficulty === level
                      ? 'border-primary bg-primary/10 text-primary'
                      : 'border-border bg-card text-muted-foreground hover:border-primary/50'
                  }`}
                >
                  {level}
                </button>
              ))}
            </div>
          </div>

          <div className="bg-muted/50 rounded-lg p-4 space-y-2">
            <div className="flex items-start gap-3">
              <BookOpen className="w-5 h-5 text-primary flex-shrink-0 mt-0.5" />
              <div>
                <div className="text-sm text-foreground">Conteúdo Personalizado</div>
                <div className="text-xs text-muted-foreground">
                  Nossa IA criará módulos e lições adaptados ao seu nível
                </div>
              </div>
            </div>
            <div className="flex items-start gap-3">
              <Target className="w-5 h-5 text-primary flex-shrink-0 mt-0.5" />
              <div>
                <div className="text-sm text-foreground">Progresso Guiado</div>
                <div className="text-xs text-muted-foreground">
                  Aprenda no seu ritmo com quizzes e exercícios práticos
                </div>
              </div>
            </div>
          </div>
        </div>

        <div className="flex gap-3">
          <Button
            variant="outline"
            onClick={onClose}
            className="flex-1"
            disabled={isGenerating}
          >
            Cancelar
          </Button>
          <Button
            onClick={handleGenerate}
            className="flex-1 bg-primary hover:bg-primary/90 text-white"
            disabled={!topic.trim() || isGenerating}
          >
            {isGenerating ? (
              <>
                <Sparkles className="w-4 h-4 mr-2 animate-pulse" />
                Gerando...
              </>
            ) : (
              <>
                <Sparkles className="w-4 h-4 mr-2" />
                Gerar Trilha
              </>
            )}
          </Button>
        </div>
      </DialogContent>
    </Dialog>
  );
}
