import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class NewDiagnosisData {
  final String userName;
  final String plantType;
  final String pestType;

  NewDiagnosisData({
    required this.userName,
    required this.plantType,
    required this.pestType,
  });
}

/// Hoja inferior con formulario para completar datos del diagnóstico.
/// Retorna un NewDiagnosisData si el usuario pulsa "Guardar", o null si cancela.
class NewDiagnosisSheet extends StatefulWidget {
  final String imagePath; // por si quieres mostrar miniatura más adelante

  const NewDiagnosisSheet({super.key, required this.imagePath});

  @override
  State<NewDiagnosisSheet> createState() => _NewDiagnosisSheetState();
}

class _NewDiagnosisSheetState extends State<NewDiagnosisSheet> {
  final _formKey = GlobalKey<FormState>();
  final _userCtrl = TextEditingController();
  final _plantCtrl = TextEditingController();
  final _pestCtrl = TextEditingController();

  bool _submitting = false;

  @override
  void dispose() {
    _userCtrl.dispose();
    _plantCtrl.dispose();
    _pestCtrl.dispose();
    super.dispose();
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    await Future.delayed(const Duration(milliseconds: 250)); // micro feedback
    if (!mounted) return;
    Navigator.of(context).pop(NewDiagnosisData(
      userName: _userCtrl.text.trim(),
      plantType: _plantCtrl.text.trim(),
      pestType: _pestCtrl.text.trim(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return SafeArea(
      child: Animate(
        effects: [
          FadeEffect(duration: 220.ms),
          MoveEffect(begin: const Offset(0, 12), end: const Offset(0, 0), duration: 220.ms),
        ],
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min, // se adapta al contenido
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: cs.outlineVariant,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.eco, color: cs.primary),
                    const SizedBox(width: 8),
                    Text('Nuevo diagnóstico',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            )),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Cerrar',
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Usuario
                _AnimatedField(
                  controller: _userCtrl,
                  label: 'Usuario',
                  icon: Icons.person,
                  hint: 'Ej. Juan Pérez',
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Ingresa el usuario' : null,
                ),
                const SizedBox(height: 10),

                // Tipo de planta
                _AnimatedField(
                  controller: _plantCtrl,
                  label: 'Tipo de planta',
                  icon: Icons.local_florist,
                  hint: 'Ej. Tomate, Maíz, Café…',
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Ingresa la planta' : null,
                ),
                const SizedBox(height: 10),

                // Tipo de plaga
                _AnimatedField(
                  controller: _pestCtrl,
                  label: 'Tipo de plaga',
                  icon: Icons.bug_report,
                  hint: 'Ej. Pulgón, Roya, Minador…',
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Ingresa la plaga' : null,
                ),

                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _submitting ? null : () => Navigator.pop(context, null),
                        icon: const Icon(Icons.cancel),
                        label: const Text('Cancelar'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _submitting ? null : _submit,
                        icon: _submitting
                            ? const SizedBox(
                                width: 18, height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.save),
                        label: const Text('Guardar'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Campo de texto con animación sutil y estética "pill"
class _AnimatedField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final String? Function(String?)? validator;

  const _AnimatedField({
    required this.controller,
    required this.label,
    required this.icon,
    required this.hint,
    this.validator,
  });

  @override
  State<_AnimatedField> createState() => _AnimatedFieldState();
}

class _AnimatedFieldState extends State<_AnimatedField> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Focus(
      onFocusChange: (f) => setState(() => _focused = f),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: _focused ? cs.primary : cs.outlineVariant,
            width: _focused ? 1.5 : 1.0,
          ),
          boxShadow: _focused
              ? [
                  BoxShadow(
                    color: cs.primary.withOpacity(0.15),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Row(
          children: [
            Icon(widget.icon, color: _focused ? cs.primary : cs.outline),
            const SizedBox(width: 8),
            Expanded(
              child: TextFormField(
                controller: widget.controller,
                decoration: InputDecoration(
                  labelText: widget.label,
                  hintText: widget.hint,
                  border: InputBorder.none,
                ),
                validator: widget.validator,
                textInputAction: TextInputAction.next,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
