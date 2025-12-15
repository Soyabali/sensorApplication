
import 'package:flutter/material.dart';
import 'package:sensorapp/security_app/security_app.dart';
import 'package:sensorapp/security_app/shake_app.dart';
import 'package:sensorapp/travelAppSecurity/accident_DetectionApp.dart';
import 'package:sensorapp/travelapp/driving_Dashboard.dart';
import 'package:sensorapp/ui_ux_enhancement/ui_ux_enhancement_app.dart';

import 'magnetometer_sensor/qIBLA_DIRECTION_app.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      //home: AccelerometerExample(),
      // home: FitnessHome(),
      //home: CalorieHome(),
       //home: SafetyHome(),
      //home: ParallaxHome(),
      //home: AntiTheftHome(),
      //home: ShakeHome(),
      //home: ShakeHome(),
      //home: AccidentHome(),
     // home: DrivingDashboard(),
       home: QiblaHome(),

     );
  }
}



