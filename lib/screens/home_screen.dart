import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';

import '../models/diagnosis.dart';
import 'diagnosis_detail_screen.dart';
import 'new_diagnosis_sheet.dart';
import 'control_screen.dart';
import 'cosechas_page.dart';
import 'horarios_riego_page.dart';
import 'dashboard_page.dart';
import 'registros_page.dart';
import '../services/horario_riego_service.dart';
import 'widgets/app_submenu.dart';

// Widgets locales
import 'widgets/category_chip.dart';
import 'widgets/search_bar.dart';
import 'widgets/diagnosis_card.dart';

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
  int _selectedCategory = 0;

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
    var list = _items;
    if (_query.isNotEmpty) {
      list = list.where((d) => d.title.toLowerCase().contains(_query)).toList();
    }
    return list;
  }

  Future<void> _nuevoDiagnostico() async {
    final xfile = await _picker.pickImage(source: ImageSource.camera, imageQuality: 85);
    if (xfile == null) return;

    final data = await showModalBottomSheet<NewDiagnosisData>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: NewDiagnosisSheet(imagePath: xfile.path),
      ),
    );

    if (data == null) return;

    final d = Diagnosis(
      id: const Uuid().v4(),
      title: 'Diagnóstico ${_items.length + 1}',
      createdAt: DateTime.now(),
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
    final primary = const Color(0xFF8BC68A);
    final primaryLight = const Color(0xFFAEDFB2);
    final accent = const Color(0xFF6AA56A);

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 50, 20, 24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [primary, primaryLight],
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.menu, color: Colors.white, size: 28),
                      const Spacer(),
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: Colors.white,
                        child: Icon(Icons.eco, color: accent, size: 26),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    "Bienvenido de nuevo",
                    style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 14),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    "¡Encuentra tus diagnósticos!",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 18),
                  AppSearchBar(
                    controller: _searchCtrl,
                    onClear: () => _searchCtrl.clear(),
                    hint: 'Buscar diagnóstico...',
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Categorías',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: accent),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 48,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        const SizedBox(width: 4),
                        CategoryChip(
                          icon: Icons.eco,
                          label: 'Todos',
                          selected: _selectedCategory == 0,
                          onTap: () => setState(() => _selectedCategory = 0),
                        ),
                        CategoryChip(
                          icon: Icons.bug_report,
                          label: 'Plagas',
                          selected: _selectedCategory == 1,
                          onTap: () => setState(() => _selectedCategory = 1),
                        ),
                        CategoryChip(
                          icon: Icons.grass,
                          label: 'Crecimiento',
                          selected: _selectedCategory == 2,
                          onTap: () => setState(() => _selectedCategory = 2),
                        ),
                        CategoryChip(
                          icon: Icons.water_drop,
                          label: 'Riego',
                          selected: _selectedCategory == 3,
                          onTap: () => setState(() => _selectedCategory = 3),
                        ),
                        const SizedBox(width: 4),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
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
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
              sliver: SliverList.separated(
                itemCount: _filtered.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, i) {
                  final d = _filtered[i];
                  return DiagnosisCard(
                    d: d,
                    index: i,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => DiagnosisDetailScreen(d: d)),
                    ),
                    onDelete: () => _deleteItem(d),
                    onShare: () => ScaffoldMessenger.of(context)
                        .showSnackBar(const SnackBar(content: Text('Compartir (pendiente)'))),
                  );
                },
              ),
            ),
        ],
      ),
      floatingActionButton: Animate(
        effects: [
          ScaleEffect(begin: const Offset(0.95, 0.95), end: const Offset(1, 1), duration: 250.ms),
        ],
        child: FloatingActionButton.extended(
          onPressed: _nuevoDiagnostico,
          icon: const Icon(Icons.add_a_photo),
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
              break; // ya estamos en inicio
            case 1:
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => const DashboardPage()));
              setState(() => _tabIndex = 0);
              break;
            case 2:
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CosechasPage()));
              setState(() => _tabIndex = 0);
              break;
            case 3:
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ControlScreen()));
              setState(() => _tabIndex = 0);
              break;
            case 4:
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => HorariosRiegoPage(service: HorarioRiegoService())));
              setState(() => _tabIndex = 0);
              break;
            case 5:
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RegistrosPage()));
              setState(() => _tabIndex = 0);
              break;
          }
        },
      ),
    );
  }
}
