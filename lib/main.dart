

import 'package:firebase_core/firebase_core.dart';
import 'package:fitness_nutrision_app/controllers/auth_controller.dart';
import 'package:fitness_nutrision_app/controllers/diet_controller.dart';
import 'package:fitness_nutrision_app/controllers/progress_controller.dart';
import 'package:fitness_nutrision_app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  Get.put(AuthController());
  Get.put(DietController());
  Get.put(ProgressController());

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'FitNutri',
      theme: ThemeData(
        primaryColor: const Color(0xFF4B0082),
        scaffoldBackgroundColor: const Color(0xFFF9F9F9),
      ),
      initialRoute: '/',
      getPages: AppPages.routes,
      debugShowCheckedModeBanner: false,
    );
  }
}
