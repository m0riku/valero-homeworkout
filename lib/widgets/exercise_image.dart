import 'package:flutter/material.dart';

// Foto gerakan ditampilkan utuh dengan latar yang sama dengan tepinya
class ExerciseImage extends StatelessWidget {
  final String path;
  final double aspectRatio;
  final double radius;

  const ExerciseImage({
    super.key,
    required this.path,
    this.aspectRatio = 3 / 2,
    this.radius = 14,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: ColoredBox(
          color: const Color(0xFF101010),
          child: buildPhoto(
            path,
            fit: BoxFit.contain,
            error: const Icon(
              Icons.image_not_supported_outlined,
              color: Colors.white54,
            ),
          ),
        ),
      ),
    );
  }
}

// Memuat foto dari URL atau asset lokal
Widget buildPhoto(
  String path, {
  required BoxFit fit,
  Alignment alignment = Alignment.center,
  required Widget error,
}) {
  if (!path.startsWith('http')) {
    return Image.asset(
      path,
      fit: fit,
      alignment: alignment,
      errorBuilder: (_, _, _) => error,
    );
  }
  return Image.network(
    path,
    fit: fit,
    alignment: alignment,
    loadingBuilder: (context, child, progress) => progress == null
        ? child
        : const Center(
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white54,
              ),
            ),
          ),
    errorBuilder: (_, _, _) => error,
  );
}
