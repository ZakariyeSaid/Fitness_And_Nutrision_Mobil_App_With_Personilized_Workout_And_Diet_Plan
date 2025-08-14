// ✅ workout_controller.dart

import 'package:fitness_nutrision_app/models/workout_model.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';

class WorkoutController extends GetxController {
  var workouts = <WorkoutModel>[].obs;

  @override
  void onInit() {
    loadMockData();
    super.onInit();
  }

  void loadMockData() {
    workouts.value = [
      WorkoutModel(
        title: 'Full Body HIIT',
        duration: '30 mins',
        target: 'Fat Burn',
        image: 'full_body.jpg',
        exercises: [
          ExerciseModel(
              name: 'Jumping Jacks',
              image: 'Jumping_jacks.png',
              type: 'time',
              value: '30 sec'),
          ExerciseModel(
              name: 'Push-up',
              image: 'Pushup.jpg',
              type: 'reps',
              value: '15 reps'),
          ExerciseModel(
              name: 'Mountain Climbers',
              image: 'Mountain_Climbers.jpg',
              type: 'time',
              value: '30 sec'),
          ExerciseModel(
              name: 'Planks',
              image: 'Planks.jpg',
              type: 'time',
              value: '1 min'),
        ],
      ),
      WorkoutModel(
        title: 'Upper Body Strength',
        duration: '45 mins',
        target: 'Muscle Gain',
        image: 'upper_body.jpeg',
        exercises: [
          ExerciseModel(
              name: 'Push-up',
              image: 'Pushup.jpg',
              type: 'reps',
              value: '20 reps'),
          ExerciseModel(
              name: 'Dumbbell Row',
              image: 'dumbel.webp',
              type: 'reps',
              value: '12 reps'),
          ExerciseModel(
              name: 'Shoulder Press',
              image: 'shoulder.png',
              type: 'reps',
              value: '10 reps'),
          ExerciseModel(
              name: 'Biceps Curls',
              image: 'biceps.jpg',
              type: 'reps',
              value: '15 reps'),
        ],
      ),
      WorkoutModel(
        title: 'Core Crusher',
        duration: '20 mins',
        target: 'Abs + Core',
        image: 'abbs.jpeg',
        exercises: [
          ExerciseModel(
              name: 'Sit up',
              image: 'Sit_up.jpg',
              type: 'reps',
              value: '20 reps'),
          ExerciseModel(
              name: 'Russian Twists',
              image: 'Russian_Twists.jpg',
              type: 'reps',
              value: '30 reps'),
          ExerciseModel(
              name: 'Leg Raises',
              image: 'Leg_Raises.jpg',
              type: 'reps',
              value: '15 reps'),
          ExerciseModel(
              name: 'Planks',
              image: 'Planks.jpg',
              type: 'time',
              value: '1 min'),
        ],
      ),
      WorkoutModel(
        title: 'Leg Day Burnout',
        duration: '40 mins',
        target: 'Legs + Glutes',
        image: 'calfes.png',
        exercises: [
          ExerciseModel(
              name: 'Squat',
              image: 'Squat.jpg',
              type: 'reps',
              value: '20 reps'),
          ExerciseModel(
              name: 'Lunge',
              image: 'Lunge.jpg',
              type: 'reps',
              value: '12 reps'),
          ExerciseModel(
              name: 'Calf Raises',
              image: 'Calf_Raises.jpg',
              type: 'reps',
              value: '15 reps'),
          ExerciseModel(
              name: 'Jump Squat',
              image: 'Jump_Squat.avif',
              type: 'reps',
              value: '10 reps'),
        ],
      ),
    ];
  }
}
