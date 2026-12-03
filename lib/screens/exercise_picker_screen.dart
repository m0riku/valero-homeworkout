import 'package:flutter/material.dart';

import '../models/exercise.dart';
import '../models/workout.dart';
import '../services/workout_repository.dart';
import '../theme/app_colors.dart';
import '../widgets/exercise_image.dart';
import '../widgets/exercise_tile.dart';
import '../widgets/page_header.dart';
import '../widgets/state_view.dart';

// Use case: Choose exercises
// A custom workout is built from the exercises available in the app:
// 1. Tap an exercise -> popup with photo, instructions, and reps/sets setup
// 2. Continue -> popup to set rest seconds for each exercise
// Returns the list of exercises in the order they were selected.
class ExercisePickerScreen extends StatefulWidget {
  const ExercisePickerScreen({super.key});

  @override
  State<ExercisePickerScreen> createState() => _ExercisePickerScreenState();
}

class _ExercisePickerScreenState extends State<ExercisePickerScreen> {
  final _repo = WorkoutRepository.instance;
  late Future<_PickerData> _future;
  // Selected exercises with the reps and sets chosen by the user.
  // Map insertion order determines the exercise order in the workout.
  final Map<int, Exercise> _selected = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _future = _loadData();
  }

  Future<_PickerData> _loadData() async {
    final results = await Future.wait([
      _repo.getWorkouts(),
      _repo.getExerciseLibrary(),
    ]);
    return _PickerData(
      workouts: results[0] as List<Workout>,
      exercises: results[1] as List<Exercise>,
    );
  }

  Future<void> _openDetail(Exercise g) async {
    final existing = _selected[g.exerciseId];
    final result = await showModalBottomSheet<_DetailResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) =>
          _DetailSheet(exercise: existing ?? g, isSelected: existing != null),
    );
    if (result == null) return;
    setState(() {
      if (result.removed) {
        _selected.remove(g.exerciseId);
      } else {
        // Map keeps insertion order, so updating an exercise that is
        // already selected does not change its position
        _selected[g.exerciseId] = result.exercise!;
      }
    });
  }

  Future<void> _configureRest() async {
    final result = await showModalBottomSheet<List<Exercise>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _RestSheet(exercises: _selected.values.toList()),
    );
    if (result == null || !mounted) return;
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: PageHeader(
                label: 'Custom latihan',
                title: 'Pilih Gerakan',
                showBack: true,
              ),
            ),
            Expanded(
              child: FutureBuilder<_PickerData>(
                future: _future,
                builder: (context, snapshot) => _buildList(snapshot),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: PrimaryButton(
                label: _selected.isEmpty
                    ? 'Ketuk gerakan untuk memilih'
                    : 'Lanjut · ${_selected.length} gerakan',
                icon: _selected.isEmpty ? null : Icons.arrow_forward_rounded,
                onTap: _selected.isEmpty ? null : _configureRest,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(AsyncSnapshot<_PickerData> snapshot) {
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

    final data = snapshot.data!;
    // Exercises are grouped by category so they are easy to find
    final groups = [
      for (final l in data.workouts)
        (
          name: l.name,
          exercises: data.exercises
              .where((g) => g.workoutId == l.workoutId)
              .toList(),
        ),
    ].where((group) => group.exercises.isNotEmpty).toList();
    final selectionOrder = _selected.keys.toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      children: [
        for (var i = 0; i < groups.length; i++) ...[
          if (i > 0) const SizedBox(height: 16),
          _SectionHeader(
            title: groups[i].name,
            count: groups[i].exercises.length,
          ),
          for (var j = 0; j < groups[i].exercises.length; j++)
            _buildTile(groups[i].exercises[j], j, selectionOrder),
        ],
      ],
    );
  }

  Widget _buildTile(Exercise g, int index, List<int> selectionOrder) {
    final order = selectionOrder.indexOf(g.exerciseId);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ExerciseTile(
        // Show the user's chosen reps and sets if already selected
        exercise: _selected[g.exerciseId] ?? g,
        number: index + 1,
        showRest: false,
        highlighted: order >= 0,
        onTap: () => _openDetail(g),
        trailing: _SelectBadge(order: order),
      ),
    );
  }
}

class _PickerData {
  final List<Workout> workouts;
  final List<Exercise> exercises;

  const _PickerData({required this.workouts, required this.exercises});
}

// exercise holds the new values; removed = true if it was deselected
typedef _DetailResult = ({Exercise? exercise, bool removed});

// Exercise detail popup: photo, instructions, and reps/sets setup
class _DetailSheet extends StatefulWidget {
  final Exercise exercise;
  final bool isSelected;

  const _DetailSheet({required this.exercise, required this.isSelected});

  @override
  State<_DetailSheet> createState() => _DetailSheetState();
}

class _DetailSheetState extends State<_DetailSheet> {
  late int _reps = widget.exercise.reps;
  late int _set = widget.exercise.set;

  void _save() => Navigator.of(context).pop<_DetailResult>((
    exercise: widget.exercise.copyWith(reps: _reps, set: _set),
    removed: false,
  ));

  @override
  Widget build(BuildContext context) {
    final g = widget.exercise;
    return _SheetFrame(
      title: g.name,
      content: [
        if (g.image != null) ...[
          ExerciseImage(path: g.image!, radius: 20),
          const SizedBox(height: 16),
        ],
        Text(
          g.instructions,
          style: const TextStyle(
            fontSize: 14,
            height: 1.5,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 20),
        _Stepper(
          label: 'Repetisi',
          value: _reps,
          unit: 'rep',
          min: 1,
          max: 100,
          step: 1,
          onChanged: (v) => setState(() => _reps = v),
        ),
        const SizedBox(height: 10),
        _Stepper(
          label: 'Set',
          value: _set,
          unit: 'set',
          min: 1,
          max: 10,
          step: 1,
          onChanged: (v) => setState(() => _set = v),
        ),
      ],
      actions: widget.isSelected
          ? Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    label: 'Hapus',
                    icon: Icons.delete_outline_rounded,
                    outlined: true,
                    onTap: () => Navigator.of(context)
                        .pop<_DetailResult>((exercise: null, removed: true)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: PrimaryButton(
                    label: 'Simpan',
                    icon: Icons.check_rounded,
                    onTap: _save,
                  ),
                ),
              ],
            )
          : PrimaryButton(
              label: 'Pilih gerakan',
              icon: Icons.add_rounded,
              onTap: _save,
            ),
    );
  }
}

// Rest setup popup: rest seconds between sets for each exercise,
// also used as the pause before moving to the next exercise
class _RestSheet extends StatefulWidget {
  final List<Exercise> exercises;

  const _RestSheet({required this.exercises});

  @override
  State<_RestSheet> createState() => _RestSheetState();
}

class _RestSheetState extends State<_RestSheet> {
  static const _quickOptions = [15, 30, 45, 60];

  late final List<int> _rest = [for (final g in widget.exercises) g.restSecond];

  @override
  Widget build(BuildContext context) {
    return _SheetFrame(
      title: 'Atur waktu istirahat',
      subtitle:
          'Istirahat setelah setiap set, juga sebelum pindah ke gerakan '
          'berikutnya.',
      content: [
        const Text(
          'SAMAKAN SEMUA',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.5,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final seconds in _quickOptions)
              _Chip(
                label: '$seconds dtk',
                selected: _rest.every((r) => r == seconds),
                onTap: () =>
                    setState(() => _rest.fillRange(0, _rest.length, seconds)),
              ),
          ],
        ),
        const SizedBox(height: 20),
        for (var i = 0; i < widget.exercises.length; i++) ...[
          _Stepper(
            label: '${i + 1}. ${widget.exercises[i].name}',
            caption:
                '${widget.exercises[i].set} set × '
                '${widget.exercises[i].reps} rep',
            value: _rest[i],
            unit: 'dtk',
            min: 0,
            max: 180,
            step: 5,
            onChanged: (v) => setState(() => _rest[i] = v),
          ),
          const SizedBox(height: 10),
        ],
      ],
      actions: PrimaryButton(
        label: 'Tambahkan ke latihan',
        icon: Icons.check_rounded,
        onTap: () => Navigator.of(context).pop([
          for (var i = 0; i < widget.exercises.length; i++)
            widget.exercises[i].copyWith(restSecond: _rest[i]),
        ]),
      ),
    );
  }
}

// Popup frame: handle, title, scrollable content, buttons at the bottom
class _SheetFrame extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<Widget> content;
  final Widget actions;

  const _SheetFrame({
    required this.title,
    this.subtitle,
    required this.content,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 10),
        Row(
          children: [
            const Spacer(),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Spacer(),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                  color: AppColors.textPrimary,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 6),
                Text(
                  subtitle!,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
        Flexible(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            children: content,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: actions,
        ),
      ],
    );
  }
}

class _Stepper extends StatelessWidget {
  final String label;
  final String? caption;
  final int value;
  final String unit;
  final int min;
  final int max;
  final int step;
  final ValueChanged<int> onChanged;

  const _Stepper({
    required this.label,
    this.caption,
    required this.value,
    required this.unit,
    required this.min,
    required this.max,
    required this.step,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (caption != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    caption!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          _RoundButton(
            icon: Icons.remove_rounded,
            onTap: value - step >= min ? () => onChanged(value - step) : null,
          ),
          SizedBox(
            width: 68,
            child: Text(
              '$value $unit',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
          _RoundButton(
            icon: Icons.add_rounded,
            onTap: value + step <= max ? () => onChanged(value + step) : null,
          ),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _RoundButton({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: onTap == null ? 0.35 : 1,
      child: Material(
        color: AppColors.surface,
        shape: const CircleBorder(side: BorderSide(color: AppColors.border)),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 38,
            height: 38,
            child: Icon(icon, size: 20, color: AppColors.textPrimary),
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : AppColors.background,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? AppColors.primary : AppColors.border,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected ? AppColors.onPrimary : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;

  const _SectionHeader({required this.title, required this.count});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              title.toUpperCase(),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.5,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '$count gerakan',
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

// Circle showing the selection order, empty when not selected
class _SelectBadge extends StatelessWidget {
  final int order;

  const _SelectBadge({required this.order});

  @override
  Widget build(BuildContext context) {
    final selected = order >= 0;
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: selected ? AppColors.primary : Colors.transparent,
        shape: BoxShape.circle,
        border: selected ? null : Border.all(color: AppColors.border, width: 2),
      ),
      child: selected
          ? Column(
              children: [
                const Spacer(),
                Row(
                  children: [
                    const Spacer(),
                    Text(
                      '${order + 1}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.onPrimary,
                      ),
                    ),
                    const Spacer(),
                  ],
                ),
                const Spacer(),
              ],
            )
          : null,
    );
  }
}
