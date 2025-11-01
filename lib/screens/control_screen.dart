import 'dart:async';
import 'package:flutter/material.dart';
import '../services/leds_api.dart';

class ControlScreen extends StatefulWidget {
  const ControlScreen({super.key});

  @override
  State<ControlScreen> createState() => _ControlScreenState();
}

class _ControlScreenState extends State<ControlScreen> {
  static const idLuces = 1;
  static const idBomba = 2;
  static const idVent  = 3;

  bool _luces = false;
  bool _bomba = false;
  bool _vent  = false;

  bool _loading = true;
  String? _error;

  Timer? _poll;

  @override
  void initState() {
    super.initState();
    _loadAll();
    // Poll suave para mantener estado en sync (cada 3s).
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
        LedsApi.getState(idLuces),
        LedsApi.getState(idBomba),
        LedsApi.getState(idVent),
      ]);
      if (!mounted) return;
      setState(() {
        _luces = r[0].on;
        _bomba = r[1].on;
        _vent  = r[2].on;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'No se pudo cargar el estado inicial.\n$e';
        _loading = false;
      });
    }
  }

  Future<void> _pullStates() async {
    try {
      final r = await Future.wait([
        LedsApi.getState(idLuces),
        LedsApi.getState(idBomba),
        LedsApi.getState(idVent),
      ]);
      if (!mounted) return;
      setState(() {
        _luces = r[0].on;
        _bomba = r[1].on;
        _vent  = r[2].on;
      });
    } catch (_) {
      // silencioso (mantén último estado)
    }
  }

  Future<void> _setOptimistic({
    required String nombre,
    required int id,
    required bool value,
    required void Function(bool) localSetter,
  }) async {
    final prev = switch (id) {
      idLuces => _luces,
      idBomba => _bomba,
      idVent  => _vent,
      _ => false,
    };

    localSetter(value); // optimista
    try {
      final r = await LedsApi.setState(id, value);
      if (!mounted) return;
      localSetter(r.on); // asegura estado final
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$nombre: ${r.on ? "encendido" : "apagado"}')),
      );
    } catch (e) {
      if (!mounted) return;
      localSetter(prev); // rollback
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error cambiando $nombre: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Control'),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: _loadAll,
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            if (_error != null)
              Card(
                color: cs.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(_error!, style: TextStyle(color: cs.onErrorContainer)),
                ),
              ),

            _ActuatorTile(
              icon: Icons.lightbulb,
              title: 'Luces',
              subtitle: 'Iluminación suplementaria',
              loading: _loading,
              value: _luces,
              onChanged: (v) => _setOptimistic(
                nombre: 'Luces',
                id: idLuces,
                value: v,
                localSetter: (x) => setState(() => _luces = x),
              ),
            ),
            const SizedBox(height: 8),

            _ActuatorTile(
              icon: Icons.water,
              title: 'Bomba',
              subtitle: 'Riego/recirculación',
              loading: _loading,
              value: _bomba,
              onChanged: (v) => _setOptimistic(
                nombre: 'Bomba',
                id: idBomba,
                value: v,
                localSetter: (x) => setState(() => _bomba = x),
              ),
            ),
            const SizedBox(height: 8),

            _ActuatorTile(
              icon: Icons.air,
              title: 'Ventilador',
              subtitle: 'Intercambio de aire',
              loading: _loading,
              value: _vent,
              onChanged: (v) => _setOptimistic(
                nombre: 'Ventilador',
                id: idVent,
                value: v,
                localSetter: (x) => setState(() => _vent = x),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActuatorTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool loading;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ActuatorTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.loading,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      elevation: 1.5,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: cs.primaryContainer,
          child: Icon(icon, color: cs.onPrimaryContainer),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle),
        trailing: Switch.adaptive(
          value: value,
          onChanged: loading ? null : onChanged,
        ),
      ),
    );
  }
}
