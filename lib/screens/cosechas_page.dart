import 'package:flutter/material.dart';
import '../models/cosecha.dart';
import '../services/cosecha_service.dart';

import 'control_screen.dart';
import 'home_screen.dart';
import 'horarios_riego_page.dart';
import '../services/horario_riego_service.dart';
import 'widgets/app_submenu.dart';
import 'dashboard_page.dart';
import 'registros_page.dart';

class CosechasPage extends StatefulWidget {
  const CosechasPage({super.key});

  @override
  State<CosechasPage> createState() => _CosechasPageState();
}

class _CosechasPageState extends State<CosechasPage> {
  late Future<List<Cosecha>> _cosechasFuture;

  int _tabIndex = 2;
  int _categoria = 0;

  final TextEditingController _searchCtrl = TextEditingController();
  String _query = "";

  // Paleta “naturaleza” consistente con tu dashboard
  final Color bg = const Color(0xFFF4F6F5);
  final Color card = Colors.white;
  final Color border = const Color(0xFFE5E7EB);

  final Color verdeSuave = const Color(0xFFAEDFB2);
  final Color verdeFuerte = const Color(0xFF6AA56A); // acento principal (más “premium”)
  final Color verdeHeader = const Color(0xFF8BC68A);

  int _totales = 0;
  int _activas = 0;
  int _finalizadas = 0;

  @override
  void initState() {
    super.initState();
    _load();
    _searchCtrl.addListener(() {
      setState(() => _query = _searchCtrl.text.trim().toLowerCase());
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _load() {
    _cosechasFuture = CosechaApi.listCosechas({
      "page": 1,
      "pageSize": 200,
    }).then((data) {
      _totales = data.length;
      _activas = data.where((c) => c.estado.toLowerCase().contains("act")).length;
      _finalizadas = data.where((c) {
        final e = c.estado.toLowerCase();
        return e.contains("fin") || e.contains("term");
      }).length;
      return data;
    }).catchError((e) {
      _totales = _activas = _finalizadas = 0;
      throw Exception("Error de conexión a API: $e");
    });

    setState(() {});
  }

  static String _fmtDate(DateTime d) =>
      "${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}";

  // ===== UI helpers =====

  Widget _filterChip(String label, IconData icon, int id) {
    final selected = _categoria == id;

    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: () => setState(() => _categoria = id),
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? verdeFuerte : card,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? Colors.transparent : border),
          boxShadow: selected
              ? [BoxShadow(color: verdeFuerte.withOpacity(0.18), blurRadius: 12, offset: const Offset(0, 8))]
              : [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 6))],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: selected ? Colors.white : verdeFuerte),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : Colors.black87,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _estadoColor(String estadoLower) {
    if (estadoLower.contains("act")) return verdeFuerte;
    if (estadoLower.contains("fin") || estadoLower.contains("term")) return Colors.blueGrey;
    return Colors.orange;
  }

  String _estadoLabel(String estado) {
    // Por si vienen variantes
    final e = estado.toLowerCase();
    if (e.contains("act")) return "ACTIVA";
    if (e.contains("fin") || e.contains("term")) return "FINALIZADA";
    if (e.contains("pau")) return "PAUSADA";
    return estado.toUpperCase();
  }

  Widget _estadoPill(String estado) {
    final lower = estado.toLowerCase();
    final color = _estadoColor(lower);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withOpacity(0.20)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(
            _estadoLabel(estado),
            style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(Cosecha c) {
    final lower = c.estado.toLowerCase();
    final bool activa = lower.contains("act");

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        // Mantengo tu funcionalidad: por ahora solo “ver detalles”.
        // Si luego tienes un detail page, lo conectamos aquí.
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: border),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 12, offset: const Offset(0, 8))],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // avatar icon
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: (activa ? verdeFuerte : Colors.blueGrey).withOpacity(0.10),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.local_florist,
                size: 26,
                color: activa ? verdeFuerte : Colors.blueGrey,
              ),
            ),
            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // title + pill
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          c.nombre,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 10),
                      _estadoPill(c.estado),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // meta row
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      _metaChip(Icons.numbers, 'Hidro #${c.hidroponicoId}'),
                      _metaChip(Icons.grid_view_rounded, 'Cant ${c.cantidad}'),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // dates
                  Row(
                    children: [
                      Icon(Icons.date_range, size: 16, color: Colors.grey.shade700),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          "Inicio ${_fmtDate(c.fechaInicio)} · Fin ${_fmtDate(c.fechaFin)}",
                          style: TextStyle(color: Colors.grey.shade700, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),

                  if (c.observaciones != null && c.observaciones!.trim().isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      c.observaciones!.trim(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.grey.shade700),
                    ),
                  ],

                  const SizedBox(height: 12),

                  // action row
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                        decoration: BoxDecoration(
                          color: verdeFuerte.withOpacity(0.10),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: verdeFuerte.withOpacity(0.20)),
                        ),
                        child: Text(
                          "Ver detalles",
                          style: TextStyle(color: verdeFuerte, fontWeight: FontWeight.w800),
                        ),
                      ),
                      const Spacer(),
                      Icon(Icons.chevron_right, color: Colors.grey.shade600),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metaChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.grey.shade700),
          const SizedBox(width: 6),
          Text(text, style: TextStyle(color: Colors.grey.shade800, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _statCard(String title, int value, IconData icon, Color iconColor) {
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
            Text(title, style: TextStyle(color: Colors.grey.shade800, fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text("registros", style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
          ],
        ),
      ),
    );
  }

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
                hintText: "Buscar cosecha...",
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

  // ===== Screen =====

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: CustomScrollView(
        slivers: [
          // ===== Header =====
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
                      const Icon(Icons.agriculture, color: Colors.white, size: 28),
                      const Spacer(),
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: Colors.white,
                        child: Icon(Icons.eco, color: verdeFuerte, size: 26),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    "Control y seguimiento del invernadero",
                    style: TextStyle(color: Colors.white.withOpacity(0.92), fontSize: 14),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    "Cosechas",
                    style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _statCard("Totales", _totales, Icons.eco, verdeFuerte),
                      _statCard("Activa", _activas, Icons.sunny, Colors.orange),
                      _statCard("Finalizada", _finalizadas, Icons.check_circle, Colors.blueGrey),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _searchBox(),
                ],
              ),
            ),
          ),

          // ===== Filters =====
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: SizedBox(
                height: 52,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _filterChip("Todas", Icons.apps, 0),
                    _filterChip("Activas", Icons.eco, 1),
                    _filterChip("Finalizadas", Icons.check_circle, 2),
                  ],
                ),
              ),
            ),
          ),

          // ===== List =====
          SliverToBoxAdapter(
            child: FutureBuilder<List<Cosecha>>(
              future: _cosechasFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.all(26),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                if (snapshot.hasError) {
                  return Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: Column(
                        children: [
                          Text(
                            "Error al cargar:\n${snapshot.error}",
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey.shade800, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 12),
                          FilledButton.tonal(
                            onPressed: _load,
                            child: const Text("Reintentar"),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final data = snapshot.data ?? [];
                if (data.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: Column(
                        children: [
                          Text("No hay cosechas registradas", style: TextStyle(color: Colors.grey.shade800, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 12),
                          FilledButton.tonal(onPressed: _load, child: const Text("Reintentar")),
                        ],
                      ),
                    ),
                  );
                }

                List<Cosecha> cosechas = data;

                if (_categoria == 1) {
                  cosechas = cosechas.where((c) => c.estado.toLowerCase().contains("act")).toList();
                } else if (_categoria == 2) {
                  cosechas = cosechas.where((c) {
                    final e = c.estado.toLowerCase();
                    return e.contains("fin") || e.contains("term");
                  }).toList();
                }

                if (_query.isNotEmpty) {
                  cosechas = cosechas.where((c) => c.nombre.toLowerCase().contains(_query)).toList();
                }

                if (cosechas.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: Column(
                        children: [
                          Text("No hay resultados con esos filtros", style: TextStyle(color: Colors.grey.shade800, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 12),
                          FilledButton.tonal(onPressed: _load, child: const Text("Reintentar")),
                        ],
                      ),
                    ),
                  );
                }

                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                  child: Column(
                    children: cosechas.map(_buildCard).toList(),
                  ),
                );
              },
            ),
          ),
        ],
      ),

      // ===== Submenu =====
      bottomNavigationBar: AppSubmenu(
        selectedIndex: _tabIndex,
        accent: verdeFuerte,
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
              // ya estamos en Cosechas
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
