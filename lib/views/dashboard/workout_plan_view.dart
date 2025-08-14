import 'package:fitness_nutrision_app/controllers/auth_controller.dart';
import 'package:fitness_nutrision_app/controllers/wokrout_controller.dart';
import 'package:fitness_nutrision_app/views/dashboard/workout_detail_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';

class WorkoutPlanView extends StatelessWidget {
  final controller = Get.put(WorkoutController());

  @override
  Widget build(BuildContext context) {
    final userGoal = AuthController.to.userData['goal'] ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout Plans'),
        backgroundColor: const Color(0xFF4B0082),
        centerTitle: true,
      ),
      body: Obx(() {
        final filteredWorkouts = controller.workouts.where((w) {
          if (userGoal == 'Muscle Gain') {
            return w.target.contains('Muscle') ||
                w.target.contains('Upper') ||
                w.target.contains('Legs');
          } else if (userGoal == 'Weight Loss') {
            return w.target.contains('Fat') ||
                w.target.contains('Core') ||
                w.target.contains('Full');
          }
          return true;
        }).toList();

        if (filteredWorkouts.isEmpty) {
          return const Center(
              child: Text('No workout plans available for your goal.'));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: filteredWorkouts.length,
          itemBuilder: (context, index) {
            final workout = filteredWorkouts[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                leading: Container(
                  width: 50,
                  height: 50,
                  alignment: Alignment.center,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      'lib/assets/workouts/${workout.image}',
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                title: Text(workout.title,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text('${workout.duration} • ${workout.target}'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => Get.to(
                    () => WorkoutDetailView(
                          day: "",
                        ),
                    arguments: workout),
              ),
            );
          },
        );
      }),
    );
  }
}
