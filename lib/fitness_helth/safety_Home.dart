import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';


class SafetyHome extends StatefulWidget {
  const SafetyHome({super.key});

  @override
  State<SafetyHome> createState() => _SafetyHomeState();
}

class _SafetyHomeState extends State<SafetyHome> {
  // ---------------- SENSOR VALUES ----------------
  double x = 0, y = 0, z = 0;

  // ---------------- FALL DETECTION ----------------
  double lastMagnitude = 0;
  bool fallDetected = false;
  DateTime? impactTime;

  StreamSubscription? _subscription;

  @override
  void initState() {
    super.initState();
    startSensor();
  }

  // ---------------- START ACCELEROMETER ----------------
  void startSensor() {
    _subscription = accelerometerEvents.listen((event) {
      x = event.x;
      y = event.y;
      z = event.z;

      detectFall(x, y, z);

      setState(() {});
    });
  }

  // ---------------- FALL DETECTION LOGIC ----------------
  void detectFall(double x, double y, double z) {
    /*
     1️⃣ Convert X, Y, Z into movement strength
    */
    double magnitude = sqrt(x * x + y * y + z * z);

    /*
     2️⃣ Detect sudden impact (fall hit)
     Normal ≈ 9.8
     Fall impact ≈ 20+
    */
    if (magnitude > 22 && !fallDetected) {
      impactTime = DateTime.now();
    }

    /*
     3️⃣ After impact, check if user is motionless
     (lying still)
    */
    if (impactTime != null) {
      Duration diff = DateTime.now().difference(impactTime!);

      // After 3 seconds, if no strong movement → fall
      if (diff.inSeconds >= 3 && (magnitude - lastMagnitude).abs() < 0.3) {
        fallDetected = true;
      }
    }
    lastMagnitude = magnitude;
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Elderly Safety App"),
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

            buildCard(
              "Status",
              fallDetected ? "⚠️ FALL DETECTED" : "Safe",
              color: fallDetected ? Colors.red : Colors.green,
            ),

            const SizedBox(height: 30),

            if (fallDetected)
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                ),
                onPressed: () {
                  setState(() {
                    fallDetected = false;
                    impactTime = null;
                  });
                },
                child: const Text("Cancel Alert (I'm Safe)"),
              ),
          ],
        ),
      ),
    );
  }

  Widget buildCard(String title, String value, {Color? color}) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        title: Text(title),
        trailing: Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ),
    );
  }
}
