
import 'package:fitness_nutrision_app/routes/app_routes.dart';
import 'package:fitness_nutrision_app/views/auth/login_view.dart';
import 'package:fitness_nutrision_app/views/auth/register_view.dart';
import 'package:fitness_nutrision_app/views/dashboard/edit_profile_view.dart';
import 'package:fitness_nutrision_app/views/dashboard/home_view.dart';
import 'package:fitness_nutrision_app/views/setup/check_disease.dart';
import 'package:fitness_nutrision_app/views/setup/user_setup_view.dart';
import 'package:fitness_nutrision_app/views/splash/splash_view.dart';
import 'package:get/get_navigation/src/routes/get_route.dart';

class AppPages {
  static final routes = [
    GetPage(name: AppRoutes.SPLASH, page: () => SplashView()),
    GetPage(name: AppRoutes.LOGIN, page: () => LoginView()),
    GetPage(name: AppRoutes.REGISTER, page: () => RegisterView()),
    GetPage(name: AppRoutes.USER_SETUP, page: () => UserSetupView()),
    GetPage(name: AppRoutes.HOME, page: () => HomeView()),
   GetPage(name: AppRoutes.CheckDisease, page: () =>  DiseaseCheckScreen()),
    GetPage(name: '/edit-profile', page: () => EditProfileView()),
  ];
}
