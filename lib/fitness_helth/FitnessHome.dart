import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

class FitnessHome extends StatefulWidget {
  const FitnessHome({super.key});

  @override
  State<FitnessHome> createState() => _FitnessHomeState();
}

class _FitnessHomeState extends State<FitnessHome> {
  double x = 0, y = 0, z = 0;
  int steps = 0;
  String activityStatus = "Idle";
  double lastMagnitude = 0;
  DateTime lastStepTime = DateTime.now();
  StreamSubscription<AccelerometerEvent>? _subscription;

  @override
  void initState() {
    super.initState();
    startListening();
  }

  void startListening() {
    _subscription = accelerometerEvents.listen((event) {
      x = event.x;
      y = event.y;
      z = event.z;
      detectSteps(x, y, z);
      setState(() {});
    });
  }

  void detectSteps(double x, double y, double z) {
    double magnitude = sqrt(x * x + y * y + z * z);
    double difference = magnitude - lastMagnitude;
    Duration timeDiff = DateTime.now().difference(lastStepTime);

    if (difference > 1.2 && timeDiff.inMilliseconds > 400) {
      steps++;
      lastStepTime = DateTime.now();
      activityStatus = difference > 3 ? "Running" : "Walking";
    }

    if (difference < 0.2) {
      activityStatus = "Idle";
    }

    lastMagnitude = magnitude;
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Fitness App (Accelerometer)"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            buildCard("X Axis", x.toStringAsFixed(2)),
            buildCard("Y Axis", y.toStringAsFixed(2)),
            buildCard("Z Axis", z.toStringAsFixed(2)),
            const SizedBox(height: 20),
            buildCard("Steps", steps.toString()),
            buildCard("Activity", activityStatus),
            const SizedBox(height: 30),
            const Text(
              "📱 Keep phone in pocket & walk",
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
      margin: const EdgeInsets.symmetric(vertical: 8),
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
