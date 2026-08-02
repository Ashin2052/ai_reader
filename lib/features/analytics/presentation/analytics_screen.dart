import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../providers/reading_statistic_provider.dart';
import '../../../../models/reading_statistic.dart';

/// A screen that displays reading analytics and statistics.
///
/// Shows reading time, streaks, books finished, and reading goals
/// to help users track their reading habits.
class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(allReadingStatisticsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Analytics')),
      body: statsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (stats) {
          final totalSeconds = stats.fold<int>(
            0,
            (prev, stat) => prev + stat.readingTimeSeconds,
          );
          final totalPages = stats.fold<int>(
            0,
            (prev, stat) => prev + stat.pagesRead,
          );
          final currentStreak = _calculateStreak(stats);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Reading Overview',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 1.5,
                children: [
                  _StatCard(
                    title: 'Reading Time',
                    value: _formatDuration(totalSeconds),
                    icon: Icons.timer,
                  ),
                  _StatCard(
                    title: 'Pages Read',
                    value: totalPages.toString(),
                    icon: Icons.menu_book,
                  ),
                  _StatCard(
                    title: 'Current Streak',
                    value: '$currentStreak days',
                    icon: Icons.local_fire_department,
                  ),
                  _StatCard(
                    title: 'Daily Goal',
                    value: '30 min',
                    icon: Icons.flag,
                  ),
                ],
              ),
              const SizedBox(height: 32),
              Text('Recent Activity', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              if (stats.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(32.0),
                  child: Center(child: Text('No reading activity yet.')),
                )
              else
                ...stats.take(7).map(
                  (stat) => ListTile(
                    leading: const Icon(Icons.calendar_today),
                    title: Text(
                      '${stat.date.year}-${stat.date.month.toString().padLeft(2, '0')}-${stat.date.day.toString().padLeft(2, '0')}',
                    ),
                    trailing: Text(_formatDuration(stat.readingTimeSeconds)),
                    subtitle: Text('${stat.pagesRead} pages read'),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  int _calculateStreak(List<ReadingStatistic> stats) {
    if (stats.isEmpty) return 0;
    
    // stats are sorted by date desc
    var streak = 0;
    var currentDate = DateTime.now();
    currentDate = DateTime(currentDate.year, currentDate.month, currentDate.day);

    for (var i = 0; i < stats.length; i++) {
      final statDate = DateTime(
        stats[i].date.year,
        stats[i].date.month,
        stats[i].date.day,
      );

      final diff = currentDate.difference(statDate).inDays;
      if (diff == 0) {
        // Read today
        if (i == 0) streak++;
        currentDate = currentDate.subtract(const Duration(days: 1));
      } else if (diff == 1) {
        // Read yesterday
        streak++;
        currentDate = currentDate.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    return streak;
  }

  String _formatDuration(int seconds) {
    if (seconds < 60) return '${seconds}s';
    final minutes = seconds ~/ 60;
    if (minutes < 60) return '${minutes}m';
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;
    return '${hours}h ${remainingMinutes}m';
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
