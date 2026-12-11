class Formateadores {
  /// Formatea un número con separador de miles (.) y dos decimales con coma (,)
  static String moneda(double valor) {
    final partes = valor.toStringAsFixed(2).split('.');
    final enteros = partes[0].replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
    return '$enteros,${partes[1]}';
  }

  /// Elimina ceros innecesarios al final de un decimal (ej. 12.50 -> 12.5, 10.00 -> 10)
  static String numeroLimpio(double valor) {
    if (valor == valor.roundToDouble()) {
      return valor.toInt().toString();
    }
    return valor
        .toStringAsFixed(2)
        .replaceAll(RegExp(r'0+$'), '')
        .replaceAll(RegExp(r'\.$'), '');
  }
}