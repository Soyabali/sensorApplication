
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';


class ShakeHome extends StatefulWidget {
  const ShakeHome({super.key});

  @override
  State<ShakeHome> createState() => _ShakeHomeState();
}

class _ShakeHomeState extends State<ShakeHome> {

  // ---------------- SENSOR VALUES ----------------
  double x = 0, y = 0, z = 0;

  // ---------------- SHAKE LOGIC ----------------

  bool isLocked = false;
  DateTime lastShakeTime = DateTime.now();

  StreamSubscription? _subscription;

  @override
  void initState() {
    super.initState();
    startListening();
  }

  // ---------------- START ACCELEROMETER ----------------

  void startListening() {
    _subscription = accelerometerEvents.listen((event) {
      x = event.x;
      y = event.y;
      z = event.z;

      detectShake(x, y, z);

      setState(() {});
    });
  }

  // ---------------- SHAKE DETECTION LOGIC ----------------

  void detectShake(double x, double y, double z) {
    /*
     1️⃣ Calculate total acceleration force
     √(x² + y² + z²)
    */
    double magnitude = sqrt(x * x + y * y + z * z);

    /*
     2️⃣ Remove gravity (~9.8)
     Only keep sudden movement force
    */
    double shakeForce = magnitude - 9.8;

    /*
     3️⃣ Time gap check
     Prevent multiple triggers
    */
    Duration timeDiff = DateTime.now().difference(lastShakeTime);

    /*
     4️⃣ SHAKE CONDITION
     - Strong movement
     - Enough time gap
    */
    if (shakeForce > 3.5 && timeDiff.inMilliseconds > 1000) {
      lastShakeTime = DateTime.now();
      triggerSecurityAction();
    }
  }

  // ---------------- SECURITY ACTION ----------------
  void triggerSecurityAction() {
    /*
     This is where REAL action happens:
     - Lock app
     - Trigger SOS
     - Call API
     - Send alert
    */
    setState(() {
      isLocked = !isLocked;
    });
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
        title: const Text("Shake Security App"),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isLocked ? Icons.lock : Icons.lock_open,
              size: 100,
              color: isLocked ? Colors.red : Colors.green,
            ),
            const SizedBox(height: 20),
            Text(
              isLocked ? "DEVICE LOCKED" : "DEVICE UNLOCKED",
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 30),

            const Text(
              "Shake phone to toggle security",
              style: TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 20),

            Text(
              "X: ${x.toStringAsFixed(2)} | Y: ${y.toStringAsFixed(2)} | Z: ${z.toStringAsFixed(2)}",
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
