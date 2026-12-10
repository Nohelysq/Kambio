class TasaModel {
  final String fuente; // 'oficial' o 'paralelo'
  final String nombre; // 'BCV' o 'Paralelo'
  final double promedio;
  final String fechaActualizacion;

  TasaModel({
    required this.fuente,
    required this.nombre,
    required this.promedio,
    required this.fechaActualizacion,
  });

  factory TasaModel.fromJson(Map<String, dynamic> json) {
    final fuenteRaw = (json['fuente'] ?? '').toString().toLowerCase();
    final nombreFormateado = fuenteRaw == 'oficial'
        ? 'BCV (Oficial)'
        : (fuenteRaw == 'paralelo' ? 'Paralelo' : (json['nombre'] ?? 'Tasa'));

    return TasaModel(
      fuente: fuenteRaw,
      nombre: nombreFormateado,
      promedio: (json['promedio'] as num?)?.toDouble() ?? 0.0,
      fechaActualizacion: (json['fechaActualizacion'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fuente': fuente,
      'nombre': nombre,
      'promedio': promedio,
      'fechaActualizacion': fechaActualizacion,
    };
  }
}