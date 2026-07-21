import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:badges/badges.dart' as badges;
import 'package:flutter_slidable/flutter_slidable.dart';
import '../../models/diagnosis.dart';

class DiagnosisCard extends StatelessWidget {
  final Diagnosis d;
  final int index;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback? onShare;

  const DiagnosisCard({
    super.key,
    required this.d,
    required this.index,
    required this.onTap,
    required this.onDelete,
    this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    final scorePct = (d.score * 100).round();
    final scoreColor = d.score >= 0.7
        ? Colors.green
        : (d.score >= 0.4 ? Colors.orange : Colors.red);

    final card = Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 6)),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Hero(
                tag: d.id,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: d.imagePath != null && d.imagePath!.isNotEmpty
                      ? Image.file(File(d.imagePath!), width: 70, height: 70, fit: BoxFit.cover)
                      : Container(
                          width: 70,
                          height: 70,
                          color: Colors.grey.shade100,
                          child: Icon(Icons.image_not_supported, color: Colors.grey.shade400),
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      d.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.calendar_today, size: 14, color: Colors.grey.shade600),
                        const SizedBox(width: 6),
                        Text(DateFormat('dd/MM/yyyy HH:mm').format(d.createdAt),
                            style: TextStyle(color: Colors.grey.shade600)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.eco, size: 16, color: Colors.green),
                        const SizedBox(width: 6),
                        Text('Score: ${d.score.toStringAsFixed(2)}', style: const TextStyle(color: Colors.green)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              badges.Badge(
                position: badges.BadgePosition.topEnd(top: -8, end: -6),
                badgeStyle: badges.BadgeStyle(
                  badgeColor: scoreColor,
                  elevation: 0,
                ),
                badgeContent: Text('$scorePct',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.chevron_right, color: Colors.white),
                ),
              ),
            ],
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
            backgroundColor: Colors.red.shade600,
            foregroundColor: Colors.white,
            icon: Icons.delete,
            label: 'Eliminar',
            borderRadius: BorderRadius.circular(12),
          ),
          SlidableAction(
            onPressed: (_) {
              if (onShare != null) onShare!();
            },
            backgroundColor: Colors.green.shade600,
            foregroundColor: Colors.white,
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
