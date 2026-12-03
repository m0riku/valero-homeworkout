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
  // The app only supports portrait mode
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  // Restores the saved login session, if any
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
      // On wide screens (tablets) content width is limited and centered
      builder: (context, child) => ColoredBox(
        color: AppColors.background,
        child: ResponsiveBody(child: child!),
      ),
      // Login, onboarding, or the main app depending on the session
      home: const AuthGate(),
    );
  }
}

// Allow scrolling by dragging with mouse/trackpad (web & desktop), not just touch
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
  };

  // Soft bounce at the scroll edges, applied to every page
  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const SoftBouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics());

  // Disable the stretch/glow effect when scrolling hits the edge
  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}

// Like BouncingScrollPhysics, but pulling at the edge is much heavier
// so content only shifts slightly when force-scrolled
class SoftBouncingScrollPhysics extends BouncingScrollPhysics {
  const SoftBouncingScrollPhysics({super.parent});

  @override
  SoftBouncingScrollPhysics applyTo(ScrollPhysics? ancestor) =>
      SoftBouncingScrollPhysics(parent: buildParent(ancestor));

  // Flutter default: 0.52. The smaller the value, the less it stretches.
  @override
  double frictionFactor(double overscrollFraction) =>
      0.15 * math.pow(1 - overscrollFraction, 2);

  // Maximum distance content may be pulled past the edge (in pixels)
  static const double maxOverscroll = 40;

  @override
  double applyBoundaryConditions(ScrollMetrics position, double value) {
    final min = position.minScrollExtent - maxOverscroll;
    final max = position.maxScrollExtent + maxOverscroll;

    // Already at the limit and still pulled outward: hold in place
    if (value < position.pixels && position.pixels <= min) {
      return value - position.pixels;
    }
    if (max <= position.pixels && position.pixels < value) {
      return value - position.pixels;
    }
    // About to cross the limit: stop exactly at the limit
    if (value < min && min < position.pixels) return value - min;
    if (position.pixels < max && max < value) return value - max;
    return 0;
  }
}
