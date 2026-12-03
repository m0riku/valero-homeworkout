import 'package:flutter/material.dart';

import '../models/exercise.dart';
import '../models/workout.dart';
import '../services/workout_repository.dart';
import '../theme/app_colors.dart';
import '../utils/format.dart';
import '../widgets/app_text_field.dart';
import '../widgets/exercise_tile.dart';
import '../widgets/page_header.dart';
import 'exercise_picker_screen.dart';

// Use case: Custom workout (include: Choose exercises)
class CustomWorkoutScreen extends StatefulWidget {
  final ValueChanged<Workout>? onSaved;

  const CustomWorkoutScreen({super.key, this.onSaved});

  @override
  State<CustomWorkoutScreen> createState() => _CustomWorkoutScreenState();
}

class _CustomWorkoutScreenState extends State<CustomWorkoutScreen> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final List<Exercise> _exercises = [];
  bool _submitted = false;
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  bool get _nameValid => _nameController.text.trim().isNotEmpty;

  Future<void> _pickExercises() async {
    final picked = await Navigator.of(context).push<List<Exercise>>(
      MaterialPageRoute(builder: (_) => const ExercisePickerScreen()),
    );
    if (picked == null || picked.isEmpty) return;
    setState(() => _exercises.addAll(picked));
  }

  void _move(int index, int delta) {
    final target = index + delta;
    if (target < 0 || target >= _exercises.length) return;
    setState(() => _exercises.insert(target, _exercises.removeAt(index)));
  }

  Future<void> _save() async {
    setState(() => _submitted = true);
    if (!_nameValid || _exercises.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            !_nameValid
                ? 'Nama latihan wajib diisi'
                : 'Pilih minimal satu gerakan',
          ),
        ),
      );
      return;
    }

    setState(() => _saving = true);
    final Workout workout;
    try {
      workout = await WorkoutRepository.instance.addWorkout(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim().isEmpty
            ? 'Latihan custom buatan sendiri.'
            : _descriptionController.text.trim(),
        exercises: List.of(_exercises),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal menyimpan latihan. Periksa koneksi internetmu.'),
        ),
      );
      return;
    }
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('"${workout.name}" berhasil disimpan')),
    );
    setState(() {
      _saving = false;
      _submitted = false;
      _nameController.clear();
      _descriptionController.clear();
      _exercises.clear();
    });
    widget.onSaved?.call(workout);
  }

  @override
  Widget build(BuildContext context) {
    final estimate = _exercises.fold(0, (sum, g) => sum + g.estimatedSeconds);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: PageHeader(label: 'Buat sendiri', title: 'Custom Latihan'),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                children: [
                  AppTextField(
                    controller: _nameController,
                    label: 'Nama latihan',
                    hint: 'Contoh: Latihan Pagi',
                    errorText: _submitted && !_nameValid
                        ? 'Nama latihan wajib diisi'
                        : null,
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: _descriptionController,
                    label: 'Deskripsi',
                    hint: 'Tujuan atau catatan latihan (opsional)',
                    maxLines: 3,
                  ),
                  const SizedBox(height: 26),
                  Row(
                    children: [
                      const Text(
                        'GERAKAN',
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
                          _exercises.isEmpty
                              ? ''
                              : '${_exercises.length} gerakan · ±${formatDuration(estimate)}',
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
                  if (_exercises.isEmpty)
                    _EmptyExercises(error: _submitted)
                  else
                    for (var i = 0; i < _exercises.length; i++) ...[
                      ExerciseTile(
                        exercise: _exercises[i],
                        number: i + 1,
                        trailing: _TileActions(
                          canUp: i > 0,
                          canDown: i < _exercises.length - 1,
                          onUp: () => _move(i, -1),
                          onDown: () => _move(i, 1),
                          onRemove: () =>
                              setState(() => _exercises.removeAt(i)),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  const SizedBox(height: 4),
                  PrimaryButton(
                    label: 'Pilih gerakan',
                    icon: Icons.add_rounded,
                    outlined: true,
                    onTap: _pickExercises,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: PrimaryButton(
                label: 'Simpan latihan',
                icon: Icons.save_outlined,
                loading: _saving,
                onTap: _save,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyExercises extends StatelessWidget {
  final bool error;

  const _EmptyExercises({required this.error});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: error ? Colors.redAccent : AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: const [
              Spacer(),
              Icon(
                Icons.playlist_add_rounded,
                size: 32,
                color: AppColors.textSecondary,
              ),
              Spacer(),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Belum ada gerakan dipilih',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _TileActions extends StatelessWidget {
  final bool canUp;
  final bool canDown;
  final VoidCallback onUp;
  final VoidCallback onDown;
  final VoidCallback onRemove;

  const _TileActions({
    required this.canUp,
    required this.canDown,
    required this.onUp,
    required this.onDown,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    Widget button(IconData icon, VoidCallback? onTap) => IconButton(
      onPressed: onTap,
      icon: Icon(icon, size: 20),
      color: AppColors.textPrimary,
      disabledColor: AppColors.border,
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 32, height: 32),
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            button(Icons.keyboard_arrow_up_rounded, canUp ? onUp : null),
            button(Icons.keyboard_arrow_down_rounded, canDown ? onDown : null),
          ],
        ),
        button(Icons.close_rounded, onRemove),
      ],
    );
  }
}
