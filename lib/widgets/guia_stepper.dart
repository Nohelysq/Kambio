import 'package:flutter/material.dart';

class PasoGuia {
  final GlobalKey targetKey;
  final String titulo;
  final String descripcion;
  final IconData icono;

  const PasoGuia({
    required this.targetKey,
    required this.titulo,
    required this.descripcion,
    required this.icono,
  });
}

class GuiaStepper extends StatefulWidget {
  final List<PasoGuia> pasos;
  final VoidCallback onFinalizar;

  const GuiaStepper({
    super.key,
    required this.pasos,
    required this.onFinalizar,
  });

  @override
  State<GuiaStepper> createState() => _GuiaStepperState();
}

class _GuiaStepperState extends State<GuiaStepper> {
  int _indiceActual = 0;

  Rect? _obtenerRectObjetivo(GlobalKey key) {
    final targetContext = key.currentContext;
    if (targetContext == null) return null;

    final targetBox = targetContext.findRenderObject() as RenderBox?;
    final overlayBox = context.findRenderObject() as RenderBox?;
    if (targetBox == null ||
        overlayBox == null ||
        !targetBox.hasSize ||
        !overlayBox.hasSize) {
      return null;
    }

    final offset = targetBox.localToGlobal(Offset.zero, ancestor: overlayBox);
    return offset & targetBox.size;
  }

  void _siguiente() {
    if (_indiceActual < widget.pasos.length - 1) {
      setState(() => _indiceActual++);
    } else {
      widget.onFinalizar();
    }
  }

  void _anterior() {
    if (_indiceActual > 0) {
      setState(() => _indiceActual--);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final size = MediaQuery.of(context).size;
    final safePadding = MediaQuery.of(context).padding;
    final paso = widget.pasos[_indiceActual];
    final rectObjetivo = _obtenerRectObjetivo(paso.targetKey)?.inflate(4);

    final double espacioArriba = rectObjetivo != null
        ? rectObjetivo.top - safePadding.top - 16
        : size.height - safePadding.vertical - 32;
    final double espacioAbajo = rectObjetivo != null
        ? size.height - rectObjetivo.bottom - safePadding.bottom - 16
        : size.height - safePadding.vertical - 32;
    final bool mostrarArriba =
        rectObjetivo != null && espacioArriba >= espacioAbajo;
    final double espacioDisponible =
        mostrarArriba ? espacioArriba : espacioAbajo;
    final double maxAlturaTarjeta =
        espacioDisponible.clamp(140.0, size.height - safePadding.vertical - 32);

    return Material(
      color: Colors.transparent,
      child: Stack(
        children: [
          // Fondo oscuro con recorte en la sección destacada
          Positioned.fill(
            child: GestureDetector(
              onTap: () {},
              child: CustomPaint(
                painter: _SpotlightPainter(
                  targetRect: rectObjetivo,
                  borderColor: colors.primary,
                  scrimColor: Colors.black.withValues(alpha: 0.64),
                ),
              ),
            ),
          ),

          // Tarjeta del Stepper
          Positioned(
            left: 14,
            right: 14,
            top: rectObjetivo == null
                ? size.height * 0.28
                : (mostrarArriba ? null : rectObjetivo.bottom + 10),
            bottom: rectObjetivo == null
                ? null
                : (mostrarArriba
                    ? (size.height - rectObjetivo.top) + 10
                    : null),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxAlturaTarjeta),
              child: Container(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: colors.primary.withValues(alpha: 0.35),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.22),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Indicador de pasos (Stepper visual) + cerrar
                      Row(
                        children: [
                          Text(
                            'Paso ${_indiceActual + 1} de ${widget.pasos.length}',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: colors.primary,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Row(
                              children: List.generate(
                                widget.pasos.length,
                                (i) => Expanded(
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    height: 4,
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 2),
                                    decoration: BoxDecoration(
                                      color: i <= _indiceActual
                                          ? colors.primary
                                          : colors.surfaceContainerHigh,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          SizedBox(
                            width: 28,
                            height: 28,
                            child: IconButton(
                              padding: EdgeInsets.zero,
                              tooltip: 'Omitir guía',
                              icon: Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: colors.onSurfaceVariant,
                              ),
                              onPressed: widget.onFinalizar,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Título e ícono
                      Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: colors.primaryContainer,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              paso.icono,
                              size: 17,
                              color: colors.primary,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              paso.titulo,
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: colors.onSurface,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),

                      // Descripción
                      Text(
                        paso.descripcion,
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.35,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Botones de navegación del stepper (responsivos)
                      Row(
                        children: [
                          if (_indiceActual > 0) ...[
                            Expanded(
                              child: OutlinedButton(
                                onPressed: _anterior,
                                style: OutlinedButton.styleFrom(
                                  visualDensity: VisualDensity.compact,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: const Text(
                                  'Anterior',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                          Expanded(
                            child: FilledButton(
                              onPressed: _siguiente,
                              style: FilledButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: Text(
                                _indiceActual == widget.pasos.length - 1
                                    ? '¡Entendido!'
                                    : 'Siguiente',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SpotlightPainter extends CustomPainter {
  final Rect? targetRect;
  final Color borderColor;
  final Color scrimColor;

  _SpotlightPainter({
    required this.targetRect,
    required this.borderColor,
    required this.scrimColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final fullPath = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height));

    if (targetRect == null) {
      canvas.drawPath(fullPath, Paint()..color = scrimColor);
      return;
    }

    final rrect = RRect.fromRectAndRadius(
      targetRect!,
      const Radius.circular(18),
    );
    final holePath = Path()..addRRect(rrect);
    final combined = Path.combine(PathOperation.difference, fullPath, holePath);

    canvas.drawPath(combined, Paint()..color = scrimColor);
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );
  }

  @override
  bool shouldRepaint(covariant _SpotlightPainter oldDelegate) {
    return oldDelegate.targetRect != targetRect ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.scrimColor != scrimColor;
  }
}
