import 'dart:async';
import 'package:flutter/material.dart';
import '../services/leds_api.dart';

import 'home_screen.dart';
import 'cosechas_page.dart';
import 'horarios_riego_page.dart';
import '../services/horario_riego_service.dart';
import 'widgets/app_submenu.dart';
import 'dashboard_page.dart';
import 'registros_page.dart';

class ControlScreen extends StatefulWidget {
  const ControlScreen({super.key});

  @override
  State<ControlScreen> createState() => _ControlScreenState();
}

class _ControlScreenState extends State<ControlScreen> {
  bool _luces = false;
  bool _bomba = false;
  bool _vent = false;
  bool _loading = true;
  String? _error;

  int _tabIndex = 3;
  int _filter = 0; // 0 = Todos, 1 = Activos, 2 = Inactivos
  Timer? _poll;

  // Paleta clara “premium naturaleza” (consistente con Dashboard/Cosechas)
  final Color bg = const Color(0xFFF4F6F5);
  final Color card = Colors.white;
  final Color border = const Color(0xFFE5E7EB);

  final Color verdeHeader = const Color(0xFF8BC68A);
  final Color verdeSuave = const Color(0xFFAEDFB2);
  final Color accent = const Color(0xFF6AA56A);

  @override
  void initState() {
    super.initState();
    _loadAll();
    _poll = Timer.periodic(const Duration(seconds: 3), (_) => _pullStates());
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  Future<void> _loadAll() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final r = await Future.wait([
        LedsApi.getState(1),
        LedsApi.getState(2),
        LedsApi.getState(3),
      ]);
      if (!mounted) return;
      setState(() {
        _luces = r[0].on;
        _bomba = r[1].on;
        _vent = r[2].on;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = "Error cargando estados: $e";
        _loading = false;
      });
    }
  }

  Future<void> _pullStates() async {
    try {
      final r = await Future.wait([
        LedsApi.getState(1),
        LedsApi.getState(2),
        LedsApi.getState(3),
      ]);
      if (!mounted) return;
      setState(() {
        _luces = r[0].on;
        _bomba = r[1].on;
        _vent = r[2].on;
      });
    } catch (_) {
      // silencioso para no molestar en polling
    }
  }

  Future<void> _setOptimistic({
    required String name,
    required int id,
    required bool value,
    required void Function(bool) setter,
  }) async {
    final prev = switch (id) {
      1 => _luces,
      2 => _bomba,
      3 => _vent,
      _ => false,
    };

    setter(value);

    try {
      final r = await LedsApi.setState(id, value);
      if (!mounted) return;

      setter(r.on);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$name: ${r.on ? "Encendido" : "Apagado"}'),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setter(prev);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error en $name: $e')),
      );
    }
  }

  // ===== UI =====

  Widget _filterChip(String label, IconData icon, int id) {
    final selected = _filter == id;
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: () => setState(() => _filter = id),
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? accent : card,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? Colors.transparent : border),
          boxShadow: selected
              ? [BoxShadow(color: accent.withOpacity(0.18), blurRadius: 12, offset: const Offset(0, 8))]
              : [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 6))],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: selected ? Colors.white : accent),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : Colors.black87,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _statusColor(bool on, Color base) {
    return on ? base : Colors.grey.shade500;
  }

  Widget _statusPill(bool on) {
    final c = on ? accent : Colors.grey.shade600;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: c.withOpacity(0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: c.withOpacity(0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 8, height: 8, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
          const SizedBox(width: 8),
          Text(
            on ? "ACTIVO" : "INACTIVO",
            style: TextStyle(color: c, fontWeight: FontWeight.w900, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _metaRow({required IconData icon, required String label}) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey.shade700),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            label,
            style: TextStyle(color: Colors.grey.shade800, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  IconData _actuatorIcon(int id) {
    return switch (id) {
      1 => Icons.lightbulb,
      2 => Icons.water_drop,
      3 => Icons.air,
      _ => Icons.power_settings_new,
    };
  }

  Widget _actuatorCard({
    required String title,
    required bool value,
    required Color color,
    required int id,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 12, offset: const Offset(0, 8))],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Icono “premium”
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: _statusColor(value, color).withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(_actuatorIcon(id), color: _statusColor(value, color), size: 26),
          ),
          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // titulo + pill
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                    _statusPill(value),
                  ],
                ),
                const SizedBox(height: 8),
                _metaRow(icon: Icons.info_outline, label: subtitle),
              ],
            ),
          ),

          const SizedBox(width: 10),

          // switch
          Transform.scale(
            scale: 1.05,
            child: Switch.adaptive(
              value: value,
              onChanged: _loading
                  ? null
                  : (v) => _setOptimistic(
                        name: title,
                        id: id,
                        value: v,
                        setter: (x) {
                          setState(() {
                            if (id == 1) _luces = x;
                            if (id == 2) _bomba = x;
                            if (id == 3) _vent = x;
                          });
                        },
                      ),
              activeColor: accent,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statMini(String title, int value, IconData icon, Color iconColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        margin: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: border),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 6))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: iconColor, size: 22),
            const SizedBox(height: 10),
            Text("$value", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 2),
            Text(title, style: TextStyle(color: Colors.grey.shade800, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text("actuadores", style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activos = [_luces, _bomba, _vent].where((v) => v).length;
    final inactivos = 3 - activos;

    List<Map<String, dynamic>> actuadores = [
      {
        'title': 'Luces',
        'subtitle': 'Iluminación del cultivo / fotoperiodo',
        'value': _luces,
        'color': Colors.amber.shade700,
        'id': 1,
      },
      {
        'title': 'Bomba',
        'subtitle': 'Circulación de agua y nutrientes',
        'value': _bomba,
        'color': Colors.blue.shade700,
        'id': 2,
      },
      {
        'title': 'Ventilación',
        'subtitle': 'Renovación de aire / humedad',
        'value': _vent,
        'color': Colors.green.shade700,
        'id': 3,
      },
    ];

    if (_filter == 1) actuadores = actuadores.where((a) => a['value'] == true).toList();
    if (_filter == 2) actuadores = actuadores.where((a) => a['value'] == false).toList();

    return Scaffold(
      backgroundColor: bg,
      body: CustomScrollView(
        slivers: [
          // ===== HEADER =====
          SliverToBoxAdapter(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 54, 20, 18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [verdeHeader, verdeSuave],
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(28),
                  bottomRight: Radius.circular(28),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.tune, color: Colors.white, size: 28),
                      const Spacer(),
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: Colors.white,
                        child: Icon(Icons.eco, color: accent, size: 26),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    "Encendido y monitoreo de actuadores",
                    style: TextStyle(color: Colors.white.withOpacity(0.92), fontSize: 14),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    "Control Automatizado",
                    style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 14),

                  if (_error != null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.92),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white.withOpacity(0.6)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.warning_amber_rounded, color: Colors.red.shade400),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _error!,
                              style: TextStyle(color: Colors.grey.shade800, fontWeight: FontWeight.w600),
                            ),
                          ),
                          const SizedBox(width: 10),
                          FilledButton.tonal(
                            onPressed: _loadAll,
                            child: const Text('Reintentar'),
                          )
                        ],
                      ),
                    ),

                  const SizedBox(height: 14),

                  Row(
                    children: [
                      _statMini("Activos", activos, Icons.check_circle, Colors.white),
                      _statMini("Inactivos", inactivos, Icons.cancel, Colors.white),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // Filtros
                  SizedBox(
                    height: 52,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _filterChip("Todos", Icons.apps, 0),
                        _filterChip("Activos", Icons.check_circle, 1),
                        _filterChip("Inactivos", Icons.cancel, 2),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ===== CONTENT =====
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
              child: Column(
                children: [
                  if (_loading)
                    const Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(child: CircularProgressIndicator()),
                    ),

                  if (!_loading && actuadores.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(18),
                      child: Center(
                        child: Text(
                          "No hay actuadores para ese filtro.",
                          style: TextStyle(color: Colors.grey.shade800, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),

                  if (!_loading)
                    ...actuadores.map((a) {
                      return _actuatorCard(
                        title: a['title'] as String,
                        subtitle: a['subtitle'] as String,
                        value: a['value'] as bool,
                        color: a['color'] as Color,
                        id: a['id'] as int,
                      );
                    }),
                ],
              ),
            ),
          ),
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
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DashboardPage()));
              break;
            case 2:
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const CosechasPage()));
              break;
            case 3:
              // ya estamos en control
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
