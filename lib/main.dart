import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:math_expressions/math_expressions.dart';

import 'models/tasa_model.dart';
import 'services/tasa_service.dart';

void main() {
  runApp(const CalculadoraCambioApp());
}

class CalculadoraCambioApp extends StatelessWidget {
  const CalculadoraCambioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculadora al Cambio',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF0F766E), // Verde esmeralda sobrio
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF0F766E),
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TasaService _tasaService = TasaService();

  List<TasaModel> _tasas = [];
  TasaModel? _tasaSeleccionada;
  bool _cargando = true;
  bool _desdeCache = false;

  // Estado de la calculadora y conversión
  String _expresion = '';
  double _resultadoNumerico = 0.0;
  bool _entradaEnDolares = true; // true: USD -> Bs | false: Bs -> USD

  @override
  void initState() {
    super.initState();
    _cargarTasas();
  }

  Future<void> _cargarTasas() async {
    setState(() => _cargando = true);
    final resultado = await _tasaService.obtenerTasas();

    setState(() {
      _tasas = resultado.tasas;
      _desdeCache = resultado.desdeCache;
      _cargando = false;

      if (_tasas.isNotEmpty) {
        // Conserva la fuente seleccionada si ya existía, o elige BCV por defecto
        if (_tasaSeleccionada != null) {
          _tasaSeleccionada = _tasas.firstWhere(
            (t) => t.fuente == _tasaSeleccionada!.fuente,
            orElse: () => _tasas.first,
          );
        } else {
          _tasaSeleccionada = _tasas.firstWhere(
            (t) => t.fuente == 'oficial',
            orElse: () => _tasas.first,
          );
        }
      }
    });
  }

  void _presionarTecla(String valor) {
    setState(() {
      if (valor == 'C') {
        _expresion = '';
        _resultadoNumerico = 0.0;
        return;
      }

      if (valor == '⌫') {
        if (_expresion.isNotEmpty) {
          _expresion = _expresion.substring(0, _expresion.length - 1);
          _evaluarExpresion();
        }
        return;
      }

      if (valor == '=') {
        if (_expresion.isNotEmpty) {
          _evaluarExpresion();
          _expresion = _formatearNumeroLimpio(_resultadoNumerico);
        }
        return;
      }

      const operadores = ['+', '-', '×', '÷'];
      if (operadores.contains(valor)) {
        if (_expresion.isEmpty) return;
        final ultimoCaracter = _expresion[_expresion.length - 1];
        if (operadores.contains(ultimoCaracter)) {
          _expresion = _expresion.substring(0, _expresion.length - 1) + valor;
          return;
        }
      }

      // Evitar doble punto decimal en el mismo número
      if (valor == '.') {
        final partes = _expresion.split(RegExp(r'[+\-×÷]'));
        if (partes.last.contains('.')) return;
        if (partes.last.isEmpty) {
          _expresion += '0.';
          _evaluarExpresion();
          return;
        }
      }

      _expresion += valor;
      _evaluarExpresion();
    });
  }

  void _evaluarExpresion() {
    if (_expresion.isEmpty) {
      _resultadoNumerico = 0.0;
      return;
    }

    try {
      String limpia = _expresion.replaceAll('×', '*').replaceAll('÷', '/');

      // Si termina en operador, lo ignoramos temporalmente para mostrar resultado parcial
      if (RegExp(r'[+\-*/.]$').hasMatch(limpia)) {
        limpia = limpia.substring(0, limpia.length - 1);
      }

      if (limpia.isEmpty) {
        _resultadoNumerico = 0.0;
        return;
      }

      final parser = ShuntingYardParser();
      final exp = parser.parse(limpia);
      final cm = ContextModel();
      final eval = exp.evaluate(EvaluationType.REAL, cm) as double;

      if (!eval.isNaN && !eval.isInfinite) {
        _resultadoNumerico = eval;
      }
    } catch (_) {
      // Mantiene el último valor válido mientras el usuario termina de escribir
    }
  }

  String _formatearNumeroLimpio(double valor) {
    if (valor == valor.roundToDouble()) {
      return valor.toInt().toString();
    }
    return valor
        .toStringAsFixed(2)
        .replaceAll(RegExp(r'0+$'), '')
        .replaceAll(RegExp(r'\.$'), '');
  }

  String _formatearMoneda(double valor) {
    final partes = valor.toStringAsFixed(2).split('.');
    final enteros = partes[0].replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
    return '$enteros,${partes[1]}';
  }

  void _copiarMonto(String texto, String etiqueta) {
    Clipboard.setData(ClipboardData(text: texto));
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$etiqueta copiado: $texto'),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _abrirDialogoTasaManual() async {
    final controlador = TextEditingController(
      text: _tasaSeleccionada != null && _tasaSeleccionada!.promedio > 0
          ? _tasaSeleccionada!.promedio.toStringAsFixed(2)
          : '',
    );

    final nuevaTasa = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tasa personalizada (Bs.)'),
        content: TextField(
          controller: controlador,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Ej. 52.40',
            prefixText: 'Bs. ',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              final valor = double.tryParse(
                controlador.text.replaceAll(',', '.'),
              );
              if (valor != null && valor > 0) {
                Navigator.pop(context, valor);
              }
            },
            child: const Text('Aplicar'),
          ),
        ],
      ),
    );

    if (nuevaTasa != null) {
      setState(() {
        final manual = TasaModel(
          fuente: 'manual',
          nombre: 'Manual',
          promedio: nuevaTasa,
          fechaActualizacion: 'Personalizada',
        );
        _tasas.removeWhere((t) => t.fuente == 'manual');
        _tasas.add(manual);
        _tasaSeleccionada = manual;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final tasaActual = _tasaSeleccionada?.promedio ?? 0.0;

    final double montoUsd = _entradaEnDolares
        ? _resultadoNumerico
        : (tasaActual > 0 ? _resultadoNumerico / tasaActual : 0.0);

    final double montoBs = _entradaEnDolares
        ? _resultadoNumerico * tasaActual
        : _resultadoNumerico;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Al Cambio + Calc',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          if (_desdeCache)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Chip(
                label: const Text('Sin red', style: TextStyle(fontSize: 11)),
                backgroundColor: colors.errorContainer,
                visualDensity: VisualDensity.compact,
              ),
            ),
          IconButton(
            icon: const Icon(Icons.edit_note),
            tooltip: 'Tasa manual',
            onPressed: _abrirDialogoTasaManual,
          ),
          IconButton(
            icon: _cargando
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh),
            tooltip: 'Actualizar tasas',
            onPressed: _cargando ? null : _cargarTasas,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // 1. Selector horizontal de tasas (BCV / Paralelo / Manual)
            SizedBox(
              height: 48,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                scrollDirection: Axis.horizontal,
                itemCount: _tasas.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final tasa = _tasas[index];
                  final seleccionada = _tasaSeleccionada?.fuente == tasa.fuente;
                  return ChoiceChip(
                    selected: seleccionada,
                    label: Text(
                      '${tasa.nombre}: Bs. ${_formatearMoneda(tasa.promedio)}',
                      style: TextStyle(
                        fontWeight: seleccionada
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                    onSelected: (_) {
                      setState(() => _tasaSeleccionada = tasa);
                    },
                  );
                },
              ),
            ),

            // 2. Visor de expresión y tarjetas de conversión
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Expresión matemática actual
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHighest.withValues(
                          alpha: 0.5,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          InkWell(
                            onTap: () => setState(
                              () => _entradaEnDolares = !_entradaEnDolares,
                            ),
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: colors.primaryContainer,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _entradaEnDolares
                                        ? 'Escribes USD'
                                        : 'Escribes Bs.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: colors.onPrimaryContainer,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.swap_horiz,
                                    size: 16,
                                    color: colors.onPrimaryContainer,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _expresion.isEmpty ? '0' : _expresion,
                              textAlign: TextAlign.right,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Tarjeta Dólares (USD)
                    _TarjetaMoneda(
                      titulo: 'Dólares (USD)',
                      simbolo: '\$',
                      montoFormateado: _formatearMoneda(montoUsd),
                      activa: _entradaEnDolares,
                      onTapSeleccionar: () =>
                          setState(() => _entradaEnDolares = true),
                      onCopiar: () => _copiarMonto(
                        montoUsd.toStringAsFixed(2),
                        'Monto en USD',
                      ),
                    ),

                    // Tarjeta Bolívares (Bs.)
                    _TarjetaMoneda(
                      titulo: 'Bolívares (VES)',
                      simbolo: 'Bs.',
                      montoFormateado: _formatearMoneda(montoBs),
                      activa: !_entradaEnDolares,
                      onTapSeleccionar: () =>
                          setState(() => _entradaEnDolares = false),
                      onCopiar: () => _copiarMonto(
                        montoBs.toStringAsFixed(2),
                        'Monto en Bs.',
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 3. Teclado de Calculadora
            Expanded(
              flex: 5,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLow,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                ),
                child: Column(
                  children: [
                    _filaTeclas(['C', '⌫', '÷', '×'], colors),
                    _filaTeclas(['7', '8', '9', '-'], colors),
                    _filaTeclas(['4', '5', '6', '+'], colors),
                    _filaTeclas(['1', '2', '3', '='], colors),
                    _filaTeclas(['00', '0', '.'], colors),
                  ],
                ),
              ),
            ),
          ],
        ),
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
          final esLimpiar = tecla == 'C' || tecla == '⌫';

          Color fondo = colors.surface;
          Color textoColor = colors.onSurface;

          if (esIgual) {
            fondo = colors.primary;
            textoColor = colors.onPrimary;
          } else if (esOperador) {
            fondo = colors.secondaryContainer;
            textoColor = colors.onSecondaryContainer;
          } else if (esLimpiar) {
            fondo = colors.errorContainer.withValues(alpha: 0.7);
            textoColor = colors.onErrorContainer;
          }

          return Expanded(
            flex: tecla == '0' ? 2 : 1,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Material(
                color: fondo,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => _presionarTecla(tecla),
                  child: Center(
                    child: tecla == '⌫'
                        ? Icon(Icons.backspace_outlined, color: textoColor)
                        : Text(
                            tecla,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                              color: textoColor,
                            ),
                          ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _TarjetaMoneda extends StatelessWidget {
  final String titulo;
  final String simbolo;
  final String montoFormateado;
  final bool activa;
  final VoidCallback onTapSeleccionar;
  final VoidCallback onCopiar;

  const _TarjetaMoneda({
    required this.titulo,
    required this.simbolo,
    required this.montoFormateado,
    required this.activa,
    required this.onTapSeleccionar,
    required this.onCopiar,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTapSeleccionar,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: activa
              ? colors.primaryContainer.withValues(alpha: 0.55)
              : colors.surfaceContainer,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: activa ? colors.primary : colors.outlineVariant,
            width: activa ? 1.8 : 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '$simbolo $montoFormateado',
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.copy_rounded, size: 20),
              tooltip: 'Copiar monto',
              onPressed: onCopiar,
            ),
          ],
        ),
      ),
    );
  }
}
