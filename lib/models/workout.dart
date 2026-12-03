// Jenis_Latihan table in the ERD
class Workout {
  final int workoutId;
  final String name;
  final String description;
  // Highlight photo of the trained muscles, null for custom workouts
  final String? image;

  const Workout({
    required this.workoutId,
    required this.name,
    required this.description,
    this.image,
  });

  factory Workout.fromJson(Map<String, dynamic> json) => Workout(
    workoutId: json['id_latihan'] as int,
    name: json['nama'] as String,
    description: json['deskripsi'] as String,
    image: json['gambar'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id_latihan': workoutId,
    'nama': name,
    'deskripsi': description,
    if (image != null) 'gambar': image,
  };
}
