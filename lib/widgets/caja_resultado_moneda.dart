import 'package:flutter/material.dart';

class CajaResultadoMoneda extends StatelessWidget {
  final String etiqueta;
  final String simbolo;
  final String monto;
  final bool activa;
  final VoidCallback onTap;
  final VoidCallback onCopiar;

  const CajaResultadoMoneda({
    super.key,
    required this.etiqueta,
    required this.simbolo,
    required this.monto,
    required this.activa,
    required this.onTap,
    required this.onCopiar,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: activa
            ? colors.primaryContainer.withValues(alpha: 0.6)
            : colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: activa ? colors.primary : colors.outlineVariant,
          width: activa ? 1.6 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 6, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (activa) ...[
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: colors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                    ],
                    Expanded(
                      child: Text(
                        etiqueta,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                          color: activa
                              ? colors.primary
                              : colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 28,
                      height: 28,
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        icon: Icon(
                          Icons.copy_rounded,
                          size: 16,
                          color: activa
                              ? colors.primary
                              : colors.onSurfaceVariant,
                        ),
                        onPressed: onCopiar,
                        tooltip: 'Copiar $etiqueta',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '$simbolo $monto',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                      color: activa
                          ? colors.onPrimaryContainer
                          : colors.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
