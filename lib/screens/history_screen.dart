import 'package:flutter/material.dart';

import '../models/history.dart';
import '../models/workout.dart';
import '../services/workout_repository.dart';
import '../theme/app_colors.dart';
import '../utils/format.dart';
import '../widgets/page_header.dart';
import '../widgets/stat_card.dart';
import '../widgets/state_view.dart';

// Use case: Histori latihan
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _repo = WorkoutRepository.instance;
  late Future<_HistoryData> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_HistoryData> _load() async {
    final results = await Future.wait([
      _repo.getHistory(),
      _repo.getWorkouts(),
    ]);
    final workouts = results[1] as List<Workout>;
    return _HistoryData(
      history: results[0] as List<History>,
      workoutNames: {for (final l in workouts) l.workoutId: l.name},
    );
  }

  Future<void> _refresh() async {
    final future = _load();
    setState(() => _future = future);
    await future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: PageHeader(label: 'Riwayat', title: 'History Latihan'),
            ),
            Expanded(
              child: FutureBuilder<_HistoryData>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const LoadingView();
                  }
                  if (snapshot.hasError) {
                    return MessageView(
                      icon: Icons.error_outline_rounded,
                      title: 'Gagal memuat histori',
                      message: '${snapshot.error}',
                      actionLabel: 'Coba lagi',
                      onAction: _refresh,
                    );
                  }
                  final data = snapshot.data!;
                  if (data.history.isEmpty) {
                    return const MessageView(
                      icon: Icons.history_rounded,
                      title: 'Belum ada histori',
                      message: 'Selesaikan latihan pertamamu untuk melihatnya di sini.',
                    );
                  }

                  final totalSeconds = data.history.fold(
                    0,
                    (sum, h) => sum + h.durationSeconds,
                  );

                  return RefreshIndicator(
                    onRefresh: _refresh,
                    color: AppColors.onPrimary,
                    backgroundColor: AppColors.primary,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: StatCard(
                                icon: Icons.event_available_rounded,
                                iconColor: AppColors.primary,
                                iconBackground: AppColors.surfaceHigh,
                                label: 'Sesi',
                                value: '${data.history.length}',
                                unit: 'kali',
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: StatCard(
                                icon: Icons.timer_outlined,
                                iconColor: AppColors.primary,
                                iconBackground: AppColors.surfaceHigh,
                                label: 'Total',
                                value: '${totalSeconds ~/ 60}',
                                unit: 'menit',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 26),
                        const Text(
                          'SESI TERAKHIR',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 14),
                        for (final h in data.history) ...[
                          _HistoryTile(
                            history: h,
                            workoutName:
                                data.workoutNames[h.workoutId] ??
                                'Latihan dihapus',
                          ),
                          const SizedBox(height: 12),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryData {
  final List<History> history;
  final Map<int, String> workoutNames;

  const _HistoryData({required this.history, required this.workoutNames});
}

class _HistoryTile extends StatelessWidget {
  final History history;
  final String workoutName;

  const _HistoryTile({required this.history, required this.workoutName});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                const Spacer(),
                Text(
                  '${history.datetime.day}',
                  style: const TextStyle(
                    fontSize: 18,
                    height: 1,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  formatMonth(history.datetime).toUpperCase(),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const Spacer(),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  workoutName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${formatDate(history.datetime)} · ${formatTime(history.datetime)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.surfaceHigh,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              formatTimer(history.durationSeconds),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
