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
      duration: const Duration(milliseconds: 160),
      decoration: BoxDecoration(
        color: activa
            ? colors.primaryContainer.withValues(alpha: 0.65)
            : colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: activa ? colors.primary : colors.outlineVariant,
          width: activa ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      etiqueta,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                        color: activa
                            ? colors.primary
                            : colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 3),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '$simbolo $monto',
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  Icons.copy_rounded,
                  size: 18,
                  color: activa ? colors.primary : colors.onSurfaceVariant,
                ),
                onPressed: onCopiar,
                tooltip: 'Copiar $etiqueta',
              ),
            ],
          ),
        ),
      ),
    );
  }
}