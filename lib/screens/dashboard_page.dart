import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'home_screen.dart';
import 'cosechas_page.dart';
import 'control_screen.dart';
import 'horarios_riego_page.dart';
import 'registros_page.dart';

import '../services/horario_riego_service.dart';
import 'widgets/app_submenu.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _tabIndex = 1; // en tu submenu, Dashboard = 1

  // 🎨 Paleta clara – naturaleza
  final Color bg = const Color(0xFFF4F6F5);
  final Color card = Colors.white;
  final Color border = const Color(0xFFE5E7EB);

  final Color primary = const Color(0xFF8BC68A);
  final Color primaryLight = const Color(0xFFAEDFB2);
  final Color accent = const Color(0xFF6AA56A);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: CustomScrollView(
        slivers: [
          // ===== HEADER =====
          SliverToBoxAdapter(
            child: _Header(
              primary: primary,
              primaryLight: primaryLight,
              accent: accent,
              title: 'Dashboard',
              subtitle: 'Resumen general del invernadero',
            ),
          ),

          // ===== KPIs =====
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
              child: Row(
                children: [
                  Expanded(
                    child: _StatTile(
                      bg: card,
                      border: border,
                      icon: Icons.eco,
                      title: 'Cosechas',
                      value: '3',
                      sub: 'activas',
                      accent: accent,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatTile(
                      bg: card,
                      border: border,
                      icon: Icons.water_drop,
                      title: 'Riegos hoy',
                      value: '8',
                      sub: 'programados',
                      accent: Colors.blueAccent,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatTile(
                      bg: card,
                      border: border,
                      icon: Icons.thermostat,
                      title: 'Temp.',
                      value: '26°',
                      sub: 'promedio',
                      accent: Colors.orangeAccent,
                    ),
                  ),
                ],
              ).animate().fadeIn(duration: 300.ms),
            ),
          ),

          // ===== CONSUMO =====
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 22, 16, 8),
              child: _SectionTitle(
                title: 'Consumo diario',
                subtitle: 'Agua / nutrientes (7 días)',
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
              child: _Card(
                child: SizedBox(
                  height: 220,
                  child: _SimpleBarsChart(
                    values: const [30, 45, 38, 50, 40, 60, 55],
                    barColor: accent,
                  ),
                ),
              ),
            ),
          ),

          // ===== DISTRIBUCIÓN =====
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 22, 16, 8),
              child: _SectionTitle(
                title: 'Distribución por estado',
                subtitle: 'Hidropónicos / lotes',
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
              child: _Card(
                child: Row(
                  children: [
                    Expanded(
                      child: _LegendList(
                        items: const [
                          _LegendItem(label: 'Activos', value: 40, color: Color(0xFF8BC68A)),
                          _LegendItem(label: 'Inactivos', value: 30, color: Colors.grey),
                          _LegendItem(label: 'Pendientes', value: 30, color: Colors.orange),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    _Donut(
                      size: 120,
                      stroke: 14,
                      sections: const [
                        _DonutSection(value: 40, color: Color(0xFF8BC68A)),
                        _DonutSection(value: 30, color: Colors.grey),
                        _DonutSection(value: 30, color: Colors.orange),
                      ],
                      centerText: '100%',
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 90)),
        ],
      ),

      // ===== SUBMENU =====
      bottomNavigationBar: AppSubmenu(
        selectedIndex: _tabIndex,
        accent: accent,
        onDestinationSelected: (i) {
          setState(() => _tabIndex = i);
          switch (i) {
            case 0:
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()));
              break;
            case 1:
              // ya estamos en Dashboard
              break;
            case 2:
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const CosechasPage()));
              break;
            case 3:
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ControlScreen()));
              break;
            case 4:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => HorariosRiegoPage(service: HorarioRiegoService())),
              );
              break;
            case 5:
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const RegistrosPage()));
              break;
          }
        },
      ),
    );
  }
}

/* ================= UI COMPONENTS ================= */

class _Header extends StatelessWidget {
  final Color primary, primaryLight, accent;
  final String title, subtitle;

  const _Header({
    required this.primary,
    required this.primaryLight,
    required this.accent,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 54, 20, 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [primary, primaryLight]),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.insights, color: Colors.white, size: 28),
          const Spacer(),
          CircleAvatar(
            radius: 22,
            backgroundColor: Colors.white,
            child: Icon(Icons.eco, color: accent),
          ),
        ]),
        const SizedBox(height: 14),
        Text(subtitle, style: TextStyle(color: Colors.white.withOpacity(0.9))),
        const SizedBox(height: 6),
        Text(title, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
      ]),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String subtitle;

  const _SectionTitle({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: const Color(0xFF6AA56A),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 2),
              Text(subtitle, style: TextStyle(color: Colors.grey.shade700)),
            ],
          ),
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 12, offset: const Offset(0, 6)),
        ],
      ),
      child: child,
    );
  }
}

class _StatTile extends StatelessWidget {
  final Color bg, border, accent;
  final IconData icon;
  final String title, value, sub;

  const _StatTile({
    required this.bg,
    required this.border,
    required this.icon,
    required this.title,
    required this.value,
    required this.sub,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 6)),
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: accent),
        const SizedBox(height: 10),
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 2),
        Text(sub, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
      ]),
    );
  }
}

/* ================= Charts ================= */

class _SimpleBarsChart extends StatelessWidget {
  final List<int> values;
  final Color barColor;
  const _SimpleBarsChart({required this.values, required this.barColor});

  @override
  Widget build(BuildContext context) {
    final max = values.reduce((a, b) => a > b ? a : b).toDouble();
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 10),
      child: Column(
        children: [
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: values
                  .map((v) => Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          child: Container(
                            height: 170 * (v / max),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: [barColor.withOpacity(0.25), barColor.withOpacity(0.9)],
                              ),
                            ),
                          ),
                        ),
                      ))
                  .toList(),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(values.length, (i) {
              final label = 'D${i + 1}';
              return Text(label, style: TextStyle(color: Colors.grey.shade700, fontSize: 12));
            }),
          )
        ],
      ),
    );
  }
}

class _LegendItem {
  final String label;
  final int value;
  final Color color;
  const _LegendItem({required this.label, required this.value, required this.color});
}

class _LegendList extends StatelessWidget {
  final List<_LegendItem> items;
  const _LegendList({required this.items});

  @override
  Widget build(BuildContext context) {
    final total = items.fold<int>(0, (s, e) => s + e.value);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: items.map((e) {
        final pct = total == 0 ? 0 : ((e.value / total) * 100).round();
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(color: e.color, borderRadius: BorderRadius.circular(4)),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(e.label, style: const TextStyle(fontWeight: FontWeight.w600))),
            Text('$pct%', style: TextStyle(color: Colors.grey.shade700)),
          ]),
        );
      }).toList(),
    );
  }
}

class _DonutSection {
  final double value;
  final Color color;
  const _DonutSection({required this.value, required this.color});
}

class _Donut extends StatelessWidget {
  final double size, stroke;
  final List<_DonutSection> sections;
  final String centerText;

  const _Donut({
    required this.size,
    required this.stroke,
    required this.sections,
    required this.centerText,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _DonutPainter(sections: sections, stroke: stroke),
        child: Center(
          child: Text(
            centerText,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  final List<_DonutSection> sections;
  final double stroke;

  _DonutPainter({required this.sections, required this.stroke});

  @override
  void paint(Canvas canvas, Size size) {
    final total = sections.fold<double>(0, (s, e) => s + e.value);
    if (total <= 0) return;

    double start = -1.5707963267948966; // -pi/2 (arriba)
    final radius = size.width / 2;

    // fondo
    final bgPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = Colors.black.withOpacity(0.06);

    canvas.drawArc(
      Rect.fromCircle(center: Offset(radius, radius), radius: radius - stroke / 2),
      0,
      6.283185307179586,
      false,
      bgPaint,
    );

    for (final s in sections) {
      final sweep = (s.value / total) * 6.283185307179586;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = s.color;

      canvas.drawArc(
        Rect.fromCircle(center: Offset(radius, radius), radius: radius - stroke / 2),
        start,
        sweep,
        false,
        paint,
      );

      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) {
    return oldDelegate.sections != sections || oldDelegate.stroke != stroke;
  }
}
