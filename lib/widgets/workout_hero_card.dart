import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'exercise_image.dart';

class WorkoutHeroCard extends StatelessWidget {
  final String title;
  final String duration;
  final String level;
  // null while data is loading: dark background only
  final String? imagePath;
  final VoidCallback? onStart;

  const WorkoutHeroCard({
    super.key,
    required this.title,
    required this.duration,
    required this.level,
    this.imagePath,
    this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 240,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Highlight illustration is shown at full card height without cropping,
            // background matches the photo edge (#101010)
            ColoredBox(
              color: const Color(0xFF101010),
              child: imagePath == null
                  ? null
                  : buildPhoto(
                      imagePath!,
                      fit: BoxFit.fitHeight,
                      alignment: Alignment.centerRight,
                      error: Container(color: AppColors.heroDark),
                    ),
            ),
            // Darken the left side so the text stays readable
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    AppColors.heroDark.withValues(alpha: 0.95),
                    AppColors.heroDark.withValues(alpha: 0.6),
                    AppColors.heroDark.withValues(alpha: 0.2),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'LATIHAN HARI INI',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      height: 1.05,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(
                        Icons.access_time,
                        color: Colors.white70,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(duration, style: _metaStyle),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text('•', style: _metaStyle),
                      ),
                      Text(level, style: _metaStyle),
                    ],
                  ),
                  const Spacer(),
                  _StartButton(onTap: onStart),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static const _metaStyle = TextStyle(
    color: Colors.white,
    fontSize: 13,
    fontWeight: FontWeight.w500,
  );
}

class _StartButton extends StatelessWidget {
  final VoidCallback? onTap;

  const _StartButton({this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(30),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 20, 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  color: AppColors.onPrimary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  color: AppColors.primary,
                  size: 16,
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                'Mulai latihan',
                style: TextStyle(
                  color: AppColors.onPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
