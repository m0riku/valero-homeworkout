// Tabel Histori di ERD, id_latihan adalah FK ke Jenis_Latihan
class History {
  final int historyId;
  final int workoutId;
  final DateTime datetime;
  // Dalam detik
  final int durationSeconds;
  // false jika latihan diakhiri sebelum semua set selesai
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
    // Supabase mengembalikan waktu UTC; dikonversi agar pengelompokan hari pakai waktu lokal
    datetime: DateTime.parse(json['datetime'] as String).toLocal(),
    durationSeconds: json['durasi_latihan'] as int,
    // Histori lama tidak mencatat status, anggap selesai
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
