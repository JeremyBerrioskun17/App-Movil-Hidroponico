import 'package:flutter/material.dart';
import '../models/horario_riego.dart';

class NewHorarioSheet extends StatefulWidget {
  final void Function(HorarioRiego) onCreate;

  const NewHorarioSheet({super.key, required this.onCreate});

  @override
  State<NewHorarioSheet> createState() => _NewHorarioSheetState();
}

class _NewHorarioSheetState extends State<NewHorarioSheet> {
  final _formKey = GlobalKey<FormState>();

  int _diaSemana = 1;
  String _nombreDia = 'Lunes';
  TimeOfDay _hora = const TimeOfDay(hour: 7, minute: 0);
  int _duracion = 10;

  /// ✅ Backend espera: "M" o "S"
  String _unidad = 'M';

  // Paleta clara natural
  final Color bg = Colors.white;
  final Color border = const Color(0xFFE5E7EB);
  final Color accent = const Color(0xFF6AA56A);
  final Color soft = const Color(0xFFAEDFB2);

  Future<void> _pickTime() async {
    final t = await showTimePicker(context: context, initialTime: _hora);
    if (t != null) setState(() => _hora = t);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final hh = _hora.hour.toString().padLeft(2, '0');
    final mm = _hora.minute.toString().padLeft(2, '0');
    final horaStr = '$hh:$mm:00'; // ✅ HH:mm:ss

    final h = HorarioRiego(
      diaSemana: _diaSemana,
      nombreDia: _nombreDia,
      horaInicio: horaStr,
      duracionValor: _duracion,
      duracionUnidad: _unidad, // ✅ "M" o "S"
      activo: true,
    );

    widget.onCreate(h);
    Navigator.of(context).pop();
  }

  String _fmtTime(TimeOfDay t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Material(
        color: bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
        child: Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 14,
            bottom: 16 + MediaQuery.of(context).viewInsets.bottom,
          ),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ===== Handle =====
                  Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.10),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // ===== Header =====
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: accent.withOpacity(0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.water_drop, color: accent),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Nuevo horario',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Programa el riego por día y hora',
                              style: TextStyle(color: Colors.grey.shade700, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close),
                        tooltip: 'Cerrar',
                      )
                    ],
                  ),

                  const SizedBox(height: 14),

                  // ===== Card: Día =====
                  _sectionCard(
                    title: 'Día',
                    subtitle: 'Selecciona el día de ejecución',
                    child: DropdownButtonFormField<int>(
                      value: _diaSemana,
                      items: List.generate(7, (i) => i + 1)
                          .map(
                            (d) => DropdownMenuItem(
                              value: d,
                              child: Text(_dayName(d)),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setState(() {
                        _diaSemana = v!;
                        _nombreDia = _dayName(_diaSemana);
                      }),
                      decoration: _inputDecoration('Día de la semana', icon: Icons.calendar_month),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // ===== Card: Hora =====
                  _sectionCard(
                    title: 'Hora',
                    subtitle: 'Hora exacta en que iniciará',
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: _pickTime,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: border),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.schedule, color: accent),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _fmtTime(_hora),
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                              ),
                            ),
                            Text(
                              'Cambiar',
                              style: TextStyle(color: accent, fontWeight: FontWeight.w900),
                            )
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // ===== Card: Duración + Unidad =====
                  _sectionCard(
                    title: 'Duración',
                    subtitle: 'Cuánto tiempo estará activo el riego',
                    child: Row(
                      children: [
                        // Duración (number)
                        Expanded(
                          child: TextFormField(
                            initialValue: _duracion.toString(),
                            keyboardType: TextInputType.number,
                            decoration: _inputDecoration('Valor', icon: Icons.timelapse),
                            validator: (s) {
                              if (s == null || s.isEmpty) return 'Requerido';
                              final n = int.tryParse(s);
                              if (n == null || n <= 0) return 'Inválido';
                              return null;
                            },
                            onChanged: (s) => _duracion = int.tryParse(s) ?? _duracion,
                          ),
                        ),
                        const SizedBox(width: 12),

                        // Unidad (segmented)
                        Expanded(
                          child: _unitSegment(),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ===== Buttons =====
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.tonal(
                          onPressed: () => Navigator.of(context).pop(),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          child: const Text('Cancelar'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: _submit,
                          style: FilledButton.styleFrom(
                            backgroundColor: accent,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          child: const Text('Crear', style: TextStyle(fontWeight: FontWeight.w900)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _unitSegment() {
    // segmented “bonito” sin dependencias extras
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: soft.withOpacity(0.25),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          Expanded(
            child: _segBtn(
              selected: _unidad == 'M',
              label: 'Min',
              onTap: () => setState(() => _unidad = 'M'),
            ),
          ),
          Expanded(
            child: _segBtn(
              selected: _unidad == 'S',
              label: 'Seg',
              onTap: () => setState(() => _unidad = 'S'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _segBtn({required bool selected, required String label, required VoidCallback onTap}) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? accent : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : Colors.black87,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionCard({required String title, required String subtitle, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          Text(subtitle, style: TextStyle(color: Colors.grey.shade700, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String label, {IconData? icon}) {
    return InputDecoration(
      labelText: label,
      prefixIcon: icon != null ? Icon(icon, color: accent) : null,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: border)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: border)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: accent, width: 1.4)),
    );
  }

  String _dayName(int d) {
    const names = ['Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', 'Domingo'];
    return names[(d - 1) % 7];
  }
}
