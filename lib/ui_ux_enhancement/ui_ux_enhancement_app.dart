
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

class ParallaxHome extends StatefulWidget {
  const ParallaxHome({super.key});

  @override
  State<ParallaxHome> createState() => _ParallaxHomeState();
}

class _ParallaxHomeState extends State<ParallaxHome> {
  // Accelerometer values
  double x = 0.0;
  double y = 0.0;

  StreamSubscription? _subscription;

  @override
  void initState() {
    super.initState();
    startListening();
  }

  // ---------------- LISTEN TO ACCELEROMETER ----------------

  void startListening() {
    _subscription = accelerometerEventStream().listen((event) {
      /*
       X axis → Left / Right tilt
       Y axis → Up / Down tilt
      */
      x = event.x;
      y = event.y;

      setState(() {});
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
      body: Stack(
        children: [
          // ---------------- PARALLAX BACKGROUND ----------------
          AnimatedPositioned(
            duration: const Duration(milliseconds: 100),
            left: x * -10, // Move image horizontally
            top: y * 10,   // Move image vertically
            right: x * 10,
            bottom: y * -10,

            child: Image.network(
              "https://picsum.photos/800/1600",
              fit: BoxFit.cover,
            ),
          ),
          // ---------------- FOREGROUND UI ----------------
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              padding: const EdgeInsets.all(16),
              color: Colors.black.withOpacity(0.4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Parallax Wallpaper",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Tilt your phone slowly", style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 8),
                  Text("X: ${x.toStringAsFixed(2)}  |  Y: ${y.toStringAsFixed(2)}",
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
