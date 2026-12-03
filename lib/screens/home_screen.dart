import 'package:flutter/material.dart';

import '../models/exercise.dart';
import '../models/history.dart';
import '../models/workout.dart';
import '../models/profile.dart';
import '../services/profile_repository.dart';
import '../services/workout_repository.dart';
import '../theme/app_colors.dart';
import '../utils/format.dart';
import '../utils/statistics.dart';
import '../widgets/custom_appbar.dart';
import '../widgets/plan_step_tile.dart';
import '../widgets/stat_card.dart';
import '../widgets/workout_hero_card.dart';
import 'workout_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _cardioId = 4;

  final _repo = WorkoutRepository.instance;
  // Home is only shown after onboarding, so the profile always exists
  final Profile _profile = ProfileRepository.instance.profile!;
  late Future<_PlanData> _plan;

  @override
  void initState() {
    super.initState();
    _plan = _loadPlan();
  }

  Future<_PlanData> _loadPlan() async {
    final results = await Future.wait([
      _repo.getWorkouts(),
      _repo.getAllExercises(),
      _repo.getHistory(),
    ]);
    return _PlanData(
      workouts: results[0] as List<Workout>,
      exercises: results[1] as List<Exercise>,
      history: results[2] as List<History>,
    );
  }

  Future<void> _openWorkout(int workoutId) async {
    final workout = await _repo.getWorkoutById(workoutId);
    if (workout == null || !mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => WorkoutDetailScreen(workout: workout)),
    );
    // Reload so a just-completed step is checked right away
    if (mounted) setState(() => _plan = _loadPlan());
  }

  // Today's main workout, rotating according to the user's goal pattern
  int get _mainWorkoutId => _profile.goal.workoutForDay(DateTime.now());

  // The main workout is always included; other categories are added as long as
  // the total estimate still fits within the user's workout time
  List<_PlanStep> _composePlan(_PlanData data) {
    final mainId = _mainWorkoutId;
    final limitSeconds = _profile.dailyMinutes * 60;
    var total = data.estimate(mainId);

    // Cardio comes first as a warm-up, then categories following the goal rotation
    final candidates = {_cardioId, ..._profile.goal.rotation, 3, 2, 1};
    final extras = <int>[];
    for (final id in candidates) {
      if (id == mainId) continue;
      final estimate = data.estimate(id);
      if (total + estimate > limitSeconds) continue;
      extras.add(id);
      total += estimate;
    }

    String name(int id) => categoryShortNames[id]!.replaceAll('\n', ' ');

    return [
      // Cardio first as a warm-up if it fits
      if (extras.remove(_cardioId))
        (workoutId: _cardioId, title: 'Pemanasan: ${name(_cardioId)}'),
      (workoutId: mainId, title: 'Latihan utama: ${name(mainId)}'),
      for (final id in extras) (workoutId: id, title: 'Tambahan: ${name(id)}'),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final mainId = _mainWorkoutId;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: FutureBuilder<_PlanData>(
          future: _plan,
          builder: (context, snapshot) {
            final data = snapshot.data;
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              children: [
                CustomAppBar(greeting: _greeting(), name: _profile.name),
                const SizedBox(height: 24),
                WorkoutHeroCard(
                  title: categoryShortNames[mainId]!,
                  duration: data == null
                      ? '…'
                      : '${(data.estimate(mainId) / 60).ceil()} menit',
                  level: 'Mudah',
                  imagePath: data?.image(mainId),
                  onStart: () => _openWorkout(mainId),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        icon: Icons.local_fire_department_outlined,
                        iconColor: AppColors.primary,
                        iconBackground: AppColors.surfaceHigh,
                        label: 'Kalori hari ini',
                        value: data == null
                            ? '–'
                            : '${caloriesToday(data.history, DateTime.now())}',
                        unit: 'kkal',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        icon: Icons.monitor_heart_outlined,
                        iconColor: AppColors.primary,
                        iconBackground: AppColors.surfaceHigh,
                        label: 'Runtunan',
                        value: data == null
                            ? '–'
                            : '${streakDays(data.history, DateTime.now())}',
                        unit: 'hari',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                _buildPlan(data),
              ],
            );
          },
        ),
      ),
    );
  }

  // data is null while loading
  Widget _buildPlan(_PlanData? data) {
    final steps = data == null ? const <_PlanStep>[] : _composePlan(data);
    final doneCount = data == null
        ? 0
        : steps.where((s) => data.doneToday(s.workoutId)).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'RENCANA HARIAN',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.5,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Text(
                data == null
                    ? 'Menyusun rencana…'
                    : '${steps.length} langkah hari ini',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.6,
                ),
              ),
            ),
            if (data != null)
              Text(
                '$doneCount/${steps.length}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Disusun untuk waktu latihanmu ±${_profile.dailyMinutes} menit',
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < steps.length; i++) ...[
          PlanStepTile(
            number: i + 1,
            title: steps[i].title,
            subtitle: data!.summary(steps[i].workoutId),
            done: data.doneToday(steps[i].workoutId),
            onTap: () => _openWorkout(steps[i].workoutId),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  static String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'Selamat pagi';
    if (hour < 15) return 'Selamat siang';
    if (hour < 18) return 'Selamat sore';
    return 'Selamat malam';
  }
}

typedef _PlanStep = ({int workoutId, String title});

class _PlanData {
  final List<Workout> workouts;
  final List<Exercise> exercises;
  final List<History> history;

  const _PlanData({
    required this.workouts,
    required this.exercises,
    required this.history,
  });

  String? image(int workoutId) {
    for (final l in workouts) {
      if (l.workoutId == workoutId) return l.image;
    }
    return null;
  }

  List<Exercise> _exercisesOf(int workoutId) =>
      exercises.where((g) => g.workoutId == workoutId).toList();

  // Total estimated duration of one category, in seconds
  int estimate(int workoutId) =>
      _exercisesOf(workoutId).fold(0, (sum, g) => sum + g.estimatedSeconds);

  // "Burpee · ±3 mnt" for a single exercise, "5 gerakan · ±16 mnt 28 dtk" for more
  String summary(int workoutId) {
    final list = _exercisesOf(workoutId);
    if (list.isEmpty) return 'Belum ada gerakan';
    final content = list.length == 1
        ? list.first.name
        : '${list.length} gerakan';
    return '$content · ±${formatDuration(estimate(workoutId))}';
  }

  // Done if this workout was fully completed today;
  // workouts ended early are not counted
  bool doneToday(int workoutId) {
    final now = DateTime.now();
    return history.any(
      (h) =>
          h.completed &&
          h.workoutId == workoutId &&
          h.datetime.year == now.year &&
          h.datetime.month == now.month &&
          h.datetime.day == now.day,
    );
  }
}
