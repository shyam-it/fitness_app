import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/tracker_controller.dart';
import '../theme/app_colors.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    // TrackerController ko initialize/connect karna
    final controller = Get.put(TrackerController());
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello, Shyam!',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Text(
              'Daily Fitness Routine',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.darkTextSecondary,
              ),
            ),
          ],
        ),
        actions: [
          // Dark / Light Mode Toggle Button
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            color: AppColors.primary,
            onPressed: () {
              Get.changeThemeMode(isDark ? ThemeMode.light : ThemeMode.dark);
            },
          ),
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              children: [
                Text(
                  '🔥 12 Days',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Obx(
          () => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. TODAY SUMMARY CARD (Image wala exact card)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Today',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.heartRate.withValues(
                                alpha: 0.15,
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Row(
                              children: [
                                Icon(
                                  Icons.favorite,
                                  color: AppColors.heartRate,
                                  size: 16,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  '72 bpm',
                                  style: TextStyle(
                                    color: AppColors.heartRate,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),

                      // 3 Circular Progress Rings (Steps, Calories, Water)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildRing(
                            value: '${controller.steps.value}',
                            label: 'Steps',
                            subLabel: 'of ${controller.dailyStepGoal.value}',
                            progress:
                                (controller.steps.value /
                                        controller.dailyStepGoal.value)
                                    .clamp(0.0, 1.0),
                            color: AppColors.steps,
                            onTap: () => controller.simulateWalk(250),
                          ),
                          _buildRing(
                            value: controller.calories.value.toStringAsFixed(0),
                            label: 'Calories',
                            subLabel: 'of 600 kcal',
                            progress: (controller.calories.value / 600).clamp(
                              0.0,
                              1.0,
                            ),
                            color: AppColors.calories,
                          ),
                          _buildRing(
                            value:
                                '${controller.waterLiters.value.toStringAsFixed(1)} L',
                            label: 'Water',
                            subLabel: 'of ${controller.waterGoal.value} L',
                            progress:
                                (controller.waterLiters.value /
                                        controller.waterGoal.value)
                                    .clamp(0.0, 1.0),
                            color: AppColors.primary,
                            onTap: () => controller.addWater(0.2),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // 2. LIVE STEP & GPS RUN TRACKER CARD
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Live Run & Step Tracker',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            controller.sensorStatus.value,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.secondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _statBox(
                            'Distance',
                            '${controller.distanceKm.value.toStringAsFixed(2)} km',
                          ),
                          _statBox('Time', controller.formattedRunTime),
                          _statBox('Pace', controller.paceText.value),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: controller.isRunning.value
                                    ? AppColors.heartRate
                                    : AppColors.primary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              onPressed: controller.toggleRun,
                              icon: Icon(
                                controller.isRunning.value
                                    ? Icons.stop
                                    : Icons.play_arrow,
                              ),
                              label: Text(
                                controller.isRunning.value
                                    ? 'Stop Run'
                                    : 'Start Real Run',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.secondary,
                              side: const BorderSide(
                                color: AppColors.secondary,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: () => controller.simulateRun(0.5),
                            child: const Text('+0.5 km'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // 3. DAILY ROUTINE CHECKLIST
              const Text(
                'Daily Routine Checklist',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _routineItem(
                title: 'Morning Stretch',
                subtitle: '15 min',
                isDone: true,
              ),
              _routineItem(
                title: 'Hydration Goal',
                subtitle:
                    '${controller.waterLiters.value.toStringAsFixed(1)} / ${controller.waterGoal.value} L',
                isDone:
                    controller.waterLiters.value >= controller.waterGoal.value,
              ),
              _routineItem(
                title: '10,000 Steps Goal',
                subtitle:
                    '${controller.steps.value} / ${controller.dailyStepGoal.value} steps',
                isDone:
                    controller.steps.value >= controller.dailyStepGoal.value,
              ),
              _routineItem(
                title: 'Daily Run / Cardio',
                subtitle:
                    '${controller.distanceKm.value.toStringAsFixed(2)} / 3.0 km',
                isDone: controller.distanceKm.value >= 3.0,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRing({
    required String value,
    required String label,
    required String subLabel,
    required double progress,
    required Color color,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          SizedBox(
            width: 84,
            height: 84,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 8,
                  backgroundColor: color.withValues(alpha: 0.18),
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                  strokeCap: StrokeCap.round,
                ),
                Center(
                  child: Text(
                    value,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
          Text(
            subLabel,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.darkTextSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statBox(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.darkTextSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _routineItem({
    required String title,
    required String subtitle,
    required bool isDone,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(
          isDone ? Icons.check_circle : Icons.radio_button_unchecked,
          color: isDone ? AppColors.success : AppColors.darkTextSecondary,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            decoration: isDone ? TextDecoration.lineThrough : null,
          ),
        ),
        trailing: Text(
          subtitle,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.darkTextSecondary,
          ),
        ),
      ),
    );
  }
}
