class TasaModel {
  final String fuente; // 'bcv', 'euro', 'usdt', 'binance' o 'manual'
  final String nombre; // 'Dólar BCV', 'Euro BCV', 'USDT', 'Binance', 'Manual'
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
    final nombreGuardado = (json['nombre'] ?? '').toString();

    return TasaModel(
      fuente: fuenteRaw,
      nombre: nombreGuardado.isNotEmpty ? nombreGuardado : 'Tasa',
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