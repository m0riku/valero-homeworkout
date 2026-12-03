import 'package:flutter/material.dart';

import '../models/exercise.dart';
import '../models/workout.dart';
import '../services/workout_repository.dart';
import '../theme/app_colors.dart';
import '../utils/format.dart';
import '../widgets/exercise_image.dart';
import '../widgets/exercise_tile.dart';
import '../widgets/page_header.dart';
import '../widgets/state_view.dart';
import '../widgets/stat_card.dart';
import 'workout_session_screen.dart';

// Use case: View instructions for each exercise before starting a workout
class WorkoutDetailScreen extends StatefulWidget {
  final Workout workout;

  const WorkoutDetailScreen({super.key, required this.workout});

  @override
  State<WorkoutDetailScreen> createState() => _WorkoutDetailScreenState();
}

class _WorkoutDetailScreenState extends State<WorkoutDetailScreen> {
  late Future<List<Exercise>> _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _future = WorkoutRepository.instance.getExercisesByWorkout(
      widget.workout.workoutId,
    );
  }

  void _start(List<Exercise> exercises) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            WorkoutSessionScreen(workout: widget.workout, exercises: exercises),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: FutureBuilder<List<Exercise>>(
          future: _future,
          builder: (context, snapshot) {
            final exercises = snapshot.data ?? const <Exercise>[];
            final loaded = snapshot.connectionState == ConnectionState.done;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  child: PageHeader(
                    label: 'Detail latihan',
                    title: widget.workout.name,
                    showBack: true,
                  ),
                ),
                Expanded(child: _buildBody(snapshot, exercises)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: PrimaryButton(
                    label: 'Mulai latihan',
                    icon: Icons.play_arrow_rounded,
                    onTap: loaded && exercises.isNotEmpty
                        ? () => _start(exercises)
                        : null,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBody(
    AsyncSnapshot<List<Exercise>> snapshot,
    List<Exercise> exercises,
  ) {
    if (snapshot.connectionState != ConnectionState.done) {
      return const LoadingView();
    }
    if (snapshot.hasError) {
      return MessageView(
        icon: Icons.error_outline_rounded,
        title: 'Gagal memuat gerakan',
        message: '${snapshot.error}',
        actionLabel: 'Coba lagi',
        onAction: () => setState(_load),
      );
    }
    if (exercises.isEmpty) {
      return const MessageView(
        icon: Icons.format_list_bulleted_rounded,
        title: 'Belum ada gerakan',
        message: 'Latihan ini belum memiliki gerakan.',
      );
    }

    final totalSets = exercises.fold(0, (sum, g) => sum + g.set);
    final estimate = exercises.fold(0, (sum, g) => sum + g.estimatedSeconds);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      children: [
        if (widget.workout.image != null) ...[
          ExerciseImage(
            path: widget.workout.image!,
            aspectRatio: 4 / 3,
            radius: 24,
          ),
          const SizedBox(height: 18),
        ],
        Text(
          widget.workout.description,
          style: const TextStyle(
            fontSize: 14,
            height: 1.5,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: StatCard(
                icon: Icons.repeat_rounded,
                iconColor: AppColors.primary,
                iconBackground: AppColors.surfaceHigh,
                label: 'Total set',
                value: '$totalSets',
                unit: 'set',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatCard(
                icon: Icons.access_time_rounded,
                iconColor: AppColors.primary,
                iconBackground: AppColors.surfaceHigh,
                label: 'Estimasi',
                value: '${(estimate / 60).ceil()}',
                unit: 'menit',
              ),
            ),
          ],
        ),
        const SizedBox(height: 26),
        Row(
          children: [
            const Text(
              'INSTRUKSI GERAKAN',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.5,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '${exercises.length} gerakan · ±${formatDuration(estimate)}',
                textAlign: TextAlign.end,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        for (var i = 0; i < exercises.length; i++) ...[
          ExerciseTile(
            exercise: exercises[i],
            number: i + 1,
            showInstructions: true,
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
