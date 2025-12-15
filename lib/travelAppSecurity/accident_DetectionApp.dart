
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';


class AccidentHome extends StatefulWidget {
  const AccidentHome({super.key});

  @override
  State<AccidentHome> createState() => _AccidentHomeState();
}

class _AccidentHomeState extends State<AccidentHome> {
  // ---------------- SENSOR VALUES ----------------
  double x = 0, y = 0, z = 0;

  // ---------------- ACCIDENT LOGIC ----------------
  double lastMagnitude = 0;
  bool accidentDetected = false;
  DateTime? impactTime;

  StreamSubscription? _subscription;

  @override
  void initState() {
    super.initState();
    startSensor();
  }

  // ---------------- START ACCELEROMETER ----------------
  void startSensor() {
    _subscription = accelerometerEventStream().listen((event) {
      x = event.x;
      y = event.y;
      z = event.z;

      detectAccident(x, y, z);

      setState(() {});
    });
  }

  // ---------------- ACCIDENT DETECTION LOGIC ----------------
  void detectAccident(double x, double y, double z) {
    /*
     1️⃣ Convert X, Y, Z into one movement value
     */
    double magnitude = sqrt(x * x + y * y + z * z);

    /*
     2️⃣ Detect crash impact
     Very high magnitude indicates sudden force
    */
    if (magnitude > 28 && !accidentDetected) {
      impactTime = DateTime.now();
    }

    /*
     3️⃣ After impact, check if vehicle is stationary
     No movement for few seconds = accident confirmed
    */
    if (impactTime != null) {
      Duration timeGap = DateTime.now().difference(impactTime!);

      if (timeGap.inSeconds >= 3 &&
          (magnitude - lastMagnitude).abs() < 0.4) {
        accidentDetected = true;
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
        title: const Text("Accident Detection App"),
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
              accidentDetected ? "🚨 ACCIDENT DETECTED" : "Driving Safe",
              color: accidentDetected ? Colors.red : Colors.green,
            ),
            const SizedBox(height: 30),
            if (accidentDetected)
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                ),
                onPressed: () {
                  setState(() {
                    accidentDetected = false;
                    impactTime = null;
                  });
                },
                child: const Text("Cancel Alert (False Alarm)"),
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
