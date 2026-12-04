// Tabel Jenis_Latihan di ERD
class Workout {
  final int workoutId;
  final String name;
  final String description;
  // Foto highlight otot yang dilatih, null untuk latihan custom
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
