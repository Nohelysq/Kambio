import 'package:flutter/material.dart';
import '../models/tasa_model.dart';
import '../utils/formateadores.dart';

class BarraTasas extends StatelessWidget {
  final List<TasaModel> tasas;
  final TasaModel? tasaSeleccionada;
  final bool cargando;
  final bool desdeCache;
  final bool esModoOscuro;
  final ValueChanged<TasaModel> onSeleccionarTasa;
  final VoidCallback onAbrirManual;
  final VoidCallback onAlternarTema;
  final VoidCallback onRefrescar;

  const BarraTasas({
    super.key,
    required this.tasas,
    required this.tasaSeleccionada,
    required this.cargando,
    required this.desdeCache,
    required this.esModoOscuro,
    required this.onSeleccionarTasa,
    required this.onAbrirManual,
    required this.onAlternarTema,
    required this.onRefrescar,
  });

  String _etiquetaCorta(TasaModel? tasa) {
    if (tasa == null) return 'Seleccionar tasa';
    switch (tasa.fuente) {
      case 'bcv':
        return 'BCV';
      case 'euro':
        return 'Euro';
      case 'usdt':
        return 'USDT';
      default:
        return tasa.nombre;
    }
  }

  IconData _iconoPorFuente(String fuente) {
    switch (fuente) {
      case 'bcv':
        return Icons.account_balance_rounded;
      case 'euro':
        return Icons.euro_rounded;
      case 'usdt':
        return Icons.currency_exchange_rounded;
      default:
        return Icons.edit_note_rounded;
    }
  }

  void _mostrarMenuTasas(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 12),
                  child: Row(
                    children: [
                      Text(
                        'Selecciona la tasa de cambio',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: colors.onSurface,
                        ),
                      ),
                      const Spacer(),
                      if (desdeCache)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: colors.errorContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Sin conexión',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: colors.onErrorContainer,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                ...tasas.map((tasa) {
                  final activa = tasaSeleccionada?.fuente == tasa.fuente;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Material(
                      color: activa
                          ? colors.primaryContainer
                          : colors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(14),
                      child: ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(
                            color:
                                activa ? colors.primary : colors.outlineVariant,
                            width: activa ? 1.6 : 0.8,
                          ),
                        ),
                        leading: CircleAvatar(
                          backgroundColor: activa
                              ? colors.primary
                              : colors.surfaceContainerHighest,
                          foregroundColor: activa
                              ? colors.onPrimary
                              : colors.onSurfaceVariant,
                          child: Icon(_iconoPorFuente(tasa.fuente), size: 20),
                        ),
                        title: Text(
                          tasa.nombre,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: activa
                                ? colors.onPrimaryContainer
                                : colors.onSurface,
                          ),
                        ),
                        trailing: Text(
                          'Bs. ${Formateadores.moneda(tasa.promedio)}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: activa ? colors.primary : colors.onSurface,
                          ),
                        ),
                        onTap: () {
                          onSeleccionarTasa(tasa);
                          Navigator.pop(ctx);
                        },
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 4),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(ctx);
                      onAbrirManual();
                    },
                    icon: const Icon(Icons.edit_rounded, size: 18),
                    label: const Text('Fijar tasa manual'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final valorTasa = tasaSeleccionada != null
        ? Formateadores.moneda(tasaSeleccionada!.promedio)
        : '0,00';

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 10, 4),
      child: Row(
        children: [
          // Botón hamburguesa / selector compacto de tasa activa
          Material(
            color: colors.primaryContainer.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => _mostrarMenuTasas(context),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.menu_rounded,
                      size: 19,
                      color: colors.onPrimaryContainer,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _etiquetaCorta(tasaSeleccionada),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: colors.onPrimaryContainer,
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 7),
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        color: colors.onPrimaryContainer.withValues(alpha: 0.5),
                        shape: BoxShape.circle,
                      ),
                    ),
                    Text(
                      'Bs. $valorTasa',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: colors.primary,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 18,
                      color: colors.onPrimaryContainer,
                    ),
                  ],
                ),
              ),
            ),
          ),

          const Spacer(),

          // Botón modo claro / oscuro
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: Icon(
              esModoOscuro
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
              size: 20,
            ),
            tooltip: esModoOscuro
                ? 'Cambiar a modo claro'
                : 'Cambiar a modo oscuro',
            onPressed: onAlternarTema,
          ),

          // Botón sincronizar tasas
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: cargando
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(
                    desdeCache ? Icons.cloud_off_rounded : Icons.sync_rounded,
                    size: 20,
                    color: desdeCache ? colors.error : colors.primary,
                  ),
            tooltip: 'Actualizar tasas',
            onPressed: cargando ? null : onRefrescar,
          ),
        ],
      ),
    );
  }
}