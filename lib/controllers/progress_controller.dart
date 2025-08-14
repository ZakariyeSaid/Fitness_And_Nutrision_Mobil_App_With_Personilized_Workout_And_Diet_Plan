import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:flutter/material.dart';

class ProgressController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final RxList<Map<String, dynamic>> progressList =
      <Map<String, dynamic>>[].obs;

  final List<String> days = [
    'Saturday',
    'Sunday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday'
  ];

  String get userId => _auth.currentUser?.uid ?? '';

  String get currentWeekId {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday % 7));
    return 'week_${startOfWeek.year}_${startOfWeek.month}_${startOfWeek.day}';
  }

  Future<String> _getCurrentGoal() async {
    final userDoc = await _firestore.collection('users').doc(userId).get();
    return userDoc.data()?['goal'] ?? 'Weight Loss';
  }

  Future<bool> hasCompletedCurrentWeek() async {
    final currentGoal = await _getCurrentGoal();
    final weekDoc = _firestore
        .collection('diet_progress')
        .doc(userId)
        .collection('goals')
        .doc(currentGoal)
        .collection('weeks')
        .doc(currentWeekId);

    final doc = await weekDoc.get();
    return doc.data()?['completed'] == true;
  }

  Future<void> markWeekAsCompleted() async {
    final currentGoal = await _getCurrentGoal();
    final weekDoc = _firestore
        .collection('diet_progress')
        .doc(userId)
        .collection('goals')
        .doc(currentGoal)
        .collection('weeks')
        .doc(currentWeekId);

    await weekDoc.set({
      'completed': true,
      'completedAt': FieldValue.serverTimestamp(),
      'goal': currentGoal,
    }, SetOptions(merge: true));
  }

  Future<void> clearCurrentWeekProgress() async {
    final currentGoal = await _getCurrentGoal();
    final weekDocRef = _firestore
        .collection('diet_progress')
        .doc(userId)
        .collection('goals')
        .doc(currentGoal)
        .collection('weeks')
        .doc(currentWeekId);

    // Get all day documents in this week
    final daysCollection = await weekDocRef.collection('days').get();

    // Delete each day document
    final batch = _firestore.batch();
    for (final doc in daysCollection.docs) {
      batch.delete(doc.reference);
    }

    // Remove the week completion marker
    batch.update(weekDocRef,
        {'completed': FieldValue.delete(), 'completedAt': FieldValue.delete()});

    await batch.commit();
  }

  Future<void> startNewWeek() async {
    await clearCurrentWeekProgress();
    await fetchWeeklyProgress();
  }

  Future<bool> checkIfWeekCompleted() async {
    final summary = getReportSummary();
    final totalDays = summary['total'] ?? 0;
    final completedDays = (summary['both'] ?? 0) +
        (summary['onlyDiet'] ?? 0) +
        (summary['onlyWorkout'] ?? 0);

    return completedDays >= totalDays;
  }

  Future<void> fetchWeeklyProgress() async {
    final List<Map<String, dynamic>> newProgress = [];
    final currentGoal = await _getCurrentGoal();

    for (final day in days) {
      final docRef = _firestore
          .collection('diet_progress')
          .doc(userId)
          .collection('goals')
          .doc(currentGoal)
          .collection('weeks')
          .doc(currentWeekId)
          .collection('days')
          .doc(day);

      final docSnapshot = await docRef.get();
      final data = docSnapshot.data() ?? {};

      final bool workout = data['workoutCompleted'] == true;
      final bool diet = data.containsKey('Breakfast') ||
          data.containsKey('Lunch') ||
          data.containsKey('Dinner');

      newProgress.add({
        'day': day,
        'diet': diet,
        'workout': workout,
        'goal': currentGoal,
      });
    }

    progressList.value = newProgress;
  }

  Map<String, dynamic> getReportSummary({
    List<String>? filteredDays,
    String? goal,
  }) {
    final List<String> usedDays = filteredDays ?? days;

    final filtered = goal != null
        ? progressList.where((e) => e['goal'] == goal).toList()
        : progressList;

    final int totalDays = usedDays.length;
    final int completedBoth = filtered
        .where((e) => usedDays.contains(e['day']) && e['diet'] && e['workout'])
        .length;
    final int completedDiet = filtered
        .where((e) => usedDays.contains(e['day']) && e['diet'] && !e['workout'])
        .length;
    final int completedWorkout = filtered
        .where((e) => usedDays.contains(e['day']) && !e['diet'] && e['workout'])
        .length;
    final int doneAny = completedBoth + completedDiet + completedWorkout;
    final int none = totalDays - doneAny;

    final double percent = totalDays == 0 ? 0 : (doneAny / totalDays) * 100;

    return {
      'total': totalDays,
      'both': completedBoth,
      'onlyDiet': completedDiet,
      'onlyWorkout': completedWorkout,
      'none': none,
      'percent': percent.toStringAsFixed(0),
    };
  }

  List<String> generateDetailedReport({
    List<String>? includeDays,
    String? goal,
  }) {
    final List<String> usedDays = includeDays ?? days;

    return usedDays.map((day) {
      final dayData = progressList.firstWhereOrNull(
          (e) => e['day'] == day && (goal == null || e['goal'] == goal));
      if (dayData == null) return '❌ $day - No progress';
      if (dayData['diet'] && dayData['workout'])
        return '✅ $day - Diet and Workout done';
      if (dayData['diet']) return '🟡 $day - Diet only';
      if (dayData['workout']) return '🟠 $day - Workout only';
      return '❌ $day - No progress';
    }).toList();
  }
}
