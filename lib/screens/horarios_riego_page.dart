import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../models/horario_riego.dart';
import '../services/horario_riego_service.dart';

import 'new_horario_sheet.dart';
import 'horario_riego_detail_page.dart';

import 'widgets/app_submenu.dart';
import 'home_screen.dart';
import 'cosechas_page.dart';
import 'control_screen.dart';
import 'dashboard_page.dart';
import 'registros_page.dart';

class HorariosRiegoPage extends StatefulWidget {
  final HorarioRiegoService service;

  const HorariosRiegoPage({super.key, required this.service});

  @override
  State<HorariosRiegoPage> createState() => _HorariosRiegoPageState();
}

class _HorariosRiegoPageState extends State<HorariosRiegoPage> {
  late Future<List<HorarioRiego>> _future;

  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  int _selectedCategory = 0; // 0=Todos,1=Activos,2=Inactivos
  int _tabIndex = 4;

  // Paleta clara “premium naturaleza”
  final Color bg = const Color(0xFFF4F6F5);
  final Color card = Colors.white;
  final Color border = const Color(0xFFE5E7EB);

  final Color verdeHeader = const Color(0xFF8BC68A);
  final Color verdeSuave = const Color(0xFFAEDFB2);
  final Color accent = const Color(0xFF6AA56A);

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(() => setState(() => _query = _searchCtrl.text.trim().toLowerCase()));
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _load() {
    setState(() {
      _future = widget.service.getAll();
    });
  }

  void _showNew() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: NewHorarioSheet(
          onCreate: (h) async {
            try {
              await widget.service.create(h);
              _load();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Horario creado')),
                );
              }
            } catch (e) {
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Error creando: $e')),
              );
            }
          },
        ),
      ),
    );
  }

  // ===== UI Helpers =====

  Widget _searchBox() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.6)),
      ),
      child: Row(
        children: [
          const Icon(Icons.search, color: Colors.grey),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _searchCtrl,
              decoration: const InputDecoration(
                hintText: "Buscar horario...",
                border: InputBorder.none,
              ),
            ),
          ),
          if (_query.isNotEmpty)
            InkWell(
              onTap: () => _searchCtrl.clear(),
              borderRadius: BorderRadius.circular(999),
              child: const Padding(
                padding: EdgeInsets.all(6),
                child: Icon(Icons.close, size: 18, color: Colors.grey),
              ),
            ),
        ],
      ),
    );
  }

  Widget _filterChip(String label, IconData icon, int id) {
    final selected = _selectedCategory == id;

    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: () => setState(() => _selectedCategory = id),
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

  Widget _pill(String text, {required Color color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withOpacity(0.22)),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 12),
      ),
    );
  }

  String _dayShort(int d) {
    const s = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];
    return s[(d - 1) % 7];
  }

  IconData _dayIcon(int d) {
    // Iconos “suaves” para dar variedad visual por día
    return switch (d) {
      1 => Icons.eco,
      2 => Icons.spa,
      3 => Icons.water_drop,
      4 => Icons.grass,
      5 => Icons.wb_sunny_outlined,
      6 => Icons.park_outlined,
      7 => Icons.brightness_3_outlined,
      _ => Icons.calendar_month,
    };
  }

  int _activos(List<HorarioRiego> list) => list.where((e) => e.activo).length;

  // Card por día (grupo)
  Widget _dayGroupCard({
    required String dayName,
    required int dayKey,
    required List<HorarioRiego> list,
    required VoidCallback onTap,
  }) {
    final total = list.length;
    final activos = _activos(list);
    final inactivos = total - activos;

    // preview de horarios
    final preview = (List<HorarioRiego> l) {
      final sorted = List<HorarioRiego>.from(l)
        ..sort((a, b) => a.horaInicio.compareTo(b.horaInicio));
      return sorted.take(3).toList();
    }(list);

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: border),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 12, offset: const Offset(0, 8))],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // avatar día
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: accent.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(_dayIcon(dayKey), color: accent, size: 26),
              ),
            ),
            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // title row
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          dayName,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                      _pill(_dayShort(dayKey), color: Colors.blueGrey),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // meta pills
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _pill('$total horario(s)', color: accent),
                      _pill('$activos activos', color: Colors.green),
                      if (inactivos > 0) _pill('$inactivos inactivos', color: Colors.grey),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // preview list
                  Column(
                    children: preview
                        .map(
                          (h) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: h.activo ? Colors.green : Colors.grey.shade500,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    '${h.horaInicio} · ${h.duracionValor}${h.duracionUnidad.toString().toLowerCase()}',
                                    style: TextStyle(
                                      color: Colors.grey.shade800,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),

                  if (total > preview.length)
                    Text(
                      '+ ${total - preview.length} más…',
                      style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.w700),
                    ),
                ],
              ),
            ),

            const SizedBox(width: 10),
            Icon(Icons.chevron_right, color: Colors.grey.shade600),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                      const Icon(Icons.water_drop, color: Colors.white, size: 28),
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
                    'Riego programado',
                    style: TextStyle(color: Colors.white.withOpacity(0.92), fontSize: 14),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Horarios de riego',
                    style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 14),
                  _searchBox(),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 52,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _filterChip('Todos', Icons.list, 0),
                        _filterChip('Activos', Icons.check_circle, 1),
                        _filterChip('Inactivos', Icons.cancel, 2),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ===== LIST =====
          FutureBuilder<List<HorarioRiego>>(
            future: _future,
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(26),
                    child: Center(
                      child: CircularProgressIndicator(color: accent),
                    ),
                  ),
                );
              }

              if (snap.hasError) {
                return SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: Column(
                        children: [
                          Text(
                            'Error: ${snap.error}',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey.shade800, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 12),
                          FilledButton.tonal(
                            onPressed: _load,
                            child: const Text('Reintentar'),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }

              final all = snap.data ?? [];

              final filtered = all.where((h) {
                if (_selectedCategory == 1 && !h.activo) return false;
                if (_selectedCategory == 2 && h.activo) return false;

                if (_query.isNotEmpty) {
                  final q = _query;
                  return h.nombreDia.toLowerCase().contains(q) || h.horaInicio.toLowerCase().contains(q);
                }
                return true;
              }).toList();

              if (filtered.isEmpty) {
                return SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Animate(
                      effects: [
                        FadeEffect(duration: 350.ms),
                        MoveEffect(begin: const Offset(0, 8), end: const Offset(0, 0), duration: 350.ms),
                      ],
                      child: Text(
                        all.isEmpty ? 'Aún no hay horarios.\nToca “Nuevo” para crear uno.' : 'Sin resultados para "$_query".',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ),
                );
              }

              // Group by day (diaSemana)
              final Map<int, List<HorarioRiego>> byDay = {};
              for (final h in filtered) {
                byDay.putIfAbsent(h.diaSemana, () => []).add(h);
              }
              final days = byDay.keys.toList()..sort();

              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
                sliver: SliverList.separated(
                  itemCount: days.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, i) {
                    final dayKey = days[i];
                    final list = byDay[dayKey]!;
                    final name = list.isNotEmpty ? list.first.nombreDia : 'Día $dayKey';

                    return _dayGroupCard(
                      dayName: name,
                      dayKey: dayKey,
                      list: list,
                      onTap: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => HorarioRiegoDetailPage(
                              dayName: name,
                              horarios: list,
                              service: widget.service,
                            ),
                          ),
                        );
                        // Si hubo cambios en details (borrado / toggle), recargamos
                        _load();
                      },
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),

      floatingActionButton: Animate(
        effects: [
          ScaleEffect(begin: const Offset(0.95, 0.95), end: const Offset(1, 1), duration: 250.ms),
        ],
        child: FloatingActionButton.extended(
          onPressed: _showNew,
          icon: const Icon(Icons.add),
          label: const Text('Nuevo'),
          backgroundColor: accent,
        ),
      ),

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
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ControlScreen()));
              break;
            case 4:
              // Ya está en Horarios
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
