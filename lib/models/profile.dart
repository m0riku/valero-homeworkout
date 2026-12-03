// User profile from onboarding, stored on the device (offline)
class Profile {
  final String name;
  // Id from FitnessGoal.all
  final String goalId;
  // Time available for working out per day, in minutes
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

// Routine fitness goals for health. Each goal has a rotation pattern of
// categories (id_latihan) used as the main workout, rotating every day.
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

  // Category id_latihan: 1 Upper Body, 2 Legs & Glutes, 3 Core, 4 Cardio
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

  // Today's main workout, alternating according to the rotation pattern
  int workoutForDay(DateTime day) {
    final dayIndex = DateTime(
      day.year,
      day.month,
      day.day,
    ).difference(DateTime(2000)).inDays;
    return rotation[dayIndex % rotation.length];
  }
}

// Short names of built-in categories for the banner and daily plan
const categoryShortNames = {
  1: 'Tubuh Atas\n& Punggung',
  2: 'Kaki &\nBokong',
  3: 'Otot\nInti',
  4: 'Kardio &\nKelincahan',
};

// Daily workout time options in onboarding, in minutes
const dailyMinuteOptions = [10, 20, 30, 45];
