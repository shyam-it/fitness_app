import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TrackerController extends GetxController {
  // Real-time reactive values (GetX .obs)
  var steps = 0.obs;
  var dailyStepGoal = 10000.obs;
  var calories = 0.0.obs;
  var waterLiters = 1.2.obs;
  var waterGoal = 2.0.obs;

  // Live Run Tracker values
  var isRunning = false.obs;
  var distanceKm = 0.0.obs;
  var runSeconds = 0.obs;
  var paceText = '0:00 /km'.obs;
  var sensorStatus = 'Ready'.obs;

  StreamSubscription<StepCount>? _stepSubscription;
  StreamSubscription<Position>? _positionSubscription;
  Timer? _runTimer;
  Position? _lastPosition;
  int _initialStepCount = 0;

  @override
  void onInit() {
    super.onInit();
    _loadSavedData();
    initPedometer();
  }

  // Phone restart hone par bhi aaj ka data wapas laane ke liye
  Future<void> _loadSavedData() async {
    final prefs = await SharedPreferences.getInstance();
    steps.value = prefs.getInt('today_steps') ?? 0;
    waterLiters.value = prefs.getDouble('today_water') ?? 1.2;
    _updateCalories();
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('today_steps', steps.value);
    await prefs.setDouble('today_water', waterLiters.value);
  }

  // 1. REAL STEP COUNTER (Pedometer)
  Future<void> initPedometer() async {
    var status = await Permission.activityRecognition.request();
    if (!status.isGranted) {
      sensorStatus.value = 'Motion permission denied';
      return;
    }

    _stepSubscription = Pedometer.stepCountStream.listen(
      (StepCount event) {
        if (_initialStepCount == 0) {
          _initialStepCount = event.steps - steps.value;
        }
        steps.value = event.steps - _initialStepCount;
        _updateCalories();
        _saveData();
        sensorStatus.value = 'Tracking Steps Live';
      },
      onError: (error) {
        sensorStatus.value = 'Step sensor unavailable (using simulator)';
      },
    );
  }

  // 2. REAL GPS RUN TRACKER (Geolocator)
  Future<void> toggleRun() async {
    if (isRunning.value) {
      stopRun();
    } else {
      await startRun();
    }
  }

  Future<void> startRun() async {
    var locationStatus = await Permission.locationWhenInUse.request();
    if (!locationStatus.isGranted) {
      sensorStatus.value = 'Location permission denied';
      return;
    }

    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      sensorStatus.value = 'Please turn on GPS';
      return;
    }

    isRunning.value = true;
    sensorStatus.value = 'Run Active (GPS On)';
    _lastPosition = null;

    // Timer start
    _runTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      runSeconds.value++;
      _updatePace();
    });

    // Live GPS stream
    const locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 5, // har 5 meter par update
    );

    _positionSubscription =
        Geolocator.getPositionStream(locationSettings: locationSettings)
            .listen((Position position) {
              if (_lastPosition != null) {
                double meters = Geolocator.distanceBetween(
                  _lastPosition!.latitude,
                  _lastPosition!.longitude,
                  position.latitude,
                  position.longitude,
                );
                distanceKm.value += meters / 1000.0;
                _updatePace();
              }
              _lastPosition = position;
            });
  }

  void stopRun() {
    isRunning.value = false;
    _runTimer?.cancel();
    _positionSubscription?.cancel();
    sensorStatus.value = 'Run Paused';
  }

  void _updateCalories() {
    // Average ~0.04 kcal per step
    calories.value = steps.value * 0.04;
  }

  void _updatePace() {
    if (distanceKm.value <= 0.01) {
      paceText.value = '0:00 /km';
      return;
    }
    double minutes = runSeconds.value / 60.0;
    double pace = minutes / distanceKm.value;
    int paceMin = pace.floor();
    int paceSec = ((pace - paceMin) * 60).round();
    paceText.value = '$paceMin:${paceSec.toString().padLeft(2, '0')} /km';
  }

  // Water & Desktop/Simulator testing helpers
  void addWater([double amount = 0.2]) {
    waterLiters.value = (waterLiters.value + amount).clamp(0.0, 5.0);
    _saveData();
  }

  void simulateWalk([int addSteps = 100]) {
    steps.value += addSteps;
    _updateCalories();
    _saveData();
  }

  void simulateRun([double addKm = 0.5]) {
    distanceKm.value += addKm;
    steps.value += (addKm * 1250).round();
    runSeconds.value += 180; // ~3 min for 0.5 km
    _updateCalories();
    _updatePace();
    _saveData();
  }

  String get formattedRunTime {
    final m = (runSeconds.value ~/ 60).toString().padLeft(2, '0');
    final s = (runSeconds.value % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void onClose() {
    _stepSubscription?.cancel();
    _positionSubscription?.cancel();
    _runTimer?.cancel();
    super.onClose();
  }
}
