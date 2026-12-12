import 'package:flutter/material.dart';

class TecladoCalculadora extends StatelessWidget {
  final bool editandoDivisa;
  final String simboloDivisa;
  final ValueChanged<String> onTeclaPresionada;
  final VoidCallback onConvertirTermino;
  final Key? keyBotonConvertir;

  const TecladoCalculadora({
    super.key,
    required this.editandoDivisa,
    required this.simboloDivisa,
    required this.onTeclaPresionada,
    required this.onConvertirTermino,
    this.keyBotonConvertir,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final etiquetaConvertir =
        editandoDivisa ? 'Bs→$simboloDivisa' : '$simboloDivisa→Bs';

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(
          top: BorderSide(color: colors.outlineVariant, width: 1),
        ),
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
                _botonBase(
                  '00',
                  colors.surfaceContainerLowest,
                  colors.onSurface,
                  () => onTeclaPresionada('00'),
                  borde: colors.outlineVariant,
                ),
                _botonBase(
                  '0',
                  colors.surfaceContainerLowest,
                  colors.onSurface,
                  () => onTeclaPresionada('0'),
                  borde: colors.outlineVariant,
                ),
                _botonBase(
                  '.',
                  colors.surfaceContainerLowest,
                  colors.onSurface,
                  () => onTeclaPresionada('.'),
                  borde: colors.outlineVariant,
                ),
                _botonBase(
                  etiquetaConvertir,
                  colors.primaryContainer,
                  colors.onPrimaryContainer,
                  onConvertirTermino,
                  fontSize: 15,
                  borde: colors.primary.withValues(alpha: 0.25),
                  botonKey: keyBotonConvertir,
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
          final esUtilidad = tecla == 'C' || tecla == '⌫';
          final esBorrar = tecla == '⌫';

          Color fondo = colors.surfaceContainerLowest;
          Color textoColor = colors.onSurface;
          Color? borde = colors.outlineVariant;
          double fontSize = 22;

          if (esIgual) {
            fondo = colors.primary;
            textoColor = colors.onPrimary;
            borde = null;
            fontSize = 25;
          } else if (esOperador) {
            fondo = colors.primaryContainer;
            textoColor = colors.primary;
            borde = colors.primary.withValues(alpha: 0.18);
            fontSize = 24;
          } else if (esUtilidad) {
            fondo = colors.surfaceContainerHigh;
            textoColor = colors.onSurfaceVariant;
            borde = null;
            fontSize = 20;
          }

          return _botonBase(
            tecla,
            fondo,
            textoColor,
            () => onTeclaPresionada(tecla),
            fontSize: fontSize,
            borde: borde,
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
    Color? borde,
    IconData? icono,
    Key? botonKey,
  }) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4.5),
        child: Material(
          key: botonKey,
          color: fondo,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: Container(
              decoration: borde != null
                  ? BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: borde, width: 1),
                    )
                  : null,
              child: Center(
                child: icono != null
                    ? Icon(icono, size: 21, color: textoColor)
                    : Text(
                        texto,
                        style: TextStyle(
                          fontSize: fontSize,
                          fontWeight: FontWeight.w600,
                          fontFeatures: const [FontFeature.tabularFigures()],
                          color: textoColor,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
