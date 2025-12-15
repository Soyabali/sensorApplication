
import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

class CalorieHome extends StatefulWidget {
  const CalorieHome({super.key});

  @override
  State<CalorieHome> createState() => _CalorieHomeState();
}

class _CalorieHomeState extends State<CalorieHome> {
  // ---------------- SENSOR VALUES ----------------
  double x = 0, y = 0, z = 0;

  // ---------------- FITNESS DATA ----------------
  int steps = 0;
  double calories = 0.0;
  String activity = "Idle";

  // ---------------- STEP LOGIC VARIABLES ----------------
  double lastMagnitude = 0;
  DateTime lastStepTime = DateTime.now();

  // Calories burned per step (average)
  static const double caloriesPerStep = 0.04;

  StreamSubscription? _sensorSubscription;

  @override
  void initState() {
    super.initState();
    startSensor();
  }

  // ---------------- START LISTENING TO ACCELEROMETER ----------------
  void startSensor() {
    _sensorSubscription = accelerometerEvents.listen((event) {
      x = event.x;
      y = event.y;
      z = event.z;

      detectStepAndCalories(x, y, z);

      setState(() {});
    });
  }

  // ---------------- STEP & CALORIE LOGIC ----------------
  void detectStepAndCalories(double x, double y, double z) {
    /*
     1️⃣ Convert X, Y, Z into one movement value (magnitude)
     Formula: √(x² + y² + z²)
    */
    double magnitude = sqrt(x * x + y * y + z * z);

    /*
     2️⃣ Difference between current movement and previous movement
     Sudden difference = step
    */
    double difference = magnitude - lastMagnitude;

    /*
     3️⃣ Time gap to avoid fake steps
     Human walking step takes ~400–700 ms
    */
    Duration timeDiff = DateTime.now().difference(lastStepTime);

    /*
     4️⃣ Step Detection Conditions
     - Movement should be strong enough
     - Enough time gap between steps
    */
    if (difference > 1.2 && timeDiff.inMilliseconds > 400) {
      steps++;
      calories += caloriesPerStep;
      lastStepTime = DateTime.now();

      // Activity detection
      if (difference > 3) {
        activity = "Running";
      } else {
        activity = "Walking";
      }
    }

    // If almost no movement
    if (difference < 0.2) {
      activity = "Idle";
    }

    // Save current magnitude for next comparison
    lastMagnitude = magnitude;
  }

  @override
  void dispose() {
    _sensorSubscription?.cancel();
    super.dispose();
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Calorie Burn Estimator"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            buildCard("Steps", steps.toString()),
            buildCard("Calories Burned", calories.toStringAsFixed(2)),
            buildCard("Activity", activity),
            const SizedBox(height: 20),

            const Divider(),

            buildCard("X Axis", x.toStringAsFixed(2)),
            buildCard("Y Axis", y.toStringAsFixed(2)),
            buildCard("Z Axis", z.toStringAsFixed(2)),

            const SizedBox(height: 20),
            const Text(
              "📱 Walk with phone in pocket",
              style: TextStyle(fontSize: 16),
            )
          ],
        ),
      ),
    );
  }

  Widget buildCard(String title, String value) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        title: Text(title),
        trailing: Text(
          value,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}