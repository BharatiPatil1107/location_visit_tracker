import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:location_visit_tracker/services/storage_service.dart';
import 'package:location_visit_tracker/controllers/auth_controller.dart';
import 'package:location_visit_tracker/controllers/dashboard_controller.dart';
import 'package:location_visit_tracker/controllers/location_tracker_controller.dart';
import 'package:location_visit_tracker/controllers/history_controller.dart';
import 'package:location_visit_tracker/controllers/summary_controller.dart';
import 'package:location_visit_tracker/controllers/profile_controller.dart';
import 'package:location_visit_tracker/views/screens/splash_screen.dart';
import 'package:location_visit_tracker/views/screens/login_screen.dart';
import 'package:location_visit_tracker/views/screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize storage service
  await StorageService().init();

  // Initialize controllers
  Get.put(AuthController());
  Get.put(DashboardController());
  Get.put(LocationTrackerController());
  Get.put(HistoryController());
  Get.put(SummaryController());
  Get.put(ProfileController());

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Location Visit Tracker',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
        appBarTheme: AppBarTheme(
          elevation: 0,
          backgroundColor: Colors.blue.shade900,
          foregroundColor: Colors.white,
        ),
      ),
      home: const SplashScreen(),
      getPages: [
        GetPage(name: '/splash', page: () => const SplashScreen()),
        GetPage(
          name: '/login',
          page: () => const LoginScreen(),
          transition: Transition.fadeIn,
        ),
        GetPage(
          name: '/dashboard',
          page: () => const HomeScreen(),
          transition: Transition.fadeIn,
        ),
      ],
      debugShowCheckedModeBanner: false,
    );
  }
}
