import 'package:flutter/material.dart';

class DialogoTasaManual extends StatefulWidget {
  final double? tasaInicial;

  const DialogoTasaManual({
    super.key,
    this.tasaInicial,
  });

  @override
  State<DialogoTasaManual> createState() => _DialogoTasaManualState();
}

class _DialogoTasaManualState extends State<DialogoTasaManual> {
  late final TextEditingController _controller;
  String? _mensajeError;

  @override
  void initState() {
    super.initState();
    final inicial = widget.tasaInicial;
    _controller = TextEditingController(
      text: inicial != null && inicial > 0 ? inicial.toStringAsFixed(2) : '',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _aplicar() {
    final texto = _controller.text.trim().replaceAll(',', '.');
    final valor = double.tryParse(texto);

    if (valor == null || valor <= 0) {
      setState(() {
        _mensajeError = 'Ingresa un monto válido mayor a 0';
      });
      return;
    }

    Navigator.of(context).pop(valor);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AlertDialog(
      scrollable: true,
      title: const Text(
        'Tasa manual',
        style: TextStyle(fontWeight: FontWeight.w700),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Define un valor personalizado para calcular el cambio.',
            style: TextStyle(
              fontSize: 13,
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            autofocus: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _aplicar(),
            onChanged: (_) {
              if (_mensajeError != null) {
                setState(() => _mensajeError = null);
              }
            },
            decoration: InputDecoration(
              labelText: 'Precio de la divisa en Bs.',
              hintText: 'Ej. 52,40',
              prefixText: 'Bs. ',
              errorText: _mensajeError,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _aplicar,
          child: const Text('Aplicar'),
        ),
      ],
    );
  }
}
