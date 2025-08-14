import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fitness_nutrision_app/models/workout_model.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';

class WorkoutLogController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> logWorkoutCompletion(WorkoutModel workout) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    final log = {
      'userId': uid,
      'workoutTitle': workout.title,
      'timestamp': Timestamp.now(),
      'duration': workout.duration,
      'target': workout.target,
      'exercises': workout.exercises
          .map((e) => {
                'name': e.name,
                'type': e.type,
                'value': e.value,
              })
          .toList(),
    };

    await _firestore.collection('workout_logs').add(log);
  }

  Future<List<Map<String, dynamic>>> fetchCompletedWorkouts() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return [];

    final snapshot = await _firestore
        .collection('workout_logs')
        .where('userId', isEqualTo: uid)
        .orderBy('timestamp', descending: true)
        .get();

    return snapshot.docs.map((doc) => doc.data()).toList();
  }
}
