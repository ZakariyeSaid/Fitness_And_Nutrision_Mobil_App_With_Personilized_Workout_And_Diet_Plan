import 'package:fitness_nutrision_app/controllers/auth_controller.dart';
import 'package:fitness_nutrision_app/views/dashboard/profile_view.dart';
import 'package:fitness_nutrision_app/views/dashboard/progress_view.dart';
import 'package:fitness_nutrision_app/views/dashboard/weekly_diet_plan_view.dart';
import 'package:fitness_nutrision_app/views/dashboard/weekly_workout_schedule_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomeView extends StatefulWidget {
  @override
  _HomeViewState createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    // Fetch user profile on home screen init
    AuthController.to.fetchUserProfile();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // Reactively watch user's goal
      final userGoal = AuthController.to.userData['goal'] ?? 'Muscle Gain';

      final screens = [
        WeeklyWorkoutScheduleView(goal: userGoal),
        WeeklyDietPlanView(goal: userGoal),
        WeeklyProgressView(),
        ProfileView(),
      ];

      return Scaffold(
        body: screens[_selectedIndex],
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _selectedIndex,
          selectedItemColor: const Color(0xFF4B0082),
          unselectedItemColor: Colors.grey,
          onTap: (index) => setState(() => _selectedIndex = index),
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_today),
              label: 'Weekly Plan',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.restaurant_menu),
              label: 'Diet',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.insights),
              label: 'Progress',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      );
    });
  }
}
