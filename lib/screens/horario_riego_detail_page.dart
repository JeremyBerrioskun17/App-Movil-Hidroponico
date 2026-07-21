import 'package:flutter/material.dart';
import '../models/horario_riego.dart';
import '../services/horario_riego_service.dart';

class HorarioRiegoDetailPage extends StatefulWidget {
  final String dayName;
  final List<HorarioRiego> horarios;
  final HorarioRiegoService service;

  const HorarioRiegoDetailPage({
    super.key,
    required this.dayName,
    required this.horarios,
    required this.service,
  });

  @override
  State<HorarioRiegoDetailPage> createState() => _HorarioRiegoDetailPageState();
}

class _HorarioRiegoDetailPageState extends State<HorarioRiegoDetailPage> {
  late List<HorarioRiego> _items;
  bool _changed = false;

  final Color bg = const Color(0xFFF4F6F5);
  final Color border = const Color(0xFFE5E7EB);

  final Color primary = const Color(0xFF8BC68A);
  final Color primaryLight = const Color(0xFFAEDFB2);
  final Color accent = const Color(0xFF6AA56A);

  @override
  void initState() {
    super.initState();
    _items = List.from(widget.horarios)..sort((a, b) => a.horaInicio.compareTo(b.horaInicio));
  }

  Future<void> _toggleActivo(HorarioRiego h) async {
    if (h.id == null) return;
    try {
      final updated = HorarioRiego(
        id: h.id,
        diaSemana: h.diaSemana,
        nombreDia: h.nombreDia,
        horaInicio: h.horaInicio,
        duracionValor: h.duracionValor,
        duracionUnidad: h.duracionUnidad,
        activo: !h.activo,
      );

      await widget.service.update(h.id!, updated);

      setState(() {
        final idx = _items.indexWhere((e) => e.id == h.id);
        if (idx >= 0) _items[idx] = updated;
        _changed = true;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Future<void> _delete(HorarioRiego h) async {
    if (h.id == null) return;

    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Eliminar'),
        content: Text('¿Eliminar el horario ${_prettyTime(h.horaInicio)} del ${widget.dayName}?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(c).pop(false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.of(c).pop(true), child: const Text('Eliminar')),
        ],
      ),
    );

    if (ok ?? false) {
      try {
        await widget.service.delete(h.id!);
        setState(() {
          _items.removeWhere((e) => e.id == h.id);
          _changed = true;
        });
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Future<bool> _onWillPop() async {
    Navigator.of(context).pop(_changed);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: bg,
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: 175, // más compacto para evitar overflow
              backgroundColor: primary,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.of(context).pop(_changed),
              ),
              // ✅ NO ponemos el día aquí
              title: const Text(''),
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [primary, primaryLight],
                    ),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 56, 16, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // header row
                          Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.22),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white.withOpacity(0.35)),
                                ),
                                child: const Icon(Icons.water_drop, color: Colors.white),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Horarios de riego',
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.92),
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    // ✅ Día en grande (suficiente)
                                    Text(
                                      widget.dayName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 28,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          // ✅ sin pills/filtros para que no sobrecargue
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            if (_items.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    margin: const EdgeInsets.symmetric(horizontal: 18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: border),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 12,
                          offset: const Offset(0, 8),
                        )
                      ],
                    ),
                    child: Text(
                      'No hay horarios para ${widget.dayName}.',
                      style: Theme.of(context).textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                sliver: SliverList.separated(
                  itemCount: _items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, i) => _HorarioCardPro(
                    h: _items[i],
                    border: border,
                    accent: accent,
                    onToggle: () => _toggleActivo(_items[i]),
                    onDelete: () => _delete(_items[i]),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _prettyTime(String hhmmss) {
    if (hhmmss.length >= 5) return hhmmss.substring(0, 5);
    return hhmmss;
  }
}

class _HorarioCardPro extends StatelessWidget {
  final HorarioRiego h;
  final Color border;
  final Color accent;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const _HorarioCardPro({
    required this.h,
    required this.border,
    required this.accent,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final time = (h.horaInicio.length >= 5) ? h.horaInicio.substring(0, 5) : h.horaInicio;
    final unidad = (h.duracionUnidad.toUpperCase() == 'S') ? 'seg' : 'min';
    final dur = '${h.duracionValor} $unidad';

    final bool active = h.activo;

    final Color stateColor = active ? const Color(0xFF2E7D32) : Colors.grey.shade700;
    final Color stateBg = active ? const Color(0xFF8BC68A).withOpacity(0.18) : Colors.grey.withOpacity(0.14);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: stateBg,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.water_drop, color: stateColor, size: 26),
            ),
            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        time,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(width: 10),
                      _badge(
                        text: active ? 'Activo' : 'Inactivo',
                        fg: stateColor,
                        bg: stateBg,
                        icon: active ? Icons.check_circle : Icons.pause_circle,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _chip(icon: Icons.timer, text: dur),
                      _chip(icon: Icons.calendar_today, text: h.nombreDia),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(width: 10),

            Column(
              children: [
                Switch(
                  value: active,
                  activeColor: accent,
                  onChanged: (_) => onToggle(),
                ),
                const SizedBox(height: 4),
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: onDelete,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.red.withOpacity(0.18)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.delete_outline, size: 18, color: Colors.red),
                        SizedBox(width: 6),
                        Text('Borrar', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip({required IconData icon, required String text}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F6F5),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.black.withOpacity(0.06)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.black54),
          const SizedBox(width: 6),
          Text(text, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  Widget _badge({required String text, required Color fg, required Color bg, required IconData icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: fg.withOpacity(0.20)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 6),
          Text(text, style: TextStyle(color: fg, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}
