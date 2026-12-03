import 'package:flutter/material.dart';

import '../models/exercise.dart';
import '../models/workout.dart';
import '../services/workout_repository.dart';
import '../theme/app_colors.dart';
import '../utils/format.dart';
import '../widgets/exercise_image.dart';
import '../widgets/page_header.dart';
import '../widgets/state_view.dart';
import 'workout_detail_screen.dart';

// Use case: Choose a workout type
// The "Rekomendasi" tab lists built-in categories, the "Latihanmu" tab lists
// custom workouts created by the user and stored on the device.
class WorkoutListScreen extends StatefulWidget {
  final int initialTab;
  final VoidCallback? onCreateWorkout;

  const WorkoutListScreen({
    super.key,
    this.initialTab = 0,
    this.onCreateWorkout,
  });

  @override
  State<WorkoutListScreen> createState() => _WorkoutListScreenState();
}

class _WorkoutListScreenState extends State<WorkoutListScreen> {
  final _repo = WorkoutRepository.instance;
  late Future<_WorkoutData> _future;
  late int _tab = widget.initialTab;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_WorkoutData> _load() async {
    final results = await Future.wait([
      _repo.getWorkouts(),
      _repo.getAllExercises(),
    ]);
    return _WorkoutData(
      workouts: results[0] as List<Workout>,
      exercises: results[1] as List<Exercise>,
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
              child: PageHeader(label: 'Pilih latihan', title: 'Jenis Latihan'),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: _TabSwitch(
                labels: const ['Rekomendasi', 'Latihanmu'],
                current: _tab,
                onChanged: (i) => setState(() => _tab = i),
              ),
            ),
            Expanded(
              child: FutureBuilder<_WorkoutData>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const LoadingView();
                  }
                  if (snapshot.hasError) {
                    return MessageView(
                      icon: Icons.error_outline_rounded,
                      title: 'Gagal memuat latihan',
                      message: '${snapshot.error}',
                      actionLabel: 'Coba lagi',
                      onAction: _refresh,
                    );
                  }
                  final data = snapshot.data!;
                  final workouts = data.workouts
                      .where(
                        (l) =>
                            _repo.isCustomWorkout(l.workoutId) == (_tab == 1),
                      )
                      .toList();
                  if (workouts.isEmpty) {
                    return _tab == 1
                        ? MessageView(
                            icon: Icons.playlist_add_rounded,
                            title: 'Belum ada latihanmu',
                            message:
                                'Susun latihan sendiri dari gerakan yang '
                                'tersedia. Latihan hanya tersimpan di HP ini.',
                            actionLabel: 'Buat latihan',
                            onAction: widget.onCreateWorkout,
                          )
                        : const MessageView(
                            icon: Icons.fitness_center_rounded,
                            title: 'Belum ada latihan',
                            message: 'Data latihan bawaan tidak ditemukan.',
                          );
                  }
                  return RefreshIndicator(
                    onRefresh: _refresh,
                    color: AppColors.onPrimary,
                    backgroundColor: AppColors.primary,
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                      itemCount: workouts.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, i) {
                        final item = workouts[i];
                        final exercises = data.exercisesOf(item.workoutId);
                        return _WorkoutCard(
                          workout: item,
                          exerciseCount: exercises.length,
                          estimatedSeconds: exercises.fold(
                            0,
                            (sum, g) => sum + g.estimatedSeconds,
                          ),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  WorkoutDetailScreen(workout: item),
                            ),
                          ),
                        );
                      },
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

// Pill-shaped tab switcher, the active tab is highlighted
class _TabSwitch extends StatelessWidget {
  final List<String> labels;
  final int current;
  final ValueChanged<int> onChanged;

  const _TabSwitch({
    required this.labels,
    required this.current,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 40,
                  decoration: BoxDecoration(
                    color: i == current
                        ? AppColors.primary
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  // Text is centered using Spacer
                  child: Row(
                    children: [
                      const Spacer(),
                      Text(
                        labels[i],
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: i == current
                              ? AppColors.onPrimary
                              : AppColors.textSecondary,
                        ),
                      ),
                      const Spacer(),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _WorkoutData {
  final List<Workout> workouts;
  final List<Exercise> exercises;

  const _WorkoutData({required this.workouts, required this.exercises});

  List<Exercise> exercisesOf(int workoutId) =>
      exercises.where((g) => g.workoutId == workoutId).toList();
}

class _WorkoutCard extends StatelessWidget {
  final Workout workout;
  final int exerciseCount;
  final int estimatedSeconds;
  final VoidCallback onTap;

  const _WorkoutCard({
    required this.workout,
    required this.exerciseCount,
    required this.estimatedSeconds,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (workout.image != null) ...[
                ExerciseImage(
                  path: workout.image!,
                  aspectRatio: 16 / 9,
                  radius: 16,
                ),
                const SizedBox(height: 16),
              ],
              _buildInfo(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfo() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                workout.name,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                workout.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.4,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              // Wrap so chips move to a new line on narrow screens
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _MetaChip(
                    icon: Icons.format_list_numbered_rounded,
                    text: '$exerciseCount gerakan',
                  ),
                  _MetaChip(
                    icon: Icons.access_time_rounded,
                    text: '±${formatDuration(estimatedSeconds)}',
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
      ],
    );
  }
}

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String text;

  const _MetaChip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.textPrimary),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
