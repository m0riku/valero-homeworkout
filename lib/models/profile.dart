// Profil pengguna dari onboarding
class Profile {
  final String name;
  // Id dari FitnessGoal.all
  final String goalId;
  // Waktu latihan yang tersedia per hari, dalam menit
  final int dailyMinutes;

  const Profile({
    required this.name,
    required this.goalId,
    required this.dailyMinutes,
  });

  factory Profile.fromJson(Map<String, dynamic> json) => Profile(
    name: json['nama'] as String,
    goalId: json['id_tujuan'] as String,
    dailyMinutes: json['waktu_menit'] as int,
  );

  Map<String, dynamic> toJson() => {
    'nama': name,
    'id_tujuan': goalId,
    'waktu_menit': dailyMinutes,
  };

  FitnessGoal get goal => FitnessGoal.all.firstWhere((t) => t.id == goalId);
}

// Tujuan kebugaran, masing-masing dengan rotasi kategori harian
class FitnessGoal {
  final String id;
  final String label;
  final String description;
  final List<int> rotation;

  const FitnessGoal({
    required this.id,
    required this.label,
    required this.description,
    required this.rotation,
  });

  // Kategori id_latihan: 1 Tubuh Atas, 2 Kaki & Bokong, 3 Core, 4 Kardio
  static const all = [
    FitnessGoal(
      id: 'turun_berat_badan',
      label: 'Menurunkan berat badan',
      description: 'Kardio lebih sering untuk membakar kalori',
      rotation: [4, 2, 4, 3],
    ),
    FitnessGoal(
      id: 'kebugaran',
      label: 'Menjaga kebugaran & kesehatan',
      description: 'Latihan seimbang untuk seluruh tubuh',
      rotation: [4, 1, 2, 3],
    ),
    FitnessGoal(
      id: 'kekuatan',
      label: 'Membentuk & menguatkan otot',
      description: 'Bergiliran melatih tubuh atas, kaki, dan perut',
      rotation: [1, 2, 3],
    ),
    FitnessGoal(
      id: 'stamina',
      label: 'Meningkatkan stamina',
      description: 'Daya tahan jantung dan otot kaki',
      rotation: [4, 2, 4, 1],
    ),
  ];

  // Latihan utama hari ini, bergantian sesuai pola rotasi
  int workoutForDay(DateTime day) {
    final dayIndex = DateTime(
      day.year,
      day.month,
      day.day,
    ).difference(DateTime(2000)).inDays;
    return rotation[dayIndex % rotation.length];
  }
}

// Nama pendek kategori bawaan untuk banner dan rencana harian
const categoryShortNames = {
  1: 'Tubuh Atas\n& Punggung',
  2: 'Kaki &\nBokong',
  3: 'Otot\nInti',
  4: 'Kardio &\nKelincahan',
};

// Pilihan waktu latihan harian di onboarding, dalam menit
const dailyMinuteOptions = [10, 20, 30, 45];
