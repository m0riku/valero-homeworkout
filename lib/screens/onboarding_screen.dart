import 'package:flutter/material.dart';

import '../models/profile.dart';
import '../services/profile_repository.dart';
import '../theme/app_colors.dart';
import '../widgets/app_text_field.dart';
import '../widgets/page_header.dart';
import 'main_screen.dart';

// Shown once when the app is opened for the first time.
// Fills in the profile: name, fitness goal, and available time.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _stepCount = 3;

  final _controller = PageController();
  final _nameController = TextEditingController();
  int _step = 0;
  String? _goalId;
  int? _dailyMinutes;
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    _nameController.dispose();
    super.dispose();
  }

  bool get _stepValid => switch (_step) {
    0 => _nameController.text.trim().isNotEmpty,
    1 => _goalId != null,
    _ => _dailyMinutes != null,
  };

  void _goTo(int step) {
    FocusScope.of(context).unfocus();
    setState(() => _step = step);
    _controller.animateToPage(
      step,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _next() async {
    if (_step < _stepCount - 1) {
      _goTo(_step + 1);
      return;
    }
    setState(() => _saving = true);
    try {
      await ProfileRepository.instance.save(
        Profile(
          name: _nameController.text.trim(),
          goalId: _goalId!,
          dailyMinutes: _dailyMinutes!,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal menyimpan profil. Periksa koneksi internetmu.'),
        ),
      );
      return;
    }
    if (!mounted) return;
    Navigator.of(context)
        .pushReplacement(MaterialPageRoute(builder: (_) => const MainScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final last = _step == _stepCount - 1;

    return PopScope(
      // Android back button goes back one step instead of leaving the app
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goTo(_step - 1);
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: _ProgressHeader(
                  step: _step,
                  total: _stepCount,
                  onBack: _step == 0 ? null : () => _goTo(_step - 1),
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _controller,
                  // Steps only change via the button so input gets validated
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _StepPage(
                      label: 'Kenalan dulu',
                      title: 'Siapa namamu?',
                      description:
                          'Nama ini disimpan di akunmu dan dipakai '
                          'untuk menyapamu di beranda.',
                      child: AppTextField(
                        controller: _nameController,
                        label: 'Nama',
                        hint: 'Contoh: Andi',
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    _StepPage(
                      label: 'Tujuan latihan',
                      title: 'Apa yang ingin kamu capai?',
                      description:
                          'Kami akan menyusun latihan rutin harian yang '
                          'sesuai dengan tujuanmu.',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final t in FitnessGoal.all) ...[
                            _GoalOption(
                              goal: t,
                              selected: _goalId == t.id,
                              onTap: () => setState(() => _goalId = t.id),
                            ),
                            const SizedBox(height: 12),
                          ],
                        ],
                      ),
                    ),
                    _StepPage(
                      label: 'Waktu latihan',
                      title: 'Berapa lama waktu\nlatihanmu per hari?',
                      description:
                          'Rencana harian di beranda akan disusun agar '
                          'muat dalam waktu ini.',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final minutes in dailyMinuteOptions) ...[
                            _DurationOption(
                              minutes: minutes,
                              selected: _dailyMinutes == minutes,
                              onTap: () =>
                                  setState(() => _dailyMinutes = minutes),
                            ),
                            const SizedBox(height: 12),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: PrimaryButton(
                  label: last ? 'Mulai latihan' : 'Lanjut',
                  icon: last
                      ? Icons.play_arrow_rounded
                      : Icons.arrow_forward_rounded,
                  loading: _saving,
                  onTap: _stepValid ? _next : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProgressHeader extends StatelessWidget {
  final int step;
  final int total;
  final VoidCallback? onBack;

  const _ProgressHeader({
    required this.step,
    required this.total,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Row(
        children: [
          // Still takes up space on the first step so the layout does not shift
          Opacity(
            opacity: onBack == null ? 0 : 1,
            child: CircleIconButton(
              icon: Icons.arrow_back_rounded,
              onTap: onBack,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Row(
              children: [
                for (var i = 0; i < total; i++) ...[
                  Expanded(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      height: 6,
                      decoration: BoxDecoration(
                        color: i <= step
                            ? AppColors.primary
                            : AppColors.surfaceHigh,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                  if (i < total - 1) const SizedBox(width: 6),
                ],
              ],
            ),
          ),
          const SizedBox(width: 16),
          Text(
            '${step + 1}/$total',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _StepPage extends StatelessWidget {
  final String label;
  final String title;
  final String description;
  final Widget child;

  const _StepPage({
    required this.label,
    required this.title,
    required this.description,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.5,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          title,
          style: const TextStyle(
            fontSize: 30,
            height: 1.1,
            fontWeight: FontWeight.w800,
            letterSpacing: -1,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          description,
          style: const TextStyle(
            fontSize: 15,
            height: 1.5,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 28),
        child,
      ],
    );
  }
}

class _GoalOption extends StatelessWidget {
  static const _icons = {
    'turun_berat_badan': Icons.monitor_weight_outlined,
    'kebugaran': Icons.favorite_border_rounded,
    'kekuatan': Icons.fitness_center_rounded,
    'stamina': Icons.directions_run_rounded,
  };

  final FitnessGoal goal;
  final bool selected;
  final VoidCallback onTap;

  const _GoalOption({
    required this.goal,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _OptionCard(
      selected: selected,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.surfaceHigh,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              _icons[goal.id] ?? Icons.fitness_center_rounded,
              color: AppColors.textPrimary,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  goal.label,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  goal.description,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _RadioDot(selected: selected),
        ],
      ),
    );
  }
}

class _DurationOption extends StatelessWidget {
  final int minutes;
  final bool selected;
  final VoidCallback onTap;

  const _DurationOption({
    required this.minutes,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _OptionCard(
      selected: selected,
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 56,
            child: Text(
              '$minutes',
              style: const TextStyle(
                fontSize: 30,
                height: 1,
                fontWeight: FontWeight.w800,
                letterSpacing: -1.2,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const Expanded(
            child: Text(
              'menit per hari',
              style: TextStyle(fontSize: 15, color: AppColors.textSecondary),
            ),
          ),
          _RadioDot(selected: selected),
        ],
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  const _OptionCard({
    required this.selected,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(
          color: selected ? AppColors.primary : AppColors.border,
          width: selected ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(padding: const EdgeInsets.all(14), child: child),
      ),
    );
  }
}

class _RadioDot extends StatelessWidget {
  final bool selected;

  const _RadioDot({required this.selected});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: selected ? AppColors.primary : Colors.transparent,
        shape: BoxShape.circle,
        border: selected ? null : Border.all(color: AppColors.border, width: 2),
      ),
      child: selected
          ? const Icon(
              Icons.check_rounded,
              size: 16,
              color: AppColors.onPrimary,
            )
          : null,
    );
  }
}
