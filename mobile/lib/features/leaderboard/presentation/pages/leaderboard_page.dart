import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import '../../../../core/api/api_client.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../trails/presentation/stores/trails_store.dart';
import '../../data/leaderboard_repository.dart';
import '../../domain/entities/leaderboard_entry.dart';
import '../stores/leaderboard_store.dart';

class LeaderboardPage extends StatefulWidget {
  final TrailsStore trailsStore;
  final ApiClient apiClient;

  const LeaderboardPage({
    super.key,
    required this.trailsStore,
    required this.apiClient,
  });

  @override
  State<LeaderboardPage> createState() => _LeaderboardPageState();
}

class _LeaderboardPageState extends State<LeaderboardPage>
    with SingleTickerProviderStateMixin {
  TabController? _tabController;
  final List<LeaderboardStore> _stores = [];
  int _trailCount = 0;

  @override
  void initState() {
    super.initState();
    _initTabs();
  }

  void _initTabs() {
    final trails = widget.trailsStore.trails;
    if (trails.isEmpty) return;
    _trailCount = trails.length;
    _tabController = TabController(length: _trailCount, vsync: this);
    for (final trail in trails) {
      final store = LeaderboardStore(LeaderboardRepository(widget.apiClient));
      _stores.add(store);
      store.load(trail.id);
    }
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Observer(builder: (_) {
      final trails = widget.trailsStore.trails;

      if (trails.isEmpty) {
        return Scaffold(
          appBar: AppBar(title: const Text('Ranking')),
          body: const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Text(
                'Crie uma trilha para ver o ranking',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        );
      }

      if (trails.length != _trailCount) {
        _tabController?.dispose();
        _stores.clear();
        _trailCount = trails.length;
        _tabController = TabController(length: _trailCount, vsync: this);
        for (final trail in trails) {
          final store =
              LeaderboardStore(LeaderboardRepository(widget.apiClient));
          _stores.add(store);
          store.load(trail.id);
        }
      }

      return Scaffold(
        appBar: AppBar(
          title: const Text('Ranking'),
          bottom: TabBar(
            controller: _tabController,
            isScrollable: true,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.mutedForeground,
            indicatorColor: AppColors.primary,
            tabs: trails
                .map((t) => Tab(text: t.title))
                .toList(),
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: List.generate(
            trails.length,
            (i) => _LeaderboardTab(store: _stores[i]),
          ),
        ),
      );
    });
  }
}

class _LeaderboardTab extends StatelessWidget {
  final LeaderboardStore store;

  const _LeaderboardTab({required this.store});

  @override
  Widget build(BuildContext context) {
    return Observer(builder: (_) {
      if (store.loading) {
        return const Center(child: CircularProgressIndicator());
      }
      if (store.entries.isEmpty) {
        return const Center(child: Text('Nenhum participante ainda.'));
      }
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: store.entries.length,
        itemBuilder: (context, index) {
          return _LeaderboardTile(entry: store.entries[index]);
        },
      );
    });
  }
}

class _LeaderboardTile extends StatelessWidget {
  final LeaderboardEntry entry;

  const _LeaderboardTile({required this.entry});

  IconData get _medalIcon => Icons.emoji_events_rounded;

  Color get _medalColor {
    switch (entry.rank) {
      case 1:
        return const Color(0xFFFFD700);
      case 2:
        return const Color(0xFFC0C0C0);
      case 3:
        return const Color(0xFFCD7F32);
      default:
        return AppColors.mutedForeground;
    }
  }

  String get _avatarInitial {
    if (entry.displayName.isEmpty) return '?';
    return entry.displayName[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          if (entry.rank <= 3)
            Icon(_medalIcon, color: _medalColor, size: 24)
          else
            SizedBox(
              width: 24,
              child: Text(
                '${entry.rank}',
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
            ),
          const SizedBox(width: 12),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.primaryGradient,
            ),
            child: Center(
              child: Text(
                _avatarInitial,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.displayName,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                Text(
                  '${entry.currentDays} dias de sequência',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Text(
            '${entry.totalXp} XP',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: AppColors.xpGold,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
