import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fitness_nutrision_app/routes/app_routes.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:flutter/material.dart';

class AuthController extends GetxController {
  static AuthController get to => Get.find();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Store fetched profile data
  var userData = {}.obs;

  /// Register a new user
  Future<void> register(String email, String password, String name) async {
    try {
      print('🔍 Checking if name already exists...');
      final nameExists = await _firestore
          .collection('users')
          .where('name', isEqualTo: name)
          .get();

      if (nameExists.docs.isNotEmpty) {
        Get.snackbar(
            'Name Already Taken', 'This full name is already registered.');
        return;
      }

      print('✅ Creating Firebase Auth user...');
      final userCred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final uid = userCred.user?.uid;
      if (uid == null) {
        print('❌ Firebase user UID is null');
        return;
      }

      print('✅ Storing user data in Firestore...');
      await _firestore.collection('users').doc(userCred.user!.uid).set({
        'email': email,
        'name': name,
        'createdAt': Timestamp.now(),
        'profileCompleted': false, // Mark profile as incomplete
      });

      print('✅ Registration successful');
      Get.offAllNamed(AppRoutes.CheckDisease);
    } on FirebaseAuthException catch (e) {
      print('❌ FirebaseAuthException: ${e.code} - ${e.message}');
      if (e.code == 'email-already-in-use') {
        Get.snackbar(
            'Email Already Registered', 'Please use a different email.');
      } else {
        Get.snackbar('Registration Error', e.message ?? 'Firebase Auth error');
      }
    } catch (e) {
      print('❌ Unexpected error during Firestore set: $e');
      Get.snackbar('Error', 'Something went wrong during registration.\n$e');
    }
  }

  /// Login existing user
  Future<void> login(String email, String password) async {
    try {
      // Attempt to sign in with email and password
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Check if login was successful
      if (userCredential.user != null) {
        // Proceed to fetch user profile after login
        await fetchUserProfile();
        Get.offAllNamed(
            AppRoutes.HOME); // Redirect to home screen after successful login
      } else {
        // Show error if userCredential is null for some reason
        Get.snackbar(
          'Login Error',
          'Something went wrong during login.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red.shade100,
          colorText: Colors.black,
          margin: const EdgeInsets.all(12),
          borderRadius: 12,
        );
      }
    } on FirebaseAuthException catch (e) {
      // Handle Firebase authentication specific errors
      String message = 'Login failed';
      if (e.code == 'user-not-found') {
        message = 'No account found for this email.';
      } else if (e.code == 'wrong-password') {
        message = 'Incorrect password.';
      } else if (e.code == 'too-many-requests') {
        message = 'Too many attempts. Try again later.';
      }
      Get.snackbar(
        'Login Error',
        message,
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.black,
        margin: const EdgeInsets.all(12),
        borderRadius: 12,
      );
    } catch (e) {
      // General catch for unexpected errors
      print(
          'Unexpected error during login: $e'); // Log the full error for debugging
      Get.snackbar(
        'Error',
        'Something went wrong while logging in.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.black,
        margin: const EdgeInsets.all(12),
        borderRadius: 12,
      );
    }
  }

  /// Logout
  Future<void> logout() async {
    await _auth.signOut();
    Get.offAllNamed(AppRoutes.LOGIN);
  }

  /// Get current user ID
  String? get userId => _auth.currentUser?.uid;

  /// Get current user email
  String? get userEmail => _auth.currentUser?.email;

  /// Firestore reference
  FirebaseFirestore get firestore => _firestore;

  /// Fetch profile from Firestore
  Future<void> fetchUserProfile() async {
    final uid = userId;
    if (uid == null) {
      print("❌ fetchUserProfile: No UID found");
      return;
    }

    try {
      final doc = await _firestore.collection('users').doc(uid).get();

      if (doc.exists) {
        // Fetch user data as a map (Map<String, dynamic>)
        final userDataMap = doc.data(); // This should be Map<String, dynamic>

        if (userDataMap != null) {
          // Directly store the document data in userData (no casting needed)
          userData.value =
              userDataMap; // This is a map, no need for PigeonUserDetails

          print("✅ Profile fetched: ${userData.value}");
        } else {
          print("❌ No data found for the user.");
          Get.snackbar("No Profile Found", "No user data found in Firestore.");
        }
      } else {
        print("❌ User document not found for UID: $uid");
        Get.snackbar("No Profile Found", "No user data found in Firestore.");
      }
    } catch (e) {
      print("❌ Firestore fetch error: $e");
      Get.snackbar(
        'Error',
        'Failed to fetch profile data.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.black,
        margin: const EdgeInsets.all(12),
        borderRadius: 12,
      );
    }
  }

  /// Update user profile
  Future<void> updateProfile(Map<String, dynamic> updatedData) async {
    try {
      await _firestore.collection('users').doc(userId).update(updatedData);
      await fetchUserProfile();
      Get.snackbar(
        'Success',
        'Profile updated successfully.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green.shade100,
        colorText: Colors.black,
        margin: const EdgeInsets.all(12),
        borderRadius: 12,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update profile: $e',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.black,
        margin: const EdgeInsets.all(12),
        borderRadius: 12,
      );
    }
  }
}
