import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';


class AntiTheftHome extends StatefulWidget {
  const AntiTheftHome({super.key});

  @override
  State<AntiTheftHome> createState() => _AntiTheftHomeState();
}

class _AntiTheftHomeState extends State<AntiTheftHome> {
  // ---------------- SENSOR VALUES ----------------
  double x = 0, y = 0, z = 0;

  // ---------------- THEFT LOGIC ----------------
  bool isArmed = false;       // Anti-theft ON/OFF
  bool alarmTriggered = false;

  double lastMagnitude = 0;

  StreamSubscription? _subscription;

  @override
  void initState() {
    super.initState();
    startSensor();
  }

  // ---------------- START LISTENING TO SENSOR ----------------
  void startSensor() {
    _subscription = accelerometerEvents.listen((event) {
      if (!isArmed) return; // Ignore movement if not armed

      x = event.x;
      y = event.y;
      z = event.z;

      detectTheft(x, y, z);

      setState(() {});
    });
  }

  // ---------------- THEFT DETECTION LOGIC ----------------
  void detectTheft(double x, double y, double z) {
    /*
     1️⃣ Convert X, Y, Z into movement strength
     This gives total phone movement
    */
    double magnitude = sqrt(x * x + y * y + z * z);

    /*
     2️⃣ Detect sudden movement
     Normal stable phone ≈ 9.8
     Sudden movement → large difference
    */
    double difference = (magnitude - lastMagnitude).abs();

    /*
     3️⃣ If movement exceeds threshold → alarm
    */
    if (difference > 2.5 && !alarmTriggered) {
      alarmTriggered = true;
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
        title: const Text("Anti-Theft Alarm"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            buildCard("Status",
                isArmed ? "Armed 🔒" : "Disarmed 🔓",
                isArmed ? Colors.green : Colors.grey),

            buildCard(
              "Alarm",
              alarmTriggered ? "🚨 ALARM TRIGGERED" : "Safe",
              alarmTriggered ? Colors.red : Colors.green,
            ),

            const SizedBox(height: 20),

            buildCard("X Axis", x.toStringAsFixed(2),Colors.white),
            buildCard("Y Axis", y.toStringAsFixed(2),Colors.red),
            buildCard("Z Axis", z.toStringAsFixed(2),Colors.black38),

            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: () {
                setState(() {
                  isArmed = !isArmed;
                  alarmTriggered = false;
                });
              },
              child: Text(isArmed ? "Disable Alarm" : "Enable Alarm"),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildCard(String title, String value, Color color) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        title: Text(title),
        trailing: Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ),
    );
  }
}
