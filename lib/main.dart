import 'package:fitness_app/routes/app_pages.dart';
import 'package:fitness_app/routes/app_routes.dart';
import 'package:fitness_app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FitnessApp());
}

class FitnessApp extends StatelessWidget {
  const FitnessApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Fitness Cyber Blue',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark, // Default Dark Mode (Cyber Blue)
      initialRoute: AppRoutes.home,
      getPages: AppPages.pages,
    );
  }
}
