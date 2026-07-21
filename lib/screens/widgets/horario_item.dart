import 'package:flutter/material.dart';
import '../../models/horario_riego.dart';

class HorarioItem extends StatelessWidget {
  final HorarioRiego horario;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const HorarioItem({super.key, required this.horario, this.onTap, this.onDelete});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        child: Text(horario.nombreDia.isNotEmpty ? horario.nombreDia[0] : '?'),
      ),
      title: Text('${horario.nombreDia} — ${horario.horaInicio}'),
      subtitle: Text('Duración: ${horario.duracionValor} ${horario.duracionUnidad}'),
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        Switch(value: horario.activo, onChanged: (_) => onTap?.call()),
        IconButton(
          icon: const Icon(Icons.delete_outline),
          onPressed: onDelete,
        ),
      ]),
      onTap: onTap,
    );
  }
}
