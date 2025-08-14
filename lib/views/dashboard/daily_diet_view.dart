import 'package:fitness_nutrision_app/controllers/diet_controller.dart';
import 'package:fitness_nutrision_app/views/dashboard/diet_detail_view.dart';
import 'package:fitness_nutrision_app/views/dashboard/home_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';

class AppColors {
  static const Color primaryColor = Color(0xFF4CAF50);
  static const Color cardColor = Color(0xFFF5F5F5);
}

class DailyDietView extends StatelessWidget {
  final String day;
  final String goal;

  const DailyDietView({super.key, required this.day, required this.goal});

  @override
  Widget build(BuildContext context) {
    final DietController controller = Get.find<DietController>();
    final meals = ['Breakfast', 'Lunch', 'Dinner'];

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.primaryColor,
        title: Text(
          '$day  $goal',
          style: TextStyle(
              fontSize: 25, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        leading: Row(
          children: [
            IconButton(
                onPressed: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => HomeView(),
                      ));
                },
                icon: Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                ))
          ],
        ),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'lib/assets/meals/backgr.jpg',
              fit: BoxFit.cover,
            ),
          ),
          ListView.builder(
            itemCount: meals.length,
            itemBuilder: (context, index) {
              return Container(
                height: 120,
                child: Card(
                  margin: const EdgeInsets.all(10),
                  child: ListTile(
                    title: Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 30, horizontal: 20),
                      child: Text(
                        meals[index],
                        style: TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                    ),
                    trailing: const Icon(
                      Icons.fastfood,
                      color: Colors.green,
                      size: 35,
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MealDetailView(
                            mealType: meals[index],
                            day: day,
                            goal: controller.currentPlan?.goal ?? goal,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
