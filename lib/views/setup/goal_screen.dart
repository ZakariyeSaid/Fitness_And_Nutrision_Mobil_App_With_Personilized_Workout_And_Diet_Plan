import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fitness_nutrision_app/controllers/auth_controller.dart';
import 'package:fitness_nutrision_app/routes/app_routes.dart';
import 'package:fitness_nutrision_app/views/setup/user_setup_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';

class GoalScreen extends StatefulWidget {
  final String age;
  final String height;
  final String weight;
  final String gender;

  GoalScreen({
    Key? key,
    required this.age,
    required this.height,
    required this.weight,
    required this.gender,
  }) : super(key: key);

  @override
  State<GoalScreen> createState() => _GoalScreenState();
}

class _GoalScreenState extends State<GoalScreen> {
  final goalOptions = ['Muscle Gain', 'Weight Loss'];
  final RxString selectedGoal = 'Muscle Gain'.obs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose Your Goal', style: TextStyle(color: Colors.white),),
        centerTitle: true,
        backgroundColor: const Color(0xFF4B0082),
        leading: Row(
          children: [
            IconButton(
                onPressed: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => UserSetupView(),
                      ));
                },
                icon: Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                ))
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Obx(() {
              return Image.asset(
                selectedGoal.value == 'Muscle Gain'
                    ? 'lib/assets/goal/muscle_gain.jpg'
                    : 'lib/assets/goal/fat_burn.jpg',
                height: 200,
                fit: BoxFit.cover,
              );
            }),
            const SizedBox(height: 30),
            Text(
              'Select your fitness goal',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            _dropdownField('Fitness Goal', goalOptions, selectedGoal),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveProfile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4B0082),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Save & Continue',
                    style: TextStyle(fontSize: 18, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dropdownField(String label, List<String> items, RxString selected) {
    return Obx(() => DropdownButtonFormField<String>(
          value: selected.value,
          decoration: InputDecoration(
            labelText: label,
            filled: true,
            fillColor: Colors.white,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          items: items
              .map((item) => DropdownMenuItem(value: item, child: Text(item)))
              .toList(),
          onChanged: (val) => selected.value = val!,
        ));
  }

  void _saveProfile() async {
    final uid = AuthController.to.userId;
    if (uid == null) return;

    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'age': int.parse(widget.age),
        'height': double.parse(widget.height),
        'weight': double.parse(widget.weight),
        'gender': widget.gender,
        'goal': selectedGoal.value,
      });

      await AuthController.to.fetchUserProfile(); // refresh local cache

      Get.offAllNamed(AppRoutes.HOME);
    } catch (e) {
      Get.snackbar('Error', 'Failed to save profile. Try again.',
          snackPosition: SnackPosition.BOTTOM);
    }
  }
}
