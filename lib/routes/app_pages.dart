import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../views/home_view.dart';
import 'app_routes.dart';

class AppPages {
  static final pages = [
    GetPage(name: AppRoutes.home, page: () => const HomeView()),
    GetPage(
      name: AppRoutes.workouts,
      page: () => const Scaffold(body: Center(child: Text('Workouts Screen'))),
    ),
    GetPage(
      name: AppRoutes.progress,
      page: () => const Scaffold(body: Center(child: Text('Progress Screen'))),
    ),
    GetPage(
      name: AppRoutes.profile,
      page: () => const Scaffold(body: Center(child: Text('Profile Screen'))),
    ),
  ];
}
