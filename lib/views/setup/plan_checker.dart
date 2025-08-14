import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'user_setup_view.dart';

class PlanSelectionScreen extends StatefulWidget {
  @override
  _PlanSelectionScreenState createState() => _PlanSelectionScreenState();
}

class _PlanSelectionScreenState extends State<PlanSelectionScreen> {
  final List<String> planOptions = [
    'Diet Only',
    'Workout Only',
    'Both Diet and Workout'
  ];

  String? selectedPlan;

  @override
  void initState() {
    super.initState();
    selectedPlan = planOptions[2]; // default to "Both Diet and Workout"
  }

  void _onContinue() {
    if (selectedPlan == null) return;

    if (selectedPlan == 'Both Diet and Workout') {
      Get.to(() => UserSetupView());
    } else if (selectedPlan == 'Diet Only') {
      _showPlanWarning(
        'Diet Only',
        '⚠ This app does not support diet-only plans.\n\nWe believe combining both diet and workout will give you the best results and a healthier lifestyle.',
      );
    } else if (selectedPlan == 'Workout Only') {
      _showPlanWarning(
        'Workout Only',
        '⚠ This app does not support workout-only plans.\n\nWe believe combining both workout and diet will give you the best results and keep you on track.',
      );
    }
  }

  void _showPlanWarning(String planType, String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.info, color: Colors.orange, size: 28),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Plan Restriction',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                message,
                style: TextStyle(fontSize: 16, color: Colors.black87),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 16),
            Icon(Icons.fitness_center, color: Color(0xFF4B0082), size: 40),
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF4B0082),
              padding: EdgeInsets.symmetric(horizontal: 30, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'OK, Got it',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Plan Selection',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: Color(0xFF4B0082),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Text(
              'Which type of plan do you need?',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            DropdownButtonFormField<String>(
              value: selectedPlan,
              decoration: InputDecoration(
                labelText: 'Select Plan',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.white,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
              items: planOptions
                  .map((plan) =>
                      DropdownMenuItem(value: plan, child: Text(plan)))
                  .toList(),
              onChanged: (val) {
                setState(() {
                  selectedPlan = val;
                });
              },
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: _onContinue,
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF4B0082),
                padding: EdgeInsets.symmetric(vertical: 16, horizontal: 40),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                'Continue',
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
