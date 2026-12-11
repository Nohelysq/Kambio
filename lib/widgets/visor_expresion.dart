import 'package:flutter/material.dart';

class VisorExpresion extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool editandoUsd;
  final VoidCallback onReiniciar;

  const VisorExpresion({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.editandoUsd,
    required this.onReiniciar,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textoLongitud = controller.text.length;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(14, 4, 14, 8),
      padding: const EdgeInsets.fromLTRB(16, 10, 12, 8),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.outlineVariant, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: colors.secondaryContainer,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  editandoUsd
                      ? 'SUMANDO EN DÓLARES (\$)'
                      : 'SUMANDO EN BOLÍVARES (Bs.)',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.4,
                    color: colors.onSecondaryContainer,
                  ),
                ),
              ),
              const Spacer(),
              if (controller.text.isNotEmpty)
                GestureDetector(
                  onTap: onReiniciar,
                  child: Text(
                    'Reiniciar',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: colors.error,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Expanded(
            child: Center(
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
                  fontSize: textoLongitud > 24 ? 22 : 28,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                  color: colors.onSurface,
                ),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                  hintText: '0',
                  hintStyle: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    color: colors.onSurfaceVariant.withValues(alpha: 0.35),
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