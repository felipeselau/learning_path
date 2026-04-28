import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/domain/entities/user.dart';
import '../../../auth/presentation/stores/auth_store.dart';
import '../../../progress/presentation/stores/progress_store.dart';

class ProfilePage extends StatelessWidget {
  final User user;
  final AuthStore authStore;
  final ProgressStore progressStore;

  const ProfilePage({
    super.key,
    required this.user,
    required this.authStore,
    required this.progressStore,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Perfil'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Sair',
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Sair da conta'),
                  content: const Text('Deseja mesmo sair?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Cancelar'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text(
                        'Sair',
                        style: TextStyle(color: AppColors.destructive),
                      ),
                    ),
                  ],
                ),
              );
              if (confirm == true) {
                await authStore.logout();
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _ProfileHeader(user: user),
            const SizedBox(height: 24),
            Observer(builder: (_) => _StatsGrid(
              user: user,
              progressStore: progressStore,
            )),
            const SizedBox(height: 24),
            _buildAchievements(context),
          ],
        ),
      ),
    );
  }

  Widget _buildAchievements(BuildContext context) {
    final achievements = [
      _Achievement(
        icon: Icons.school_rounded,
        title: 'Primeiro Passo',
        isUnlocked: user.totalXp > 0,
      ),
      _Achievement(
        icon: Icons.local_fire_department_rounded,
        title: '7 Dias Seguidos',
        isUnlocked: false,
      ),
      _Achievement(
        icon: Icons.star_rounded,
        title: '100 XP',
        isUnlocked: user.totalXp >= 100,
      ),
      _Achievement(
        icon: Icons.emoji_events_rounded,
        title: '10 Trilhas',
        isUnlocked: false,
      ),
      _Achievement(
        icon: Icons.workspace_premium_rounded,
        title: 'Mestre',
        isUnlocked: false,
      ),
      _Achievement(icon: Icons.bolt_rounded, title: 'Veloz', isUnlocked: false),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Conquistas', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1,
          ),
          itemCount: achievements.length,
          itemBuilder: (context, index) {
            final achievement = achievements[index];
            return _AchievementCard(
              icon: achievement.icon,
              title: achievement.title,
              isUnlocked: achievement.isUnlocked,
            );
          },
        ),
      ],
    );
  }
}

class _Achievement {
  final IconData icon;
  final String title;
  final bool isUnlocked;

  _Achievement({
    required this.icon,
    required this.title,
    required this.isUnlocked,
  });
}

class _ProfileHeader extends StatelessWidget {
  final User user;

  const _ProfileHeader({required this.user});

  @override
  Widget build(BuildContext context) {
    final initial =
        user.name.isNotEmpty ? user.name[0].toUpperCase() : '?';
    return Column(
      children: [
        Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppColors.primaryGradient,
          ),
          child: Center(
            child: Text(
              initial,
              style: const TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(user.name, style: Theme.of(context).textTheme.headlineMedium),
        Text(
          user.email,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.mutedForeground,
          ),
        ),
      ],
    );
  }
}

class _StatsGrid extends StatelessWidget {
  final User user;
  final ProgressStore progressStore;

  const _StatsGrid({required this.user, required this.progressStore});

  @override
  Widget build(BuildContext context) {
    final summary = progressStore.summary;
    final totalXp = summary?.totalXp ?? user.totalXp;
    final level = summary?.level ?? user.level;
    final maxStreak = summary?.streaks.isNotEmpty == true
        ? summary!.streaks
            .map((s) => s.currentDays)
            .reduce((a, b) => a > b ? a : b)
        : 0;

    return Row(
      children: [
        Expanded(
          child: _StatItem(
            icon: Icons.star_rounded,
            label: 'Total XP',
            value: '$totalXp',
            color: AppColors.xpGold,
          ),
        ),
        Expanded(
          child: _StatItem(
            icon: Icons.local_fire_department_rounded,
            label: 'Sequência',
            value: '$maxStreak',
            color: AppColors.streakFlame,
          ),
        ),
        Expanded(
          child: _StatItem(
            icon: Icons.military_tech_rounded,
            label: 'Nível',
            value: '$level',
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(value, style: Theme.of(context).textTheme.titleLarge),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _AchievementCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool isUnlocked;

  const _AchievementCard({
    required this.icon,
    required this.title,
    required this.isUnlocked,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isUnlocked
            ? AppColors.xpGold.withValues(alpha: 0.15)
            : AppColors.muted.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isUnlocked ? AppColors.xpGold : AppColors.muted,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: isUnlocked ? AppColors.xpGold : AppColors.mutedForeground,
            size: 28,
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: isUnlocked ? AppColors.xpGold : AppColors.mutedForeground,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
          ),
        ],
      ),
    );
  }
}
