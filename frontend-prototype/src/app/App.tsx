import { useState } from 'react';
import { HomeScreen } from './components/HomeScreen';
import { TrailsScreen } from './components/TrailsScreen';
import { LeaderboardScreen } from './components/LeaderboardScreen';
import { ProfileScreen } from './components/ProfileScreen';
import { BottomNav } from './components/BottomNav';
import { GenerateTrailModal } from './components/GenerateTrailModal';

export default function App() {
  const [activeTab, setActiveTab] = useState('home');
  const [showGenerateModal, setShowGenerateModal] = useState(false);

  const renderScreen = () => {
    switch (activeTab) {
      case 'home':
        return <HomeScreen onGenerateTrail={() => setShowGenerateModal(true)} />;
      case 'trails':
        return <TrailsScreen />;
      case 'leaderboard':
        return <LeaderboardScreen />;
      case 'profile':
        return <ProfileScreen />;
      default:
        return <HomeScreen onGenerateTrail={() => setShowGenerateModal(true)} />;
    }
  };

  return (
    <div className="size-full bg-background overflow-auto">
      {renderScreen()}
      <BottomNav activeTab={activeTab} onTabChange={setActiveTab} />
      <GenerateTrailModal
        open={showGenerateModal}
        onClose={() => setShowGenerateModal(false)}
      />
    </div>
  );
}