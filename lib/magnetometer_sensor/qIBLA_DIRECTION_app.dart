import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:vector_math/vector_math.dart' as vm;


class QiblaHome extends StatefulWidget {

  const QiblaHome({super.key});

  @override
  State<QiblaHome> createState() => _QiblaHomeState();
}

class _QiblaHomeState extends State<QiblaHome> {

  // Magnetometer Sensor : It tells your phone which direction it is facing (North, South, East, West).


  // Sensor values
  double accelX = 0, accelY = 0, accelZ = 0;
  double magX = 0, magY = 0, magZ = 0;

  double compassHeading = 0;  // North direction
  double qiblaAngle = 0;     // Final Qibla direction

  StreamSubscription? _accelSub;
  StreamSubscription? _magSub;
  // User location (example: India - you can use GPS later)

  double userLat = 28.6139; // Delhi
  double userLng = 77.2090;

  // Kaaba location
  static const double kaabaLat = 21.4225;
  static const double kaabaLng = 39.8262;

  @override
  void initState() {
    super.initState();
    startSensors();
  }

  // ---------------- START SENSORS ----------------

  void startSensors() {
    _accelSub = accelerometerEventStream().listen((event) {
      accelX = event.x;
      accelY = event.y;
      accelZ = event.z;
      calculateCompass();
    });

    _magSub = magnetometerEventStream().listen((event) {
      magX = event.x;
      magY = event.y;
      magZ = event.z;
      calculateCompass();
    });
  }

  // ---------------- COMPASS + QIBLA LOGIC ----------------

  void calculateCompass() {
    // Normalize accelerometer (gravity direction)
    final normAcc = sqrt(accelX * accelX + accelY * accelY + accelZ * accelZ);
    if (normAcc == 0) return;

    final ax = accelX / normAcc;
    final ay = accelY / normAcc;
    final az = accelZ / normAcc;

    // Calculate pitch & roll
    final pitch = asin(-ax);
    final roll = atan2(ay, az);

    // Tilt compensation for magnetometer
    final mx2 = magX * cos(pitch) + magZ * sin(pitch);
    final my2 = magX * sin(roll) * sin(pitch) + magY * cos(roll) - magZ * sin(roll) * cos(pitch);

    // Heading (North)
    compassHeading = atan2(-my2, mx2);

    // Convert to degrees
    compassHeading = vm.degrees(compassHeading);
    if (compassHeading < 0) compassHeading += 360;

    // Calculate Qibla bearing
    final qiblaBearing = calculateQiblaBearing(userLat, userLng);

    // Final rotation
    qiblaAngle = (qiblaBearing - compassHeading) % 360;

    setState(() {});
  }

  // ---------------- QIBLA BEARING FORMULA ----------------
  double calculateQiblaBearing(double lat, double lng) {
    final lat1 = vm.radians(lat);
    final lon1 = vm.radians(lng);
    final lat2 = vm.radians(kaabaLat);
    final lon2 = vm.radians(kaabaLng);

    final dLon = lon2 - lon1;

    final y = sin(dLon);
    final x = cos(lat1) * tan(lat2) - sin(lat1) * cos(dLon);

    var bearing = atan2(y, x);
    bearing = vm.degrees(bearing);

    return (bearing + 360) % 360;
  }

  @override
  void dispose() {
    _accelSub?.cancel();
    _magSub?.cancel();
    super.dispose();
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.teal.shade900,
      appBar: AppBar(
        backgroundColor: Colors.teal,
        title: const Text("Qibla Direction"),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "🕋 Face the Kaaba",
              style: TextStyle(color: Colors.white, fontSize: 22),
            ),
            const SizedBox(height: 30),

            Transform.rotate(
              angle: vm.radians(qiblaAngle),
              child: Icon(
                Icons.navigation,
                size: 180,
                color: Colors.amber,
              ),
            ),

            const SizedBox(height: 30),
            Text(
              "Qibla Angle: ${qiblaAngle.toStringAsFixed(1)}°",
              style: const TextStyle(color: Colors.white70),
            ),

            const SizedBox(height: 10),
            const Text(
              "Rotate phone until arrow points up",
              style: TextStyle(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}
