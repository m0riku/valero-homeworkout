import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/exercise.dart';
import '../models/history.dart';
import '../models/workout.dart';

// Data source: Supabase tables jenis_latihan, gerakan and histori.
// Built-in workouts have user_id null and are visible to everyone; custom
// workouts and history belong to the logged-in user (enforced by RLS).
// Data is fetched once per login and cached in memory.
class WorkoutRepository {
  WorkoutRepository._();
  static final instance = WorkoutRepository._();

  SupabaseClient get _db => Supabase.instance.client;

  final List<Workout> _workouts = [];
  final List<Exercise> _exercises = [];
  final List<History> _history = [];
  Future<void>? _loading;

  // Ids of user-created workouts, to tell them apart from built-in ones
  final Set<int> _customWorkoutIds = {};

  static const _workoutColumns = 'id_latihan, nama, deskripsi, gambar, user_id';
  static const _exerciseColumns =
      'id_gerakan, id_latihan, nama, instruksi, gambar, repetisi, set, '
      'rest_second, urutan';
  static const _historyColumns =
      'id_histori, id_latihan, datetime, durasi_latihan, selesai';

  Future<void> _ensureLoaded() {
    final loading = _loading ??= _loadAll();
    // A failed load (e.g. no internet) is retried on the next call
    return loading.catchError((Object e) {
      _loading = null;
      throw e;
    });
  }

  Future<void> _loadAll() async {
    final results = await Future.wait([
      _db.from('jenis_latihan').select(_workoutColumns).order('id_latihan'),
      _db
          .from('gerakan')
          .select(_exerciseColumns)
          .order('id_latihan')
          .order('urutan'),
      _db
          .from('histori')
          .select(_historyColumns)
          .order('datetime', ascending: false),
    ]);
    _clearCache();
    for (final row in results[0]) {
      final workout = Workout.fromJson(row);
      _workouts.add(workout);
      if (row['user_id'] != null) _customWorkoutIds.add(workout.workoutId);
    }
    _exercises.addAll(results[1].map(Exercise.fromJson));
    _history.addAll(results[2].map(History.fromJson));
  }

  void _clearCache() {
    _workouts.clear();
    _exercises.clear();
    _history.clear();
    _customWorkoutIds.clear();
  }

  Future<List<Workout>> getWorkouts() async {
    await _ensureLoaded();
    return List.unmodifiable(_workouts);
  }

  // true for user-created workouts, false for built-in categories.
  // Call after data is loaded (e.g. after getWorkouts).
  bool isCustomWorkout(int workoutId) => _customWorkoutIds.contains(workoutId);

  Future<Workout?> getWorkoutById(int workoutId) async {
    final all = await getWorkouts();
    for (final l in all) {
      if (l.workoutId == workoutId) return l;
    }
    return null;
  }

  Future<List<Exercise>> getAllExercises() async {
    await _ensureLoaded();
    return List.unmodifiable(_exercises);
  }

  Future<List<Exercise>> getExercisesByWorkout(int workoutId) async {
    await _ensureLoaded();
    return _exercises.where((g) => g.workoutId == workoutId).toList()
      ..sort((a, b) => a.order.compareTo(b.order));
  }

  // Unique exercises (by name) to choose from when building a custom workout
  Future<List<Exercise>> getExerciseLibrary() async {
    final all = await getAllExercises();
    final seen = <String>{};
    return [
      for (final g in all)
        if (seen.add(g.name.toLowerCase())) g,
    ];
  }

  // Most recent history first
  Future<List<History>> getHistory() async {
    await _ensureLoaded();
    return _history.toList()..sort((a, b) => b.datetime.compareTo(a.datetime));
  }

  Future<Workout> addWorkout({
    required String name,
    required String description,
    required List<Exercise> exercises,
  }) async {
    await _ensureLoaded();

    // user_id is filled in by the database (default auth.uid())
    final row = await _db
        .from('jenis_latihan')
        .insert({'nama': name, 'deskripsi': description})
        .select(_workoutColumns)
        .single();
    final workout = Workout.fromJson(row);

    if (exercises.isNotEmpty) {
      final rows = await _db
          .from('gerakan')
          .insert([
            for (var i = 0; i < exercises.length; i++)
              {
                'id_latihan': workout.workoutId,
                'nama': exercises[i].name,
                'instruksi': exercises[i].instructions,
                'gambar': exercises[i].image,
                'repetisi': exercises[i].reps,
                'set': exercises[i].set,
                'rest_second': exercises[i].restSecond,
                'urutan': i + 1,
              },
          ])
          .select(_exerciseColumns);
      _exercises.addAll(rows.map(Exercise.fromJson));
    }

    _workouts.add(workout);
    _customWorkoutIds.add(workout.workoutId);
    return workout;
  }

  Future<History> addHistory({
    required int workoutId,
    required int durationSeconds,
    required bool completed,
  }) async {
    await _ensureLoaded();

    final row = await _db
        .from('histori')
        .insert({
          'id_latihan': workoutId,
          'datetime': DateTime.now().toUtc().toIso8601String(),
          'durasi_latihan': durationSeconds,
          'selesai': completed,
        })
        .select(_historyColumns)
        .single();
    final history = History.fromJson(row);
    _history.add(history);
    return history;
  }
}
