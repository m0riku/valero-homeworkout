// Histori table in the ERD, id_latihan is a FK to Jenis_Latihan
class History {
  final int historyId;
  final int workoutId;
  final DateTime datetime;
  // In seconds
  final int durationSeconds;
  // false if the workout was ended before all sets were done
  final bool completed;

  const History({
    required this.historyId,
    required this.workoutId,
    required this.datetime,
    required this.durationSeconds,
    this.completed = true,
  });

  factory History.fromJson(Map<String, dynamic> json) => History(
    historyId: json['id_histori'] as int,
    workoutId: json['id_latihan'] as int,
    // Supabase returns UTC timestamps; convert so day grouping uses local time
    datetime: DateTime.parse(json['datetime'] as String).toLocal(),
    durationSeconds: json['durasi_latihan'] as int,
    // Older history did not record a status, treat it as completed
    completed: json['selesai'] as bool? ?? true,
  );

  Map<String, dynamic> toJson() => {
    'id_histori': historyId,
    'id_latihan': workoutId,
    'datetime': datetime.toIso8601String(),
    'durasi_latihan': durationSeconds,
    'selesai': completed,
  };
}
