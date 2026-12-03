import 'package:flutter/material.dart';

import '../models/history.dart';
import '../models/workout.dart';
import '../theme/app_colors.dart';
import '../utils/format.dart';
import '../widgets/page_header.dart';
import '../widgets/responsive.dart';
import '../widgets/stat_card.dart';

class WorkoutSummaryScreen extends StatelessWidget {
  final Workout workout;
  final History history;
  final bool completed;
  final int completedSets;
  final int totalSets;

  const WorkoutSummaryScreen({
    super.key,
    required this.workout,
    required this.history,
    required this.completed,
    required this.completedSets,
    required this.totalSets,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ScrollableFillColumn(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          children: [
            const Spacer(),
            Row(
              children: [
                const Spacer(),
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    color: completed ? AppColors.primary : AppColors.surface,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Icon(
                    completed ? Icons.check_rounded : Icons.flag_outlined,
                    size: 40,
                    color: completed
                        ? AppColors.onPrimary
                        : AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              completed ? 'Latihan selesai!' : 'Latihan diakhiri',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                letterSpacing: -1,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${workout.name} · ${formatDate(history.datetime)}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    icon: Icons.timer_outlined,
                    iconColor: AppColors.primary,
                    iconBackground: AppColors.surfaceHigh,
                    label: 'Durasi',
                    value: formatTimer(history.durationSeconds),
                    unit: 'mnt',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatCard(
                    icon: Icons.repeat_rounded,
                    iconColor: AppColors.primary,
                    iconBackground: AppColors.surfaceHigh,
                    label: 'Set',
                    value: '$completedSets',
                    unit: '/ $totalSets',
                  ),
                ),
              ],
            ),
            const Spacer(),
            const Text(
              'Tersimpan di histori latihan',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            PrimaryButton(
              label: 'Kembali',
              onTap: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
