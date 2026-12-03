import '../models/history.dart';

// Calorie estimate using the MET formula:
// kcal per minute = MET × 3.5 × body weight (kg) / 200.
// Body weight is not asked during onboarding, so an average of 60 kg is used.
const _bodyWeightKg = 60.0;
const _cardioId = 4;
// High-intensity cardio (burpee, jumping jack) ~8 MET,
// bodyweight strength training ~5 MET
const _cardioMet = 8.0;
const _strengthMet = 5.0;

int workoutCalories(History h) {
  final met = h.workoutId == _cardioId ? _cardioMet : _strengthMet;
  final minutes = h.durationSeconds / 60;
  return (met * 3.5 * _bodyWeightKg / 200 * minutes).round();
}

bool _isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

// Total calories from workouts logged today, including ones ended
// early, since calories were still burned during that time
int caloriesToday(List<History> history, DateTime now) => history
    .where((h) => _isSameDay(h.datetime, now))
    .fold(0, (sum, h) => sum + workoutCalories(h));

// Number of consecutive days with a completed workout, counted backwards from
// today. Workouts ended early are not counted.
// If there is no workout yet today, the streak up to yesterday still counts
// so it does not break first thing in the morning.
int streakDays(List<History> history, DateTime now) {
  final workoutDays = {
    for (final h in history)
      if (h.completed)
        DateTime(h.datetime.year, h.datetime.month, h.datetime.day),
  };
  var day = DateTime(now.year, now.month, now.day);
  if (!workoutDays.contains(day)) {
    day = day.subtract(const Duration(days: 1));
  }
  var streak = 0;
  while (workoutDays.contains(day)) {
    streak++;
    // DateTime(...) with day - 1 is safe across daylight saving changes
    day = DateTime(day.year, day.month, day.day - 1);
  }
  return streak;
}
