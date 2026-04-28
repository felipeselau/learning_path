import { Card } from './ui/card';
import { Trophy, Medal, Award, TrendingUp } from 'lucide-react';
import { Tabs, TabsContent, TabsList, TabsTrigger } from './ui/tabs';
import { useState } from 'react';

interface LeaderboardEntry {
  rank: number;
  name: string;
  xp: number;
  avatar: string;
  isCurrentUser?: boolean;
}

const mockGlobalLeaderboard: LeaderboardEntry[] = [
  { rank: 1, name: 'Ana Silva', xp: 2450, avatar: 'AS' },
  { rank: 2, name: 'Carlos Mendes', xp: 2120, avatar: 'CM' },
  { rank: 3, name: 'Beatriz Costa', xp: 1980, avatar: 'BC' },
  { rank: 4, name: 'Diego Santos', xp: 1750, avatar: 'DS' },
  { rank: 5, name: 'João Developer', xp: 475, avatar: 'JD', isCurrentUser: true },
  { rank: 6, name: 'Elena Rodrigues', xp: 1420, avatar: 'ER' },
  { rank: 7, name: 'Felipe Lima', xp: 1280, avatar: 'FL' },
];

const mockTrailLeaderboard: LeaderboardEntry[] = [
  { rank: 1, name: 'Ana Silva', xp: 850, avatar: 'AS' },
  { rank: 2, name: 'João Developer', xp: 475, avatar: 'JD', isCurrentUser: true },
  { rank: 3, name: 'Carlos Mendes', xp: 420, avatar: 'CM' },
  { rank: 4, name: 'Beatriz Costa', xp: 380, avatar: 'BC' },
];

function LeaderboardCard({ entry }: { entry: LeaderboardEntry }) {
  const getRankIcon = (rank: number) => {
    switch (rank) {
      case 1:
        return <Trophy className="w-6 h-6 text-xp-gold fill-current" />;
      case 2:
        return <Medal className="w-6 h-6 text-muted-foreground fill-current" />;
      case 3:
        return <Award className="w-6 h-6 text-streak-flame fill-current" />;
      default:
        return <div className="w-6 h-6 flex items-center justify-center text-muted-foreground">{rank}</div>;
    }
  };

  const getRankBg = (rank: number) => {
    switch (rank) {
      case 1:
        return 'bg-xp-gold/10 border-xp-gold/20';
      case 2:
        return 'bg-muted/50 border-muted';
      case 3:
        return 'bg-streak-flame/10 border-streak-flame/20';
      default:
        return 'bg-card border-border';
    }
  };

  return (
    <Card
      className={`p-4 flex items-center gap-4 ${getRankBg(entry.rank)} ${
        entry.isCurrentUser ? 'ring-2 ring-primary' : ''
      }`}
    >
      <div className="flex items-center justify-center w-8">
        {getRankIcon(entry.rank)}
      </div>

      <div className="w-12 h-12 rounded-full bg-gradient-to-br from-purple-gradient-start to-purple-gradient-end flex items-center justify-center text-white flex-shrink-0">
        {entry.avatar}
      </div>

      <div className="flex-1 min-w-0">
        <div className="flex items-center gap-2">
          <h4 className="text-foreground truncate">{entry.name}</h4>
          {entry.isCurrentUser && (
            <span className="text-xs px-2 py-0.5 rounded-full bg-primary/10 text-primary flex-shrink-0">
              Você
            </span>
          )}
        </div>
        <p className="text-sm text-muted-foreground">{entry.xp} XP</p>
      </div>

      {entry.rank <= 3 && (
        <div className="text-right">
          <TrendingUp className="w-5 h-5 text-success ml-auto" />
        </div>
      )}
    </Card>
  );
}

export function LeaderboardScreen() {
  const [activeTab, setActiveTab] = useState('global');

  return (
    <div className="flex flex-col pb-24 px-4 pt-6 max-w-2xl mx-auto">
      <div className="mb-6">
        <h1 className="text-foreground mb-2">Ranking</h1>
        <p className="text-muted-foreground">Veja como você está em relação aos outros</p>
      </div>

      <Tabs value={activeTab} onValueChange={setActiveTab} className="w-full">
        <TabsList className="w-full grid grid-cols-2 mb-6">
          <TabsTrigger value="global">Global</TabsTrigger>
          <TabsTrigger value="trail">Por Trilha</TabsTrigger>
        </TabsList>

        <TabsContent value="global" className="space-y-3 mt-0">
          {mockGlobalLeaderboard.map((entry) => (
            <LeaderboardCard key={entry.rank} entry={entry} />
          ))}
        </TabsContent>

        <TabsContent value="trail" className="space-y-3 mt-0">
          <div className="mb-4">
            <select className="w-full px-4 py-3 rounded-lg bg-card border border-border text-foreground">
              <option>React Hooks Avançados</option>
              <option>TypeScript para Iniciantes</option>
              <option>Design Patterns em JavaScript</option>
            </select>
          </div>
          {mockTrailLeaderboard.map((entry) => (
            <LeaderboardCard key={entry.rank} entry={entry} />
          ))}
        </TabsContent>
      </Tabs>
    </div>
  );
}
