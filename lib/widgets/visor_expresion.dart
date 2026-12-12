import 'package:flutter/material.dart';

class VisorExpresion extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String monedaActiva;

  const VisorExpresion({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.monedaActiva,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textoLongitud = controller.text.length;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 10),
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outlineVariant, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: colors.primary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Calculando en $monedaActiva',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: SingleChildScrollView(
                reverse: true,
                child: TextField(
                controller: controller,
                focusNode: focusNode,
                readOnly: true,
                showCursor: true,
                autofocus: true,
                maxLines: null,
                keyboardType: TextInputType.none,
                textAlign: TextAlign.right,
                cursorColor: colors.primary,
                cursorWidth: 2.5,
                style: TextStyle(
                  fontSize: textoLongitud > 24
                      ? 22
                      : (textoLongitud > 14 ? 27 : 32),
                  fontWeight: FontWeight.w600,
                  height: 1.25,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: colors.onSurface,
                ),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                  hintText: '0',
                  hintStyle: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    color: colors.onSurfaceVariant.withValues(alpha: 0.3),
                  ),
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
