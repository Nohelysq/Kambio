import 'package:flutter/material.dart';

class TecladoCalculadora extends StatelessWidget {
  final bool editandoUsd;
  final ValueChanged<String> onTeclaPresionada;
  final VoidCallback onConvertirTermino;

  const TecladoCalculadora({
    super.key,
    required this.editandoUsd,
    required this.onTeclaPresionada,
    required this.onConvertirTermino,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final etiquetaConvertir = editandoUsd ? 'Bs→\$' : '\$→Bs';

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: Column(
        children: [
          _filaTeclas(['C', '⌫', '÷', '×'], colors),
          _filaTeclas(['7', '8', '9', '-'], colors),
          _filaTeclas(['4', '5', '6', '+'], colors),
          _filaTeclas(['1', '2', '3', '='], colors),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _botonBase('00', colors.surfaceContainerLowest, colors.onSurface,
                    () => onTeclaPresionada('00')),
                _botonBase('0', colors.surfaceContainerLowest, colors.onSurface,
                    () => onTeclaPresionada('0')),
                _botonBase('.', colors.surfaceContainerLowest, colors.onSurface,
                    () => onTeclaPresionada('.')),
                // Botón de conversión en verde
                _botonBase(
                  etiquetaConvertir,
                  colors.secondaryContainer,
                  colors.onSecondaryContainer,
                  onConvertirTermino,
                  fontSize: 16,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _filaTeclas(List<String> teclas, ColorScheme colors) {
    return Expanded(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: teclas.map((tecla) {
          final esOperador = ['÷', '×', '-', '+'].contains(tecla);
          final esIgual = tecla == '=';
          final esReiniciar = tecla == 'C';
          final esBorrar = tecla == '⌫';

          Color fondo = colors.surfaceContainerLowest;
          Color textoColor = colors.onSurface;

          if (esIgual) {
            fondo = colors.primary;
            textoColor = colors.onPrimary;
          } else if (esOperador) {
            fondo = colors.primaryContainer;
            textoColor = colors.onPrimaryContainer;
          } else if (esReiniciar) {
            // Botón C ahora usa el verde de la paleta en lugar de rojo
            fondo = colors.secondaryContainer;
            textoColor = colors.onSecondaryContainer;
          } else if (esBorrar) {
            fondo = colors.surfaceContainerHigh;
            textoColor = colors.onSurfaceVariant;
          }

          return _botonBase(
            tecla,
            fondo,
            textoColor,
            () => onTeclaPresionada(tecla),
            icono: esBorrar ? Icons.backspace_outlined : null,
          );
        }).toList(),
      ),
    );
  }

  Widget _botonBase(
    String texto,
    Color fondo,
    Color textoColor,
    VoidCallback onTap, {
    double fontSize = 22,
    IconData? icono,
  }) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Material(
          color: fondo,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Center(
              child: icono != null
                  ? Icon(icono, size: 22, color: textoColor)
                  : Text(
                      texto,
                      style: TextStyle(
                        fontSize: fontSize,
                        fontWeight: FontWeight.bold,
                        color: textoColor,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}