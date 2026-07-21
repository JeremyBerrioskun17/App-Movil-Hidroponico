import 'package:flutter/material.dart';

class RecordsTable extends StatelessWidget {
  final List<Map<String, dynamic>> rows;

  const RecordsTable({super.key, required this.rows});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: const [
            DataColumn(label: Text('ID')),
            DataColumn(label: Text('Fecha')),
            DataColumn(label: Text('Tipo')),
            DataColumn(label: Text('Valor')),
          ],
          rows: rows
              .map((r) => DataRow(cells: [
                    DataCell(Text('${r['id']}')),
                    DataCell(Text('${r['fecha']}')),
                    DataCell(Text('${r['tipo']}')),
                    DataCell(Text('${r['valor']}')),
                  ]))
              .toList(),
        ),
      ),
    );
  }
}
