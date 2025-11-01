import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_slidable/flutter_slidable.dart'; // <- corregido
import 'package:badges/badges.dart' as badges;
import 'package:intl/intl.dart';
import '../models/diagnosis.dart';
import 'diagnosis_detail_screen.dart';
import 'new_diagnosis_sheet.dart';
import 'control_screen.dart'; // <--- NUEVO


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _picker = ImagePicker();
  final _items = <Diagnosis>[];
  final _fmt = DateFormat('dd/MM/yyyy HH:mm');

  final _searchCtrl = TextEditingController();
  String _query = '';
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(() {
      setState(() => _query = _searchCtrl.text.trim().toLowerCase());
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Diagnosis> get _filtered {
    if (_query.isEmpty) return _items;
    return _items.where((d) => d.title.toLowerCase().contains(_query)).toList();
  }

  Future<void> _newDiagnosis() async {
    final xfile = await _picker.pickImage(source: ImageSource.camera, imageQuality: 85);
    if (xfile == null) return;

    // Abrir formulario en bottom sheet
    final data = await showModalBottomSheet<NewDiagnosisData>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (_) => Padding(
        // Para que el sheet “salte” por encima del teclado
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: NewDiagnosisSheet(imagePath: xfile.path),
      ),
    );

    if (data == null) return; // canceló

    final d = Diagnosis(
      id: const Uuid().v4(),
      title: 'Diagnóstico ${_items.length + 1}',
      createdAt: DateTime.now(), // fecha automática
      imagePath: xfile.path,
      score: _fakeScore(),
      userName: data.userName,
      plantType: data.plantType,
      pestType: data.pestType,
      notes: null,
    );

    setState(() => _items.insert(0, d));

    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DiagnosisDetailScreen(d: d)),
    );
  }

  double _fakeScore() => (DateTime.now().microsecondsSinceEpoch % 100) / 100.0;

  void _deleteItem(Diagnosis d) {
    setState(() => _items.removeWhere((e) => e.id == d.id));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Eliminado: ${d.title}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // HEADER compacto con gradiente + ícono nature
          SliverAppBar(
            pinned: true,
            expandedHeight: 96,
            collapsedHeight: 64,
            backgroundColor: cs.surface,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 16, bottom: 12, right: 16),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: cs.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.eco, color: cs.onPrimaryContainer, size: 18),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Diagnósticos',
                    style: TextStyle(
                      color: cs.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  // (contador removido a petición)
                ],
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [cs.primaryContainer, cs.secondaryContainer],
                  ),
                ),
              ),
            ),
          ),

          // SEARCH debajo del header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
              child: _SearchBar(
                controller: _searchCtrl,
                onClear: () => _searchCtrl.clear(),
              ),
            ),
          ),

          // Lista
          if (_filtered.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Animate(
                  effects: [
                    FadeEffect(duration: 350.ms),
                    MoveEffect(begin: const Offset(0, 8), end: const Offset(0, 0), duration: 350.ms),
                  ],
                  child: Text(
                    _items.isEmpty
                        ? 'Aún no hay diagnósticos.\nToca “Nuevo” para crear uno.'
                        : 'Sin resultados para “$_query”.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
              sliver: SliverList.separated(
                itemCount: _filtered.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, i) {
                  final d = _filtered[i];
                  return _DiagnosisCard(
                    d: d,
                    index: i,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => DiagnosisDetailScreen(d: d)),
                    ),
                    onDelete: () => _deleteItem(d),
                  );
                },
              ),
            ),
        ],
      ),

      // FAB
      floatingActionButton: Animate(
        effects: [
          ScaleEffect(begin: const Offset(0.9, 0.9), end: const Offset(1, 1), duration: 250.ms),
        ],
        child: FloatingActionButton.extended(
          onPressed: _newDiagnosis,
          icon: const Icon(Icons.add_a_photo),
          label: const Text('Nuevo'),
        ),
      ),

     // Bottom Navigation
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) {
          setState(() => _tabIndex = i);
          if (i == 1) {
            // Abrir la página de Control
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ControlScreen()),
            );
            // Si no quieres que quede seleccionada la pestaña 1:
            setState(() => _tabIndex = 0);
          } else if (i == 2) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Ajustes (próximamente)')),
            );
          }
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.list_alt), label: 'Inicio'),
          // Cambiamos Stats -> Control
          NavigationDestination(icon: Icon(Icons.tune), label: 'Control'),
          NavigationDestination(icon: Icon(Icons.settings), label: 'Ajustes'),
        ],
      ),
    );
  }
}

/// SearchBar pill
class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onClear;
  const _SearchBar({required this.controller, required this.onClear});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: cs.outlineVariant.withOpacity(0.6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(width: 12),
          Icon(Icons.search, color: cs.outline),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: controller,
              decoration: const InputDecoration(
                hintText: 'Buscar diagnóstico…',
                border: InputBorder.none,
              ),
              textInputAction: TextInputAction.search,
            ),
          ),
          if (controller.text.isNotEmpty)
            IconButton(
              onPressed: onClear,
              icon: Icon(Icons.close, color: cs.outline),
              tooltip: 'Limpiar',
            ),
        ],
      ),
    );
  }
}

/// Card de diagnóstico con estética “nature” y animaciones
class _DiagnosisCard extends StatelessWidget {
  final Diagnosis d;
  final int index;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  const _DiagnosisCard({
    required this.d,
    required this.index,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final scorePct = (d.score * 100).round();
    final scoreColor = d.score >= 0.7 ? cs.tertiary : (d.score >= 0.4 ? cs.primary : cs.error);

    final card = Animate(
      effects: [
        FadeEffect(duration: 220.ms, delay: (index * 40).ms),
        MoveEffect(begin: const Offset(0, 8), end: const Offset(0, 0), duration: 220.ms),
      ],
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [cs.surface, cs.surfaceVariant.withOpacity(0.7)],
          ),
          border: Border.all(color: cs.outlineVariant.withOpacity(0.6)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // Miniatura con borde redondo
                Hero(
                  tag: d.id,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      File(d.imagePath),
                      width: 70,
                      height: 70,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Texto
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(d.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              )),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(Icons.calendar_today, size: 14, color: cs.outline),
                          const SizedBox(width: 4),
                          Text(
                            DateFormat('dd/MM/yyyy HH:mm').format(d.createdAt),
                            style: TextStyle(color: cs.outline),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(Icons.eco, size: 14, color: cs.primary),
                          const SizedBox(width: 4),
                          Text(
                            'Score: ${d.score.toStringAsFixed(2)}',
                            style: TextStyle(color: cs.primary),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Badge de score
                badges.Badge(
                  position: badges.BadgePosition.topEnd(top: -8, end: -6),
                  badgeStyle: badges.BadgeStyle(
                    badgeColor: scoreColor,
                    elevation: 0,
                  ),
                  badgeContent: Text(
                    '$scorePct',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                  child: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return Slidable(
      key: ValueKey(d.id),
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        extentRatio: 0.40,
        children: [
          SlidableAction(
            onPressed: (_) => onDelete(),
            backgroundColor: cs.errorContainer,
            foregroundColor: cs.onErrorContainer,
            icon: Icons.delete,
            label: 'Eliminar',
            borderRadius: BorderRadius.circular(12),
          ),
          SlidableAction(
            onPressed: (_) => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Compartir (por implementar)')),
            ),
            backgroundColor: cs.primaryContainer,
            foregroundColor: cs.onPrimaryContainer,
            icon: Icons.share,
            label: 'Compartir',
            borderRadius: BorderRadius.circular(12),
          ),
        ],
      ),
      child: card,
    );
  }
}
