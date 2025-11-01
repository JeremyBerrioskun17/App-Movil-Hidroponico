import 'dart:io';
import 'package:flutter/material.dart';
import '../models/diagnosis.dart';

class DiagnosisDetailScreen extends StatelessWidget {
  final Diagnosis d;
  const DiagnosisDetailScreen({super.key, required this.d});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final scorePct = (d.score * 100).toStringAsFixed(0);
    final scoreColor = d.score >= 0.7
        ? cs.tertiary
        : (d.score >= 0.4 ? cs.primary : cs.error);

    return Scaffold(
      appBar: AppBar(
        title: Text(d.title),
        actions: [
          IconButton(
            tooltip: 'Compartir',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Compartir (por implementar)')),
              );
            },
            icon: const Icon(Icons.share),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          // Imagen + score
          Stack(
            children: [
              Hero(
                tag: d.id,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: AspectRatio(
                    aspectRatio: 4 / 3,
                    child: Image.file(
                      File(d.imagePath),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Colors.black.withOpacity(0.25)],
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 12,
                bottom: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: scoreColor,
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 10, offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.bar_chart, color: Colors.white, size: 18),
                      const SizedBox(width: 6),
                      Text('Score $scorePct%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          )),
                    ],
                  ),
                ),
              )
            ],
          ),

          const SizedBox(height: 16),

          _metaRow(context, Icons.calendar_today, 'Fecha', d.createdAt.toString()),
          const SizedBox(height: 10),
          _metaRow(context, Icons.person, 'Usuario', d.userName),
          const SizedBox(height: 10),
          _metaRow(context, Icons.local_florist, 'Tipo de planta', d.plantType),
          const SizedBox(height: 10),
          _metaRow(context, Icons.bug_report, 'Tipo de plaga', d.pestType),
          const SizedBox(height: 10),
          _metaRow(context, Icons.image, 'Ruta de imagen', d.imagePath),

          if (d.notes != null) ...[
            const SizedBox(height: 10),
            _metaRow(context, Icons.note_alt, 'Notas', d.notes!),
          ],

          const SizedBox(height: 20),

          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Recalcular (por implementar)')),
                    );
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Recalcular'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Añadir nota (por implementar)')),
                    );
                  },
                  icon: const Icon(Icons.edit_note),
                  label: const Text('Añadir nota'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metaRow(BuildContext context, IconData icon, String label, String value) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.outlineVariant.withOpacity(0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: cs.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: 4),
                Text(value, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
