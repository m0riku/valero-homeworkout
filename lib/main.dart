import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config/supabase_config.dart';
import 'screens/auth_gate.dart';
import 'theme/app_colors.dart';
import 'widgets/responsive.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Aplikasi hanya mendukung mode portrait
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  // Memulihkan sesi login yang tersimpan, jika ada
  await Supabase.initialize(
    url: SupabaseConfig.url,
    anonKey: SupabaseConfig.publishableKey,
  );
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Valero',
      scrollBehavior: const AppScrollBehavior(),
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.primary,
          onPrimary: AppColors.onPrimary,
          surface: AppColors.surface,
          onSurface: AppColors.textPrimary,
        ),
      ),
      // Di layar lebar (tablet) lebar konten dibatasi dan ditengahkan
      builder: (context, child) => ColoredBox(
        color: AppColors.background,
        child: ResponsiveBody(child: child!),
      ),
      // Login, onboarding, atau aplikasi utama tergantung sesi
      home: const AuthGate(),
    );
  }
}

// Izinkan scroll dengan drag mouse/trackpad (web & desktop), tidak hanya sentuhan
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
  };

  // Pantulan lembut di tepi scroll, berlaku di semua halaman
  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const SoftBouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics());

  // Matikan efek stretch/glow saat scroll mentok di tepi
  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}

// Seperti BouncingScrollPhysics, tapi tarikan di tepi jauh lebih berat
class SoftBouncingScrollPhysics extends BouncingScrollPhysics {
  const SoftBouncingScrollPhysics({super.parent});

  @override
  SoftBouncingScrollPhysics applyTo(ScrollPhysics? ancestor) =>
      SoftBouncingScrollPhysics(parent: buildParent(ancestor));

  // Default Flutter: 0.52. Makin kecil nilainya, makin sedikit tertarik.
  @override
  double frictionFactor(double overscrollFraction) =>
      0.15 * math.pow(1 - overscrollFraction, 2);

  // Jarak maksimum konten boleh ditarik melewati tepi (dalam piksel)
  static const double maxOverscroll = 40;

  @override
  double applyBoundaryConditions(ScrollMetrics position, double value) {
    final min = position.minScrollExtent - maxOverscroll;
    final max = position.maxScrollExtent + maxOverscroll;

    // Sudah di batas dan masih ditarik keluar: tahan di tempat
    if (value < position.pixels && position.pixels <= min) {
      return value - position.pixels;
    }
    if (max <= position.pixels && position.pixels < value) {
      return value - position.pixels;
    }
    // Hampir melewati batas: berhenti tepat di batas
    if (value < min && min < position.pixels) return value - min;
    if (position.pixels < max && max < value) return value - max;
    return 0;
  }
}
