// ✅ workout_model.dart
class WorkoutModel {
  final String title;
  final String duration;
  final String target;
  final String image;
  final List<ExerciseModel> exercises;

  WorkoutModel({
    required this.title,
    required this.duration,
    required this.target,
    required this.image,
    required this.exercises,
  });
}

class ExerciseModel {
  final String name;
  final String image;
  final String type; // "time" or "reps"
  final String value;

  ExerciseModel({
    required this.name,
    required this.image,
    required this.type,
    required this.value,
  });
}
