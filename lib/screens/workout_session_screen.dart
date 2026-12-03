import 'dart:async';

import 'package:flutter/material.dart';

import '../models/exercise.dart';
import '../models/history.dart';
import '../models/workout.dart';
import '../services/workout_repository.dart';
import '../theme/app_colors.dart';
import '../utils/format.dart';
import '../widgets/exercise_image.dart';
import '../widgets/page_header.dart';
import '../widgets/responsive.dart';
import 'workout_summary_screen.dart';

// Use case: Start a workout
// include: View instructions for each exercise, View rest timer
// extend : End the workout
class WorkoutSessionScreen extends StatefulWidget {
  final Workout workout;
  final List<Exercise> exercises;

  const WorkoutSessionScreen({
    super.key,
    required this.workout,
    required this.exercises,
  });

  @override
  State<WorkoutSessionScreen> createState() => _WorkoutSessionScreenState();
}

class _WorkoutSessionScreenState extends State<WorkoutSessionScreen> {
  Timer? _ticker;
  int _elapsed = 0;

  int _exerciseIndex = 0;
  int _setNumber = 1;
  int _completedSets = 0;

  bool _resting = false;
  int _restTotal = 0;
  int _restRemaining = 0;
  // Next position to go to once the rest is over
  ({int exerciseIndex, int setNumber})? _next;

  bool _saving = false;

  Exercise get _current => widget.exercises[_exerciseIndex];
  int get _totalSets => widget.exercises.fold(0, (sum, g) => sum + g.set);

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _tick() {
    if (_saving) return;
    setState(() {
      _elapsed++;
      if (_resting) {
        _restRemaining--;
        if (_restRemaining <= 0) _endRest();
      }
    });
  }

  void _completeSet() {
    final g = _current;
    final ({int exerciseIndex, int setNumber}) next;

    if (_setNumber < g.set) {
      next = (exerciseIndex: _exerciseIndex, setNumber: _setNumber + 1);
    } else if (_exerciseIndex < widget.exercises.length - 1) {
      next = (exerciseIndex: _exerciseIndex + 1, setNumber: 1);
    } else {
      _completedSets++;
      _finish(completed: true);
      return;
    }

    setState(() {
      _completedSets++;
      _next = next;
      if (g.restSecond > 0) {
        _resting = true;
        _restTotal = g.restSecond;
        _restRemaining = g.restSecond;
      } else {
        _endRest();
      }
    });
  }

  void _endRest() {
    final next = _next;
    if (next == null) return;
    _exerciseIndex = next.exerciseIndex;
    _setNumber = next.setNumber;
    _next = null;
    _resting = false;
  }

  void _addRest(int seconds) {
    setState(() {
      _restRemaining += seconds;
      _restTotal += seconds;
    });
  }

  Future<void> _confirmEnd() async {
    if (_saving) return;
    final end = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(
          'Akhiri latihan?',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: const Text(
          'Progres sampai saat ini akan disimpan ke histori.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(
              'Lanjutkan',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'Akhiri',
              style: TextStyle(color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
    if (end == true) await _finish(completed: false);
  }

  Future<void> _finish({required bool completed}) async {
    setState(() => _saving = true);
    _ticker?.cancel();

    final History history;
    try {
      history = await WorkoutRepository.instance.addHistory(
        workoutId: widget.workout.workoutId,
        durationSeconds: _elapsed,
        completed: completed,
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal menyimpan riwayat. Coba tekan selesai lagi.'),
        ),
      );
      return;
    }
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => WorkoutSummaryScreen(
          workout: widget.workout,
          history: history,
          completed: completed,
          completedSets: _completedSets,
          totalSets: _totalSets,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmEnd();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildTopBar(),
                SizedBox(height: context.isShortScreen ? 16 : 24),
                Expanded(child: _resting ? _buildRest() : _buildExercise()),
                const SizedBox(height: 16),
                _buildActions(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CircleIconButton(icon: Icons.close_rounded, onTap: _confirmEnd),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.workout.name.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Gerakan ${_exerciseIndex + 1} dari ${widget.exercises.length}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.timer_outlined,
                    size: 16,
                    color: AppColors.textPrimary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    formatTimer(_elapsed),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: _completedSets / _totalSets,
            minHeight: 6,
            color: AppColors.primary,
            backgroundColor: AppColors.surfaceHigh,
          ),
        ),
      ],
    );
  }

  Widget _buildExercise() {
    final g = _current;
    final short = context.isShortScreen;
    return ScrollableFillColumn(
      children: [
        Text(
          'SET $_setNumber / ${g.set}',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          g.name,
          style: TextStyle(
            fontSize: short ? 28 : 34,
            height: 1.05,
            fontWeight: FontWeight.w800,
            letterSpacing: -1.2,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: short ? 12 : 20),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              '${g.reps}',
              style: TextStyle(
                fontSize: short ? 56 : 72,
                height: 1,
                fontWeight: FontWeight.w800,
                letterSpacing: -3,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'repetisi',
              style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
            ),
            const Spacer(),
            Text(
              'Istirahat ${g.restSecond} dtk',
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        if (g.image != null) ...[
          ExerciseImage(path: g.image!, radius: 22),
          const SizedBox(height: 12),
        ],
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.menu_book_rounded,
                      size: 18,
                      color: AppColors.textPrimary,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Instruksi',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  g.instructions,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.55,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRest() {
    final next = _next!;
    final nextExercise = widget.exercises[next.exerciseIndex];
    final progress = _restTotal == 0 ? 0.0 : _restRemaining / _restTotal;
    // Timer circle adapts to the screen size
    final size = context.screenSize;
    final circle = [
      220.0,
      size.width * 0.6,
      size.height * 0.28,
    ].reduce((a, b) => a < b ? a : b);

    return ScrollableFillColumn(
      children: [
        const Spacer(),
        const Text(
          'ISTIRAHAT',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
            color: AppColors.textSecondary,
          ),
        ),
        SizedBox(height: context.isShortScreen ? 16 : 24),
        Row(
          children: [
            const Spacer(),
            SizedBox(
              width: circle,
              height: circle,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 10,
                    strokeCap: StrokeCap.round,
                    color: AppColors.primary,
                    backgroundColor: AppColors.surfaceHigh,
                  ),
                  // Timer digits centered in the circle using Spacer
                  Column(
                    children: [
                      const Spacer(),
                      Row(
                        children: [
                          const Spacer(),
                          Text(
                            formatTimer(_restRemaining),
                            style: TextStyle(
                              fontSize: circle * 0.22,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -2,
                              color: AppColors.textPrimary,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                          const Spacer(),
                        ],
                      ),
                      const Spacer(),
                    ],
                  ),
                ],
              ),
            ),
            const Spacer(),
          ],
        ),
        SizedBox(height: context.isShortScreen ? 20 : 32),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.skip_next_rounded,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'SELANJUTNYA',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.2,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${nextExercise.name} · Set ${next.setNumber}/${nextExercise.set}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
      ],
    );
  }

  Widget _buildActions() {
    if (_resting) {
      return Row(
        children: [
          Expanded(
            child: PrimaryButton(
              label: '+10 dtk',
              outlined: true,
              onTap: () => _addRest(10),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: PrimaryButton(
              label: 'Lewati',
              icon: Icons.fast_forward_rounded,
              onTap: () => setState(_endRest),
            ),
          ),
        ],
      );
    }

    final isLastSet =
        _exerciseIndex == widget.exercises.length - 1 &&
        _setNumber == _current.set;
    return PrimaryButton(
      label: isLastSet ? 'Selesai latihan' : 'Set selesai',
      icon: isLastSet ? Icons.flag_rounded : Icons.check_rounded,
      loading: _saving,
      onTap: _completeSet,
    );
  }
}
