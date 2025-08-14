import 'package:fitness_nutrision_app/controllers/diet_controller.dart';
import 'package:fitness_nutrision_app/views/dashboard/daily_diet_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';

class AppColors {
  static const Color primaryColor = Color(0xFF4CAF50); // example green
  static const Color cardColor = Color(0xFFF5F5F5);
}

class WeeklyDietPlanView extends StatefulWidget {
  final String goal;

  WeeklyDietPlanView({super.key, required this.goal});

  @override
  State<WeeklyDietPlanView> createState() => _WeeklyDietPlanViewState();
}

class _WeeklyDietPlanViewState extends State<WeeklyDietPlanView> {
  final List<String> days = [
    'Saturday',
    'Sunday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday'
  ];

  @override
  void initState() {
    super.initState();
    Get.find<DietController>()
        .loadUserDietPlan(); // ✅ this auto-loads goal from Firestore
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Positioned.fill(
          //   child: Image.asset(
          //     'lib/assets/meals/background.jpg',
          //     fit: BoxFit.cover,
          //   ),
          // ),
          Column(
            children: [
              AppBar(
                automaticallyImplyLeading: false,
                title: const Text(
                  'Weekly Diet Plan',
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 30),
                ),
                centerTitle: true,
                backgroundColor: AppColors.primaryColor.withOpacity(0.9),
                elevation: 0,
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: days.length,
                  itemBuilder: (context, index) {
                    return InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DailyDietView(
                                day: days[index], goal: widget.goal),
                          ),
                        );
                      },
                      child: Card(
                        // color: Colors.white,
                        margin: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          children: [
                            Ink.image(
                              image: const AssetImage(
                                  'lib/assets/meals/backgr.jpg'),
                              fit: BoxFit.cover,
                              height: 120,
                            ),
                            Container(
                              height: 120,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.black.withOpacity(0.6),
                                    Colors.transparent
                                  ],
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 12,
                              left: 12,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    days[index],
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    '3 meals  ${widget.goal}',
                                    style:
                                        const TextStyle(color: Colors.white70),
                                  ),
                                ],
                              ),
                            )
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
}
