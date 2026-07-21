import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'home_screen.dart';

class AnimatedSplashScreen extends StatefulWidget {
  const AnimatedSplashScreen({super.key});

  @override
  State<AnimatedSplashScreen> createState() => _AnimatedSplashScreenState();
}

class _AnimatedSplashScreenState extends State<AnimatedSplashScreen> {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    final lightBg = const Color(0xFFEFF7F1); 
    final darkBg = const Color(0xFF0F2E1C);

    return Scaffold(
      backgroundColor: cs.brightness == Brightness.dark ? darkBg : lightBg,
      body: Stack(
        children: [
          // Degradado de fondo
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: cs.brightness == Brightness.dark
                      ? [const Color(0xFF12402A), darkBg]
                      : [lightBg, const Color(0xFFCFE8D4)],
                ),
              ),
            ),
          ),

          // Burbujas decorativas
          Positioned(
            top: -40,
            left: -30,
            child: _bubble(color: Colors.white.withOpacity(0.25), size: 140),
          ),
          Positioned(
            bottom: -30,
            right: -20,
            child: _bubble(color: cs.primary.withOpacity(0.20), size: 120),
          ),

          // Contenido principal
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                /// Lottie sincronizado
                Animate(
                  effects: [
                    FadeEffect(duration: 650.ms),
                    ScaleEffect(
                      begin: const Offset(0.95, 0.95),
                      end: const Offset(1, 1),
                      duration: 650.ms,
                    ),
                  ],
                  child: Lottie.asset(
                    'assets/lottie/Growing Plant.json',
                    width: 200,
                    repeat: false,
                    onLoaded: (composition) {
                      /// Espera exactamente la duración real del Lottie
                      Future.delayed(composition.duration, () {
                        if (!mounted) return;

                        Navigator.of(context).pushReplacement(
                          PageRouteBuilder(
                            transitionDuration:
                                const Duration(milliseconds: 480),
                            pageBuilder: (_, __, ___) => const HomeScreen(),
                            transitionsBuilder: (_, anim, __, child) {
                              final curved = CurvedAnimation(
                                  parent: anim, curve: Curves.easeOutCubic);
                              return FadeTransition(
                                opacity: curved,
                                child: ScaleTransition(
                                  scale: Tween<double>(
                                          begin: 0.98, end: 1)
                                      .animate(curved),
                                  child: child,
                                ),
                              );
                            },
                          ),
                        );
                      });
                    },
                  ),
                ),

                const SizedBox(height: 16),

                // Título
                Animate(
                  effects: [
                    FadeEffect(duration: 450.ms, delay: 200.ms),
                    MoveEffect(
                        begin: const Offset(0, 8),
                        end: const Offset(0, 0),
                        duration: 450.ms),
                  ],
                  child: Text(
                    "Sistema Fitosanitario",
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: cs.brightness == Brightness.dark
                              ? Colors.white
                              : const Color(0xFF1B5E20),
                        ),
                  ),
                ),

                const SizedBox(height: 10),

                // Chip del equipo
                Animate(
                  effects: [
                    FadeEffect(duration: 500.ms, delay: 350.ms),
                    MoveEffect(
                        begin: const Offset(0, 6),
                        end: const Offset(0, 0),
                        duration: 500.ms),
                  ],
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.eco,
                            size: 18, color: Color(0xFF1B5E20)),
                        SizedBox(width: 6),
                        Text(
                          'Guguense Code',
                          style: TextStyle(
                            color: Color(0xFF1B5E20),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Burbuja decorativa
  Widget _bubble({required Color color, required double size}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: color, blurRadius: 40, spreadRadius: 10),
        ],
      ),
    );
  }
}
