import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'goal_screen.dart';

class UserSetupView extends StatelessWidget {
  final _formKey = GlobalKey<FormState>();

  final ageController = TextEditingController();
  final heightController = TextEditingController();
  final weightController = TextEditingController();

  final genderOptions = ['Male', 'Female'];
  final RxString selectedGender = 'Male'.obs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          'Setup Profile',
          style: TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold, fontSize: 26),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF4B0082),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _numberField('Age', ageController, isDecimal: false),
              const SizedBox(height: 16),
              _floatingPointField('Height (m)', heightController),
              const SizedBox(height: 16),
              _numberField('Weight (kg)', weightController, isDecimal: true),
              const SizedBox(height: 16),
              _dropdownField('Gender', genderOptions, selectedGender),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    // Navigate to GoalScreen with all collected data
                    Get.to(() => GoalScreen(
                          age: ageController.text.trim(),
                          height: heightController.text.trim(),
                          weight: weightController.text.trim(),
                          gender: selectedGender.value,
                        ));
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4B0082),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text(
                  'Continue',
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _numberField(String label, TextEditingController controller,
      {required bool isDecimal}) {
    return TextFormField(
      controller: controller,
      keyboardType:
          TextInputType.numberWithOptions(decimal: isDecimal, signed: false),
      decoration: _inputDecoration(label),
      validator: (value) {
        if (value == null || value.trim().isEmpty) return '$label is required';

        final pattern = isDecimal ? r'^\d+(\.\d+)?$' : r'^\d+$';
        if (!RegExp(pattern).hasMatch(value.trim())) {
          return isDecimal
              ? 'Enter a valid number (e.g. 65.5)'
              : 'Enter a valid whole number';
        }
        return null;
      },
    );
  }

  Widget _floatingPointField(String label, TextEditingController controller) {
    return TextFormField(
      controller: controller,
      keyboardType:
          const TextInputType.numberWithOptions(decimal: true, signed: false),
      decoration: _inputDecoration(label),
      validator: (value) {
        if (value == null || value.trim().isEmpty) return '$label is required';

        final regex = RegExp(r'^\d+\.\d+$');
        if (!regex.hasMatch(value.trim()))
          return 'Enter a valid height (e.g. 1.78)';
        return null;
      },
    );
  }

  Widget _dropdownField(String label, List<String> items, RxString selected) {
    return Obx(() => DropdownButtonFormField<String>(
          value: selected.value,
          decoration: _inputDecoration(label),
          items: items
              .map((item) => DropdownMenuItem(value: item, child: Text(item)))
              .toList(),
          onChanged: (val) => selected.value = val!,
        ));
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}
