import '../models/history.dart';

// Estimasi kalori dengan rumus MET, asumsi berat badan 60 kg
const _bodyWeightKg = 60.0;
const _cardioId = 4;
// Kardio ~8 MET, latihan kekuatan bodyweight ~5 MET
const _cardioMet = 8.0;
const _strengthMet = 5.0;

int workoutCalories(History h) {
  final met = h.workoutId == _cardioId ? _cardioMet : _strengthMet;
  final minutes = h.durationSeconds / 60;
  return (met * 3.5 * _bodyWeightKg / 200 * minutes).round();
}

bool _isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

// Total kalori dari latihan hari ini, termasuk yang diakhiri lebih awal
int caloriesToday(List<History> history, DateTime now) => history
    .where((h) => _isSameDay(h.datetime, now))
    .fold(0, (sum, h) => sum + workoutCalories(h));

// Jumlah hari berturut-turut dengan latihan selesai, hari ini opsional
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
    // DateTime(...) dengan day - 1 aman terhadap pergantian daylight saving
    day = DateTime(day.year, day.month, day.day - 1);
  }
  return streak;
}
