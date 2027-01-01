import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app_routes.dart';

// Aa file ma darek route sathe kai screen khulse e link karel che
class AppPages {
  static final pages = [
    GetPage(
      name: AppRoutes.home,
      page: () =>
          const Scaffold(body: Center(child: Text('Home Dashboard Screen'))),
    ),
    GetPage(
      name: AppRoutes.workouts,
      page: () => const Scaffold(
        body: Center(child: Text('Workouts & Run Tracker Screen')),
      ),
    ),
    GetPage(
      name: AppRoutes.progress,
      page: () => const Scaffold(
        body: Center(child: Text('Progress & Analytics Screen')),
      ),
    ),
    GetPage(
      name: AppRoutes.profile,
      page: () => const Scaffold(
        body: Center(child: Text('Profile & Settings Screen')),
      ),
    ),
  ];
}
