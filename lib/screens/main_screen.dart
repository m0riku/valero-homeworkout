import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../widgets/custom_bottom_nav.dart';
import 'custom_workout_screen.dart';
import 'history_screen.dart';
import 'home_screen.dart';
import 'workout_list_screen.dart';

// Main shell with bottom navigation.
// Tabs are rebuilt on every selection so their data is always reloaded.
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _index = 0;
  // Tab on the workout page: 0 Rekomendasi, 1 Latihanmu
  int _workoutTab = 0;

  void _goTo(int index, {int workoutTab = 0}) => setState(() {
    _index = index;
    _workoutTab = workoutTab;
  });

  @override
  Widget build(BuildContext context) {
    final body = switch (_index) {
      0 => const HomeScreen(),
      1 => WorkoutListScreen(
        // Different key per tab so the initial tab changes too
        key: ValueKey(_workoutTab),
        initialTab: _workoutTab,
        onCreateWorkout: () => _goTo(2),
      ),
      // After saving, show it in the "Latihanmu" tab
      2 => CustomWorkoutScreen(onSaved: (_) => _goTo(1, workoutTab: 1)),
      _ => const HistoryScreen(),
    };

    return Scaffold(
      backgroundColor: AppColors.background,
      body: body,
      bottomNavigationBar: CustomBottomNav(
        currentIndex: _index,
        onTap: (i) => _goTo(i),
      ),
    );
  }
}
