import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'screens/animated_splash_screen.dart';

/// HttpOverrides para aceptar certificados no confiables en desarrollo.
/// NO usar esto en producción.
class DevHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    final client = super.createHttpClient(context);

    client.badCertificateCallback = (X509Certificate cert, String host, int port) {
      // Solo en debug
      if (!kDebugMode) return false;

      // ✅ Permite SOLO tus hosts locales para HTTPS 7001 (API DB)
      const allowedHosts = <String>{
        ' 192.168.0.8', // tu IP actual del server
        'localhost',
      };

      // Solo aceptar el certificado si es el endpoint HTTPS del backend (7001)
      if (allowedHosts.contains(host) && port == 7001) return true;

      // Para todo lo demás, no aceptar
      return false;
    };

    return client;
  }
}

void main() {
  if (kDebugMode) {
    HttpOverrides.global = DevHttpOverrides();
  }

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
      home: const AnimatedSplashScreen(),
    );
  }
}
