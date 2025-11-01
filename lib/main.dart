import 'package:flutter/material.dart';
import 'screens/animated_splash_screen.dart'; // <- importa el splash animado

void main() {
  runApp(const AgroMonitorApp());
}

class AgroMonitorApp extends StatelessWidget {
  const AgroMonitorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Agro Monitor',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF2E7D32),
        useMaterial3: true,
      ),
      home: const AnimatedSplashScreen(), // <- inicia aquí
    );
  }
}
