import 'package:fitness_nutrision_app/views/setup/plan_checker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DiseaseCheckScreen extends StatefulWidget {
  @override
  _DiseaseCheckScreenState createState() => _DiseaseCheckScreenState();
}

class _DiseaseCheckScreenState extends State<DiseaseCheckScreen> {
  final List<String> diseaseOptions = [
    'None',
    'Diabetes',
    'Hypertension',
    'Heart Disease',
    'Other',
  ];

  String? selectedDisease;

  @override
  void initState() {
    super.initState();
    selectedDisease = diseaseOptions[0];
  }

  void _onContinue() {
    if (selectedDisease == 'None') {
      // Only allow navigation if "None" is selected
      Get.to(() => PlanSelectionScreen());
    } else {
      // Show error message instead of allowing continue
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Sorry, users with "$selectedDisease" cannot continue without medical approval.',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Health Screening',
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
              'Do you have any of the following sensitive diseases?',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            DropdownButtonFormField<String>(
              value: selectedDisease,
              decoration: InputDecoration(
                labelText: 'Select Disease',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.white,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
              items: diseaseOptions
                  .map((disease) =>
                      DropdownMenuItem(value: disease, child: Text(disease)))
                  .toList(),
              onChanged: (val) {
                setState(() {
                  selectedDisease = val;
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
