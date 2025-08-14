import 'package:fitness_nutrision_app/controllers/auth_controller.dart';
import 'package:fitness_nutrision_app/models/workout_model.dart';
import 'package:fitness_nutrision_app/views/dashboard/workout_card.dart';
import 'package:fitness_nutrision_app/views/dashboard/workout_detail_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class WeeklyWorkoutScheduleView extends StatelessWidget {
  final String goal;

  WeeklyWorkoutScheduleView({this.goal = 'Muscle Gain'});

  final Map<String, WorkoutModel> muscleGainSchedule = {
    'Saturday': WorkoutModel(
      title: 'Chest + Biceps',
      duration: '45 mins',
      target: 'Upper Body',
      image: 'Chest.jpg',
      exercises: [
        ExerciseModel(
            name: 'Barbell Curl',
            image: 'Barbell_Curl.gif',
            type: 'reps',
            value: '15 reps'),
        ExerciseModel(
            name: 'Bench Press',
            image: 'Brench_Press.gif',
            type: 'reps',
            value: '12 reps'),
        ExerciseModel(
            name: 'Incline Press',
            image: 'Incline_Press.gif',
            type: 'reps',
            value: '10 reps'),
      ],
    ),
    'Sunday': WorkoutModel(
      title: 'Back + Triceps',
      duration: '45 mins',
      target: 'Upper Body',
      image: 'Back.jpg',
      exercises: [
        ExerciseModel(
            name: 'Deadlifts',
            image: 'Deadlifts.gif',
            type: 'reps',
            value: '10 reps'),
        ExerciseModel(
            name: 'Dips', image: 'Dips.gif', type: 'reps', value: '12 reps'),
        ExerciseModel(
            name: 'Clean Press',
            image: 'Clean_Press.gif',
            type: 'reps',
            value: '12 reps'),
      ],
    ),
    'Monday': WorkoutModel(
      title: 'Leg Day',
      duration: '45 mins',
      target: 'Legs + Glutes',
      image: 'Leg.jpg',
      exercises: [
        ExerciseModel(
            name: 'Leg Press',
            image: 'Leg_Press.gif',
            type: 'reps',
            value: '15 reps'),
        ExerciseModel(
            name: 'Squats',
            image: 'Squats.gif',
            type: 'reps',
            value: '12 reps'),
        ExerciseModel(
            name: 'Romanian Deadlift',
            image: 'Romanian_Deadlift.gif',
            type: 'reps',
            value: '10 reps'),
      ],
    ),
    'Tuesday': WorkoutModel(
      title: 'Shoulders + Core',
      duration: '40 mins',
      target: 'Core + Upper Body',
      image: 'Shoulder.jpg',
      exercises: [
        ExerciseModel(
            name: 'Lateral Raise',
            image: 'Lateral_Raise.gif',
            type: 'reps',
            value: '15 reps'),
        ExerciseModel(
            name: 'Overhead Press',
            image: 'overhead.gif',
            type: 'reps',
            value: '12 reps'),
        ExerciseModel(
            name: 'Plank Hold',
            image: 'Plank_Hold.gif',
            type: 'time',
            value: '1 min'),
      ],
    ),
    'Wednesday': WorkoutModel(
      title: 'Full Body Strength',
      duration: '30 mins',
      target: 'Fat Burn',
      image: 'Full_Body_Strength.jpg',
      exercises: [
        ExerciseModel(
            name: 'Pull Ups',
            image: 'Pull_Ups.gif',
            type: 'reps',
            value: '10 reps'),
        ExerciseModel(
            name: 'Kettlebell Swing',
            image: 'Kettlebell_Swing.gif',
            type: 'reps',
            value: '15 reps'),
        ExerciseModel(
            name: 'Snatch',
            image: 'Snatch.gif',
            type: 'reps',
            value: '10 reps'),
      ],
    ),
  };

  final Map<String, WorkoutModel> weightLossSchedule = {
    'Saturday': WorkoutModel(
      title: 'Fat Burn Blast',
      duration: '30 mins',
      target: 'Fat Burn',
      image: 'hiit.jpg',
      exercises: [
        ExerciseModel(
            name: 'Jumping Jacks',
            image: 'Jumping_jack.gif',
            type: 'time',
            value: '1 min'),
        ExerciseModel(
            name: 'Burpees',
            image: 'Burpees.gif',
            type: 'reps',
            value: '12 reps'),
        ExerciseModel(
            name: 'High Knees',
            image: 'High_Knees.gif',
            type: 'time',
            value: '1 min'),
      ],
    ),
    'Sunday': WorkoutModel(
      title: 'Upper Body Shred',
      duration: '35 mins',
      target: 'Upper Body',
      image: 'Upper_Body_Fat_Burn.jpg',
      exercises: [
        ExerciseModel(
            name: 'Pushups',
            image: 'Pushups.gif',
            type: 'reps',
            value: '15 reps'),
        ExerciseModel(
            name: 'Dumbbell Front Raise',
            image: 'Dumbbell_Front_Raise.gif',
            type: 'reps',
            value: '12 reps'),
        ExerciseModel(
            name: 'Resistance Band Curls',
            image: 'Resistance_Band_Curls.gif',
            type: 'reps',
            value: '12 reps'),
      ],
    ),
    'Monday': WorkoutModel(
      title: 'Lower Body Sculpt',
      duration: '40 mins',
      target: 'Lower Body',
      image: 'Lower_Body_Sculpt.jpg',
      exercises: [
        ExerciseModel(
            name: 'Bodyweight Squats',
            image: 'Bodyweight_Squats.gif',
            type: 'reps',
            value: '15 reps'),
        ExerciseModel(
            name: 'Walking Lunges',
            image: 'Walking_Lunges.webp',
            type: 'reps',
            value: '12 reps'),
        ExerciseModel(
            name: 'Calf Jumps',
            image: 'Calf_Jumps.gif',
            type: 'reps',
            value: '20 reps'),
      ],
    ),
    'Tuesday': WorkoutModel(
      title: 'Core & Cardio',
      duration: '30 mins',
      target: 'Core',
      image: 'Core.webp',
      exercises: [
        ExerciseModel(
            name: 'Bicycle Crunch',
            image: 'Bicycle_Crunch.gif',
            type: 'reps',
            value: '20 reps'),
        ExerciseModel(
            name: 'Russian Twists',
            image: 'Russian_Twists.gif',
            type: 'reps',
            value: '20 reps'),
        ExerciseModel(
            name: 'Treadmill Walk',
            image: 'Treadmill.gif',
            type: 'time',
            value: '10 mins'),
      ],
    ),
    'Wednesday': WorkoutModel(
      title: 'Total Body Burn',
      duration: '35 mins',
      target: 'Full Body',
      image: 'Cardio.jpg',
      exercises: [
        ExerciseModel(
            name: 'Shoulder Taps',
            image: 'Shoulders.gif',
            type: 'reps',
            value: '15 reps'),
        ExerciseModel(
            name: 'Core Hold',
            image: 'Core.gif',
            type: 'time',
            value: '45 sec'),
        ExerciseModel(
            name: 'HIIT Run', image: 'HIIT.gif', type: 'time', value: '5 mins'),
      ],
    ),
  };

  @override
  Widget build(BuildContext context) {
    final schedule =
        goal == 'Weight Loss' ? weightLossSchedule : muscleGainSchedule;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          'Weekly Workout Plan',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF4B0082),
        centerTitle: true,
      ),
      body: ListView(
        children: schedule.entries.map((entry) {
          final day = entry.key;
          final workout = entry.value;
          return WorkoutCard(
            day: day,
            workout: workout,
            onTap: () => Get.to(
                () => WorkoutDetailView(
                      day: day,
                    ),
                arguments: workout),
          );
        }).toList(),
      ),
    );
  }
}
