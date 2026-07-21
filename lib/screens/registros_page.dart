import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'widgets/app_submenu.dart';
import 'widgets/records_table.dart';

import 'home_screen.dart';
import 'dashboard_page.dart';
import 'cosechas_page.dart';
import 'control_screen.dart';
import 'horarios_riego_page.dart';
import '../services/horario_riego_service.dart';

class RegistrosPage extends StatefulWidget {
  const RegistrosPage({super.key});

  @override
  State<RegistrosPage> createState() => _RegistrosPageState();
}

class _RegistrosPageState extends State<RegistrosPage> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  int _filter = 0; // 0=Todos, 1=Riego, 2=Diagnóstico
  int _tabIndex = 5;

  final List<Map<String, dynamic>> _rows = List.generate(
    24,
    (i) => {
      'id': i + 1,
      'fecha': DateTime.now().subtract(Duration(days: i)).toIso8601String(),
      'tipo': i % 2 == 0 ? 'Riego' : 'Diagnóstico',
      'valor': (i + 1) * 10,
    },
  );

  final Color primary = const Color(0xFF8BC68A);
  final Color primaryLight = const Color(0xFFAEDFB2);
  final Color accent = const Color(0xFF6AA56A);

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(() => setState(() => _query = _searchCtrl.text.trim().toLowerCase()));
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filtered {
    Iterable<Map<String, dynamic>> list = _rows;

    if (_filter == 1) list = list.where((r) => (r['tipo'] ?? '').toString().toLowerCase().contains('riego'));
    if (_filter == 2) list = list.where((r) => (r['tipo'] ?? '').toString().toLowerCase().contains('diagn'));

    if (_query.isNotEmpty) {
      list = list.where((r) {
        final id = (r['id'] ?? '').toString().toLowerCase();
        final tipo = (r['tipo'] ?? '').toString().toLowerCase();
        final valor = (r['valor'] ?? '').toString().toLowerCase();
        final fecha = (r['fecha'] ?? '').toString().toLowerCase();
        return id.contains(_query) || tipo.contains(_query) || valor.contains(_query) || fecha.contains(_query);
      });
    }

    final out = list.toList();
    // más recientes primero
    out.sort((a, b) => (b['fecha'] as String).compareTo(a['fecha'] as String));
    return out;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F5),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 50, 20, 18),
              decoration: BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [primary, primaryLight]),
                borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(32), bottomRight: Radius.circular(32)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.menu, color: Colors.white, size: 28),
                      const Spacer(),
                      CircleAvatar(radius: 22, backgroundColor: Colors.white, child: Icon(Icons.receipt_long, color: accent, size: 26)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('Registros', style: TextStyle(color: Colors.white.withOpacity(0.92), fontSize: 14, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  const Text(
                    'Historial del invernadero',
                    style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 14),

                  // Search
                  _searchBar(),
                ],
              ),
            ),
          ),

          // filtros
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: SizedBox(
                height: 46,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _filterChip(label: 'Todos', icon: Icons.list, selected: _filter == 0, onTap: () => setState(() => _filter = 0)),
                    const SizedBox(width: 10),
                    _filterChip(label: 'Riego', icon: Icons.water_drop, selected: _filter == 1, onTap: () => setState(() => _filter = 1)),
                    const SizedBox(width: 10),
                    _filterChip(label: 'Diagnóstico', icon: Icons.bug_report, selected: _filter == 2, onTap: () => setState(() => _filter = 2)),
                  ],
                ),
              ),
            ),
          ),

          // tabla
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
              child: RecordsTable(rows: _filtered),
            ),
          ),
        ],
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
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HorariosRiegoPage(service: HorarioRiegoService())));
              break;
            case 5:
              // ya estamos aquí
              break;
          }
        },
      ),
    );
  }

  Widget _searchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.35)),
      ),
      child: Row(
        children: [
          const Icon(Icons.search, color: Colors.black54),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _searchCtrl,
              decoration: const InputDecoration(
                hintText: 'Buscar por tipo, fecha, valor...',
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          if (_query.isNotEmpty)
            IconButton(
              onPressed: () => _searchCtrl.clear(),
              icon: const Icon(Icons.close, size: 18),
              splashRadius: 18,
            ),
        ],
      ),
    );
  }

  Widget _filterChip({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? accent : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? accent : Colors.black.withOpacity(0.08)),
          boxShadow: selected
              ? [BoxShadow(color: accent.withOpacity(0.18), blurRadius: 10, offset: const Offset(0, 6))]
              : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: selected ? Colors.white : accent),
            const SizedBox(width: 8),
            Text(label, style: TextStyle(color: selected ? Colors.white : accent, fontWeight: FontWeight.w900)),
          ],
        ),
      ),
    );
  }
}
