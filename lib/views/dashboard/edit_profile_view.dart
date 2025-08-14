import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fitness_nutrision_app/controllers/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class EditProfileView extends StatefulWidget {
  @override
  State<EditProfileView> createState() => _EditProfileViewState();
}

class _EditProfileViewState extends State<EditProfileView> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final ageController = TextEditingController();
  final heightController = TextEditingController();
  String selectedGender = 'Male';
  String selectedGoal = 'Muscle Gain';

  @override
  void initState() {
    super.initState();
    final user = AuthController.to.userData;
    nameController.text = user['name'] ?? '';
    ageController.text = user['age']?.toString() ?? '';
    heightController.text = user['height']?.toString() ?? '';
    selectedGender = user['gender'] ?? 'Male';
    selectedGoal = user['goal'] ?? 'Muscle Gain';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        backgroundColor: const Color(0xFF4B0082),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _textField('Full Name', nameController, (v) {
                if (v == null || v.trim().isEmpty) return 'Name required';
                if (!RegExp(r'^[a-zA-Z ]+$').hasMatch(v)) {
                  return 'Only letters and spaces';
                }
                return null;
              }),
              const SizedBox(height: 16),
              _numberField('Age', ageController),
              const SizedBox(height: 16),
              _decimalHeightField('Height (m)', heightController),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedGender,
                decoration: _inputDecoration('Gender'),
                items: ['Male', 'Female']
                    .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                    .toList(),
                onChanged: (val) => setState(() => selectedGender = val!),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedGoal,
                decoration: _inputDecoration('Fitness Goal'),
                items: ['Muscle Gain', 'Weight Loss']
                    .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                    .toList(),
                onChanged: (val) => setState(() => selectedGoal = val!),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _saveProfile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4B0082),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Save Changes'),
              )
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label) => InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      );

  Widget _textField(String label, TextEditingController controller,
      String? Function(String?) validator) {
    return TextFormField(
      controller: controller,
      decoration: _inputDecoration(label),
      validator: validator,
    );
  }

  Widget _numberField(String label, TextEditingController controller) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: _inputDecoration(label),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return '$label is required';
        } else if (!RegExp(r'^[0-9]+$').hasMatch(value.trim())) {
          return '$label must be a whole number';
        }
        return null;
      },
    );
  }

  Widget _decimalHeightField(String label, TextEditingController controller) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: _inputDecoration(label),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return '$label is required';
        }
        final regex = RegExp(r'^\d+\.\d+$');
        if (!regex.hasMatch(value.trim())) {
          return 'Enter valid height like 1.78';
        }
        return null;
      },
    );
  }

  void _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final uid = AuthController.to.userId;
    if (uid == null) return;

    await FirebaseFirestore.instance.collection('users').doc(uid).update({
      'name': nameController.text.trim(),
      'age': int.parse(ageController.text.trim()),
      'height': double.parse(heightController.text.trim()),
      'gender': selectedGender,
      'goal': selectedGoal,
    });

    await AuthController.to.fetchUserProfile(); // refresh local data
    Get.back();
    Get.snackbar('Success', 'Profile updated successfully',
        snackPosition: SnackPosition.BOTTOM);
  }
}
