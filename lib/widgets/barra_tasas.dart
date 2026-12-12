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
  final VoidCallback? onMostrarGuia;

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
    this.onMostrarGuia,
  });

  String _etiquetaCorta(TasaModel? tasa) {
    if (tasa == null) return 'Tasa';
    switch (tasa.fuente) {
      case 'bcv':
        return 'BCV';
      case 'euro':
        return 'Euro';
      case 'usdt':
        return 'USDT';
      case 'binance':
        return 'Binance';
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
      case 'binance':
        return Icons.currency_bitcoin_rounded;
      default:
        return Icons.tune_rounded;
    }
  }

  String _formatearFecha(String fechaRaw) {
    if (fechaRaw.isEmpty) return '';
    if (fechaRaw == 'Fijada por ti') return fechaRaw;
    final parsed = DateTime.tryParse(fechaRaw);
    if (parsed == null) return fechaRaw;
    final local = parsed.toLocal();
    final dia = local.day.toString().padLeft(2, '0');
    final mes = local.month.toString().padLeft(2, '0');
    final hora = local.hour.toString().padLeft(2, '0');
    final min = local.minute.toString().padLeft(2, '0');
    return '$dia/$mes · $hora:$min';
  }

  void _mostrarMenuTasas(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      backgroundColor: colors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 2, bottom: 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Tasa de cambio',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: colors.onSurface,
                          ),
                        ),
                      ),
                      if (desdeCache) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: colors.errorContainer,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.cloud_off_rounded,
                                size: 13,
                                color: colors.onErrorContainer,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Sin conexión',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: colors.onErrorContainer,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                ...tasas.map((tasa) {
                  final activa = tasaSeleccionada?.fuente == tasa.fuente;
                  final subtitulo = _formatearFecha(tasa.fechaActualizacion);

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Material(
                      color: activa
                          ? colors.primaryContainer
                          : colors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          onSeleccionarTasa(tasa);
                          Navigator.pop(ctx);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: activa
                                  ? colors.primary
                                  : colors.outlineVariant,
                              width: activa ? 1.5 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: activa
                                      ? colors.primary
                                      : colors.surfaceContainerHigh,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  _iconoPorFuente(tasa.fuente),
                                  size: 20,
                                  color: activa
                                      ? colors.onPrimary
                                      : colors.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      tasa.nombre,
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: activa
                                            ? colors.onPrimaryContainer
                                            : colors.onSurface,
                                      ),
                                    ),
                                    if (subtitulo.isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        subtitulo,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: activa
                                              ? colors.onPrimaryContainer
                                                  .withValues(alpha: 0.72)
                                              : colors.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              Text(
                                'Bs. ${Formateadores.moneda(tasa.promedio)}',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures()
                                  ],
                                  color:
                                      activa ? colors.primary : colors.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 6),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colors.primary,
                      side: BorderSide(
                          color: colors.primary.withValues(alpha: 0.45)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(ctx);
                      onAbrirManual();
                    },
                    icon: const Icon(Icons.tune_rounded, size: 18),
                    label: const Text(
                      'Fijar tasa manual',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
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
    final fuenteActual = tasaSeleccionada?.fuente ?? 'bcv';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 12, 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Material(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => _mostrarMenuTasas(context),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: colors.primary.withValues(alpha: 0.22),
                    ),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _iconoPorFuente(fuenteActual),
                          size: 17,
                          color: colors.primary,
                        ),
                        const SizedBox(width: 7),
                        Text(
                          _etiquetaCorta(tasaSeleccionada),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: colors.onPrimaryContainer,
                          ),
                        ),
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 7),
                          width: 3.5,
                          height: 3.5,
                          decoration: BoxDecoration(
                            color: colors.onPrimaryContainer
                                .withValues(alpha: 0.45),
                            shape: BoxShape.circle,
                          ),
                        ),
                        Text(
                          'Bs. $valorTasa',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            color: colors.primary,
                          ),
                        ),
                        const SizedBox(width: 3),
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
            ),
          ),
          const SizedBox(width: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (onMostrarGuia != null) ...[
                _IconoAccionBarra(
                  icon: Icons.help_outline_rounded,
                  tooltip: 'Ver guía de uso',
                  color: colors.onSurfaceVariant,
                  backgroundColor: colors.surfaceContainerLow,
                  onPressed: onMostrarGuia,
                ),
                const SizedBox(width: 6),
              ],
              _IconoAccionBarra(
                icon: esModoOscuro
                    ? Icons.light_mode_rounded
                    : Icons.dark_mode_rounded,
                tooltip: esModoOscuro
                    ? 'Cambiar a modo claro'
                    : 'Cambiar a modo oscuro',
                color: colors.onSurfaceVariant,
                backgroundColor: colors.surfaceContainerLow,
                onPressed: onAlternarTema,
              ),
              const SizedBox(width: 6),
              _IconoAccionBarra(
                icon: desdeCache ? Icons.cloud_off_rounded : Icons.sync_rounded,
                tooltip:
                    desdeCache ? 'Sin conexión · Reintentar' : 'Actualizar tasas',
                color: desdeCache ? colors.error : colors.primary,
                backgroundColor: colors.surfaceContainerLow,
                cargando: cargando,
                onPressed: cargando ? null : onRefrescar,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _IconoAccionBarra extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final Color color;
  final Color backgroundColor;
  final bool cargando;
  final VoidCallback? onPressed;

  const _IconoAccionBarra({
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.backgroundColor,
    this.cargando = false,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onPressed,
          child: SizedBox(
            width: 38,
            height: 38,
            child: Center(
              child: cargando
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: color,
                      ),
                    )
                  : Icon(icon, size: 19, color: color),
            ),
          ),
        ),
      ),
    );
  }
}
