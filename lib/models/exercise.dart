// Gerakan table in the ERD, id_latihan is a FK to Jenis_Latihan
class Exercise {
  final int exerciseId;
  final int workoutId;
  final String name;
  final String instructions;
  // Instruction photo URL in the Supabase Storage bucket exercise-images
  final String? image;
  final int reps;
  final int set;
  final int restSecond;
  final int order;

  const Exercise({
    required this.exerciseId,
    required this.workoutId,
    required this.name,
    required this.instructions,
    this.image,
    required this.reps,
    required this.set,
    required this.restSecond,
    required this.order,
  });

  factory Exercise.fromJson(Map<String, dynamic> json) => Exercise(
    exerciseId: json['id_gerakan'] as int,
    workoutId: json['id_latihan'] as int,
    name: json['nama'] as String,
    instructions: json['instruksi'] as String,
    image: json['gambar'] as String?,
    reps: json['repetisi'] as int,
    set: json['set'] as int,
    restSecond: json['rest_second'] as int,
    order: json['urutan'] as int,
  );

  Map<String, dynamic> toJson() => {
    'id_gerakan': exerciseId,
    'id_latihan': workoutId,
    'nama': name,
    'instruksi': instructions,
    if (image != null) 'gambar': image,
    'repetisi': reps,
    'set': set,
    'rest_second': restSecond,
    'urutan': order,
  };

  Exercise copyWith({
    int? exerciseId,
    int? workoutId,
    int? reps,
    int? set,
    int? restSecond,
    int? order,
  }) => Exercise(
    exerciseId: exerciseId ?? this.exerciseId,
    workoutId: workoutId ?? this.workoutId,
    name: name,
    instructions: instructions,
    image: image,
    reps: reps ?? this.reps,
    set: set ?? this.set,
    restSecond: restSecond ?? this.restSecond,
    order: order ?? this.order,
  );

  // Estimated duration: 3 seconds per rep plus rest between sets
  int get estimatedSeconds => set * reps * 3 + (set - 1) * restSecond;
}
