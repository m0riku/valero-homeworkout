import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class PlanStepTile extends StatelessWidget {
  final int number;
  final String title;
  final String subtitle;
  final bool done;
  final VoidCallback? onTap;

  const PlanStepTile({
    super.key,
    required this.number,
    required this.title,
    required this.subtitle,
    this.done = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: done ? AppColors.surfaceHigh : AppColors.background,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const Spacer(),
                    Row(
                      children: [
                        const Spacer(),
                        Text(
                          number.toString().padLeft(2, '0'),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                        const Spacer(),
                      ],
                    ),
                    const Spacer(),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: done ? AppColors.primary : Colors.transparent,
                  shape: BoxShape.circle,
                  border: done
                      ? null
                      : Border.all(color: AppColors.border, width: 2),
                ),
                child: done
                    ? const Icon(
                        Icons.check_rounded,
                        color: AppColors.onPrimary,
                        size: 16,
                      )
                    : null,
              ),
              const SizedBox(width: 4),
            ],
          ),
        ),
      ),
    );
  }
}
