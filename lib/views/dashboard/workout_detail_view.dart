import 'dart:async';
import 'package:fitness_nutrision_app/controllers/auth_controller.dart';
import 'package:fitness_nutrision_app/controllers/diet_controller.dart';
import 'package:fitness_nutrision_app/models/workout_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class WorkoutDetailView extends StatefulWidget {
  final String day;
  WorkoutDetailView({super.key, required this.day});

  @override
  _WorkoutDetailViewState createState() => _WorkoutDetailViewState();
}

class _WorkoutDetailViewState extends State<WorkoutDetailView> {
  late WorkoutModel workout;
  final userId = AuthController.to.userId;
  late String today;
  Timer? _timer;
  int remainingSeconds = 0;
  bool workoutStarted = false;
  bool isPaused = false;
  bool allExercisesCompleted = false;
  int currentExerciseIndex = 0;
  bool workoutAlreadyCompleted = false;

  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    if (args is WorkoutModel) {
      workout = args;
    } else {
      throw Exception('WorkoutModel argument missing or invalid');
    }
    today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    remainingSeconds = 10;
    _checkWorkoutCompleted();
  }

  Future<void> _checkWorkoutCompleted() async {
    if (userId != null) {
      final now = DateTime.now();
      final weekId = 'week_${now.year}${now.month}${now.day - now.weekday % 7}';
      final docRef = FirebaseFirestore.instance
          .collection('diet_progress')
          .doc(userId)
          .collection('weeks')
          .doc(weekId)
          .collection('days')
          .doc(widget.day);

      final doc = await docRef.get();
      if (doc.exists && doc.data()?['workoutCompleted'] == true) {
        setState(() => workoutAlreadyCompleted = true);
      }
    }
  }

  String getSimulatedWeekId(DateTime now) {
    final int weekday = now.weekday;
    final daysToSubtract = (weekday == DateTime.saturday) ? 0 : (weekday % 7);
    final weekStart = now.subtract(Duration(days: daysToSubtract));
    return 'week_${weekStart.year}${weekStart.month}${weekStart.day}';
  }

  // Update the workout progress based on the selected goal
  Future<void> _logWorkout() async {
    if (userId != null) {
      // Get the DietController instance
      final dietController =
          Get.put(DietController()); // or Get.find() if already initialized

      final currentGoal = await _getCurrentGoal();
      final now = DateTime.now();
      final weekId = dietController.getWeekId(); // Changed to public method

      final docRef = FirebaseFirestore.instance
          .collection('diet_progress')
          .doc(userId)
          .collection('goals')
          .doc(currentGoal)
          .collection('weeks')
          .doc(weekId)
          .collection('days')
          .doc(widget.day);

      await docRef.set({'workoutCompleted': true}, SetOptions(merge: true));

      setState(() => workoutAlreadyCompleted = true);

      Get.snackbar('✅ Workout Logged',
          'Workout for ${widget.day} was saved and will show in Weekly Progress.');
    }
  }

  // Fetch the current goal
  Future<String> _getCurrentGoal() async {
    final userDoc =
        await FirebaseFirestore.instance.collection('users').doc(userId).get();
    return userDoc.data()?['goal'] ?? 'Weight Loss'; // Default goal if none set
  }

  void _startTimer() {
    setState(() => workoutStarted = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!isPaused) {
        setState(() {
          if (remainingSeconds > 0) {
            remainingSeconds--;
          } else {
            timer.cancel();
            _promptExerciseCompletionDialog();
          }
        });
      }
    });
  }

  void _promptExerciseCompletionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Exercise Completed'),
        content: const Text(
            'Would you like to move to the next exercise or go back?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              if (currentExerciseIndex > 0) {
                setState(() {
                  currentExerciseIndex--;
                  remainingSeconds = 10; // Reset the timer to the full duration
                  _startTimer(); // Restart the timer
                });
              } else {
                setState(() {
                  remainingSeconds = 10;
                  _startTimer(); // Restart the timer for the first exercise
                });
              }
            },
            child: const Text('Previous'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              if (currentExerciseIndex < workout.exercises.length - 1) {
                setState(() {
                  currentExerciseIndex++;
                  remainingSeconds = 10; // Reset the timer to the full duration
                  _startTimer(); // Restart the timer
                });
              } else {
                setState(() => allExercisesCompleted = true);
              }
            },
            child: const Text('Next'),
          ),
        ],
      ),
    );
  }

  void _pauseResumeTimer() {
    setState(() => isPaused = !isPaused);
  }

  Future<void> _undoWorkout() async {
    if (userId != null) {
      final currentGoal = await _getCurrentGoal(); // Fetch the current goal

      final now = DateTime.now();
      final weekId = 'week_${now.year}${now.month}${now.day - now.weekday % 7}';
      final docRef = FirebaseFirestore.instance
          .collection('diet_progress')
          .doc(userId)
          .collection('goals')
          .doc(currentGoal) // Use the current goal for workout progress
          .collection('weeks')
          .doc(weekId)
          .collection('days')
          .doc(widget.day);

      await docRef.update({'workoutCompleted': FieldValue.delete()});

      setState(() => workoutAlreadyCompleted = false);

      Get.snackbar('❌ Workout Undone',
          'Workout for ${widget.day} was removed from Weekly Progress.');
    }
  }

  String _formatTime(int seconds) {
    final min = seconds ~/ 60;
    final sec = seconds % 60;
    return '${min.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentExercise = workout.exercises[currentExerciseIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          workout.title,
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF4B0082),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              'lib/assets/workouts/${workout.image}',
              width: double.infinity,
              height: 200,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 16),
          Text('Duration: ${workout.duration}',
              style: const TextStyle(fontSize: 16)),
          Text('Target: ${workout.target}',
              style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 20),
          if (workoutAlreadyCompleted)
            Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.green),
                const SizedBox(width: 8),
                const Text(
                  'Workout Completed!',
                  style: TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                      fontSize: 16),
                ),
                const Spacer(),
                TextButton(
                  onPressed: _undoWorkout,
                  child: const Text('Undo'),
                )
              ],
            ),
          if (workoutStarted && !allExercisesCompleted) ...[
            Center(
              child: Column(
                children: [
                  const Text('Exercise in progress...',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  const SizedBox(height: 10),
                  Text(_formatTime(remainingSeconds),
                      style:
                          const TextStyle(fontSize: 32, color: Colors.green)),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: _pauseResumeTimer,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange),
                    child: Text(isPaused ? '▶ Resume' : '⏸ Pause'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text('Now Doing: ${currentExercise.name}',
                style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                    color: Colors.indigo)),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                'lib/assets/workouts/${currentExercise.image}',
                width: double.infinity,
                height: 250,
                fit: BoxFit.cover,
              ),
            ),
          ],
          if (!workoutStarted &&
              !allExercisesCompleted &&
              !workoutAlreadyCompleted)
            SizedBox(
              width: 130,
              child: ElevatedButton(
                onPressed: _startTimer,
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10))),
                child: const Text('Start Workout',
                    style: TextStyle(fontSize: 18, color: Colors.white)),
              ),
            ),
          if (allExercisesCompleted && !workoutAlreadyCompleted)
            SizedBox(
              width: 130,
              child: ElevatedButton(
                onPressed: _logWorkout,
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10))),
                child: const Text('✅ Mark as Done',
                    style: TextStyle(fontSize: 18, color: Colors.white)),
              ),
            ),
          const SizedBox(height: 30),
          const Text('Exercises',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          ...workout.exercises.asMap().entries.map((entry) {
            final index = entry.key;
            final ex = entry.value;
            return Card(
              color: index == currentExerciseIndex
                  ? Colors.indigo.withOpacity(0.1)
                  : null,
              child: ListTile(
                leading: Image.asset(
                  'lib/assets/workouts/${ex.image}',
                  width: 50,
                  height: 50,
                  fit: BoxFit.cover,
                ),
                title: Text(ex.name),
                subtitle:
                    Text('${ex.type == 'time' ? 'Time' : 'Reps'}: ${ex.value}'),
              ),
            );
          }).toList(),
        ]),
      ),
    );
  }
}
