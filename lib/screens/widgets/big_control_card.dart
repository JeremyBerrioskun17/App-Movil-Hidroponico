import 'package:flutter/material.dart';
import 'sparkline_chart.dart';  // lo crearás en la siguiente parte

class BigControlCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool value;
  final bool loading;
  final ValueChanged<bool> onChanged;

  /// Datos para el gráfico sparkline
  final List<double> activityValues;

  const BigControlCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.value,
    required this.loading,
    required this.onChanged,
    required this.activityValues,
  });

  @override
  State<BigControlCard> createState() => _BigControlCardState();
}

class _BigControlCardState extends State<BigControlCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _anim;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();

    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );

    _scale = Tween<double>(begin: 0.92, end: 1.0)
        .animate(CurvedAnimation(parent: _anim, curve: Curves.easeOut));

    _anim.forward();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  Color _statusColor(bool active) =>
      active ? Colors.green.shade500 : Colors.grey.shade400;

  String _statusText(bool active) => active ? "Activo" : "Inactivo";

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: Colors.black12.withOpacity(0.05),
              blurRadius: 18,
              spreadRadius: 1,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                // Ícono
                CircleAvatar(
                  radius: 32,
                  backgroundColor: widget.color.withOpacity(.15),
                  child: Icon(widget.icon, size: 36, color: widget.color),
                ),
                const SizedBox(width: 20),

                // Texto
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.subtitle,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),

                // Switch
                Switch.adaptive(
                  value: widget.value,
                  onChanged: widget.loading ? null : widget.onChanged,
                ),
              ],
            ),

            const SizedBox(height: 18),

            // Indicador de estado avanzado
            Align(
              alignment: Alignment.centerLeft,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _statusColor(widget.value).withOpacity(.15),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      widget.value ? Icons.check_circle : Icons.circle,
                      color: _statusColor(widget.value),
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _statusText(widget.value),
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: _statusColor(widget.value),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Sparkline chart
            SizedBox(
              height: 60,
              child: SparklineChart(
                values: widget.activityValues,
                color: widget.color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
