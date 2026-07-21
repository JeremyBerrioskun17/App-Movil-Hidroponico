class HorarioRiego {
  final int? id;
  final int diaSemana;
  final String nombreDia;
  final String horaInicio; // HH:mm
  final int duracionValor;
  final String duracionUnidad; // e.g. "min"
  final bool activo;

  HorarioRiego({
    this.id,
    required this.diaSemana,
    required this.nombreDia,
    required this.horaInicio,
    required this.duracionValor,
    required this.duracionUnidad,
    required this.activo,
  });

  factory HorarioRiego.fromJson(Map<String, dynamic> json) => HorarioRiego(
        id: json['id'] as int?,
        diaSemana: json['diaSemana'] as int,
        nombreDia: json['nombreDia'] as String,
        horaInicio: json['horaInicio'] as String,
        duracionValor: json['duracionValor'] as int,
        duracionUnidad: json['duracionUnidad'] as String,
        activo: json['activo'] as bool,
      );

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'diaSemana': diaSemana,
        'nombreDia': nombreDia,
        'horaInicio': horaInicio,
        'duracionValor': duracionValor,
        'duracionUnidad': duracionUnidad,
        'activo': activo,
      };
}
