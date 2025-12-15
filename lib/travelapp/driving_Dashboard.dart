import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

class DrivingDashboard extends StatefulWidget {

  const DrivingDashboard({super.key});

  @override
  State<DrivingDashboard> createState() => _DrivingDashboardState();
}

class _DrivingDashboardState extends State<DrivingDashboard> {

  double x = 0, y = 0, z = 0;
  int harshAcceleration = 0;
  int harshBraking = 0;
  int sharpTurns = 0;

  double lastX = 0;
  DateTime lastEventTime = DateTime.now();

  StreamSubscription? _sub;

  @override
  void initState() {
    super.initState();
    startSensor();
  }

  void startSensor() {
    _sub = accelerometerEventStream().listen((event) {
      x = event.x;
      y = event.y;
      z = event.z;

      analyzeDriving(x, y);

      setState(() {});
    });
  }

  // ---------------- DRIVING BEHAVIOR LOGIC ----------------
  void analyzeDriving(double x, double y) {
    double deltaX = x - lastX;
    Duration gap = DateTime.now().difference(lastEventTime);

    // Avoid duplicate counts
    if (gap.inMilliseconds < 700) return;

    // Harsh acceleration
    if (deltaX > 3) {
      harshAcceleration++;
      lastEventTime = DateTime.now();
    }
    // Harsh braking
    if (deltaX < -3) {
      harshBraking++;
      lastEventTime = DateTime.now();
    }
    // Sharp turn
    if (y.abs() > 4) {
      sharpTurns++;
      lastEventTime = DateTime.now();
    }
    lastX = x;
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Driving Behavior Analysis")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            buildCard("Harsh Acceleration", harshAcceleration),
            buildCard("Harsh Braking", harshBraking),
            buildCard("Sharp Turns", sharpTurns),
            const Divider(),
            buildText("X", x),
            buildText("Y", y),
            buildText("Z", z),
            const SizedBox(height: 10),
            const Text(
              "📌 Phone on table = NO events",
              style: TextStyle(color: Colors.grey),
            )
          ],
        ),
      ),
    );
  }

  Widget buildCard(String title, int value) {
    return Card(
      child: ListTile(
        title: Text(title),
        trailing: Text(
          value.toString(),
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget buildText(String axis, double value) {
    return Text("$axis : ${value.toStringAsFixed(2)}");
  }
}
