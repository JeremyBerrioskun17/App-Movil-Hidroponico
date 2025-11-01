class Diagnosis {
  final String id;
  final String title;
  final DateTime createdAt;
  final String imagePath;
  final double score;

  // Nuevos campos:
  final String userName;
  final String plantType;
  final String pestType;
  final String? notes;

  Diagnosis({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.imagePath,
    required this.score,
    required this.userName,
    required this.plantType,
    required this.pestType,
    this.notes,
  });
}
