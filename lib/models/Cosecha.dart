class Cosecha {
  final int id;
  final String nombre;
  final DateTime fechaInicio;
  final DateTime fechaFin;
  final String estado;
  final int cantidad;
  final int hidroponicoId;
  final String? observaciones;

  Cosecha({
    required this.id,
    required this.nombre,
    required this.fechaInicio,
    required this.fechaFin,
    required this.estado,
    required this.cantidad,
    required this.hidroponicoId,
    this.observaciones,
  });

  static DateTime? _tryParseDate(dynamic v) {
    if (v == null) return null;
    if (v is DateTime) return v;

    if (v is int) {
      return v > 10000000000
          ? DateTime.fromMillisecondsSinceEpoch(v)
          : DateTime.fromMillisecondsSinceEpoch(v * 1000);
    }

    if (v is String) {
      final s = v.trim();

      // /Date(1700000000000)/ (estilo .NET viejo)
      final m = RegExp(r'\/Date\((\-?\d+)(?:[+-]\d+)?\)\/').firstMatch(s);
      if (m != null) {
        final ms = int.tryParse(m.group(1) ?? '');
        if (ms != null) return DateTime.fromMillisecondsSinceEpoch(ms);
      }

      // ISO
      try {
        return DateTime.parse(s);
      } catch (_) {}

      // dd/MM/yyyy o dd-MM-yyyy
      final dm = RegExp(r'^(\d{1,2})[\/\-](\d{1,2})[\/\-](\d{4})$').firstMatch(s);
      if (dm != null) {
        return DateTime(
          int.parse(dm.group(3)!),
          int.parse(dm.group(2)!),
          int.parse(dm.group(1)!),
        );
      }
    }
    return null;
  }

  factory Cosecha.fromJson(Map<String, dynamic> json) {
    // Normaliza llaves a String
    final Map<String, dynamic> m = {};
    json.forEach((k, v) => m[k.toString()] = v);

    int parseInt(dynamic v) {
      if (v == null) return 0;
      if (v is int) return v;
      if (v is num) return v.toInt();
      if (v is String) return int.tryParse(v) ?? 0;
      return 0;
    }

    // 🔥 IMPORTANTE: tu API manda NombreZafra, no "nombre"
    final id = parseInt(m['id'] ?? m['Id'] ?? m['ID']);
    final nombre = (m['nombre'] ??
            m['Nombre'] ??
            m['NombreZafra'] ??
            m['nombreZafra'] ??
            '')
        .toString();

    final fInicio =
        _tryParseDate(m['fechaInicio'] ?? m['FechaInicio'] ?? m['startDate']) ??
            DateTime.now();

    final fFin =
        _tryParseDate(m['fechaFin'] ?? m['FechaFin'] ?? m['endDate']) ??
            fInicio;

    final estado = (m['estado'] ?? m['Estado'] ?? 'ACTIVA').toString();

    // ⚠️ Tu DTO no incluye "Cantidad" en el select del controller.
    // Por eso aquí queda 0 si no viene.
    final cantidad = parseInt(
      m['cantidad'] ??
          m['Cantidad'] ??
          m['CantidadBandejas'] ??
          m['cantidadBandejas'] ??
          0,
    );

    final hidroponicoId = parseInt(
      m['hidroponicoId'] ?? m['HidroponicoId'] ?? m['hidroponico_id'],
    );

    final observaciones = (m['observaciones'] ?? m['Observaciones'])?.toString();

    return Cosecha(
      id: id,
      nombre: nombre,
      fechaInicio: fInicio,
      fechaFin: fFin,
      estado: estado,
      cantidad: cantidad,
      hidroponicoId: hidroponicoId,
      observaciones: observaciones,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        // Tu API espera NombreZafra al crear/editar (dto). Mantengo ambos por compatibilidad:
        'nombre': nombre,
        'nombreZafra': nombre,
        'fechaInicio': fechaInicio.toIso8601String(),
        'fechaFin': fechaFin.toIso8601String(),
        'estado': estado,
        'cantidad': cantidad,
        'hidroponicoId': hidroponicoId,
        'observaciones': observaciones,
      };
}
