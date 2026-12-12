import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:math_expressions/math_expressions.dart' hide Stack;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/tasa_model.dart';
import '../services/tasa_service.dart';
import '../utils/formateadores.dart';
import '../widgets/barra_tasas.dart';
import '../widgets/caja_resultado_moneda.dart';
import '../widgets/dialogo_tasa_manual.dart';
import '../widgets/guia_stepper.dart';
import '../widgets/teclado_calculadora.dart';
import '../widgets/visor_expresion.dart';

class HomeScreen extends StatefulWidget {
  final bool esModoOscuro;
  final VoidCallback onToggleTema;

  const HomeScreen({
    super.key,
    required this.esModoOscuro,
    required this.onToggleTema,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TasaService _tasaService = TasaService();
  final TextEditingController _expresionController = TextEditingController();
  final FocusNode _expresionFocus = FocusNode();

  final GlobalKey _keyBarraTasas = GlobalKey();
  final GlobalKey _keyVisor = GlobalKey();
  final GlobalKey _keyResultados = GlobalKey();
  final GlobalKey _keyTeclado = GlobalKey();
  final GlobalKey _keyConvertir = GlobalKey();

  static const String _claveOnboarding = 'onboarding_completado_v1';

  List<TasaModel> _tasas = [];
  TasaModel? _tasaSeleccionada;
  bool _cargando = true;
  bool _desdeCache = false;
  bool _mostrarGuia = false;

  double _valorActual = 0.0;
  bool _editandoDivisa = true; // true: USD/EUR | false: Bs.

  @override
  void initState() {
    super.initState();
    _cargarTasas();
    _verificarPrimeraVez();
  }

  Future<void> _verificarPrimeraVez() async {
    final prefs = await SharedPreferences.getInstance();
    final completado = prefs.getBool(_claveOnboarding) ?? false;
    if (!completado && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() => _mostrarGuia = true);
        }
      });
    }
  }

  Future<void> _completarGuia() async {
    setState(() => _mostrarGuia = false);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_claveOnboarding, true);
  }

  @override
  void dispose() {
    _expresionController.dispose();
    _expresionFocus.dispose();
    super.dispose();
  }

  Future<void> _cargarTasas() async {
    setState(() => _cargando = true);
    final resultado = await _tasaService.obtenerTasas();

    setState(() {
      final manualPrevia = _tasas.where((t) => t.fuente == 'manual').toList();
      _tasas = [...resultado.tasas, ...manualPrevia];
      _desdeCache = resultado.desdeCache;
      _cargando = false;

      if (_tasas.isNotEmpty) {
        if (_tasaSeleccionada != null) {
          _tasaSeleccionada = _tasas.firstWhere(
            (t) => t.fuente == _tasaSeleccionada!.fuente,
            orElse: () => _tasas.first,
          );
        } else {
          _tasaSeleccionada = _tasas.firstWhere(
            (t) => t.fuente == 'bcv',
            orElse: () => _tasas.first,
          );
        }
      }
    });
  }

  void _cambiarMonedaActiva(bool haciaDivisa) {
    if (_editandoDivisa == haciaDivisa) return;

    final tasa = _tasaSeleccionada?.promedio ?? 0.0;
    setState(() {
      if (tasa > 0 && _valorActual > 0) {
        final nuevoValor =
            haciaDivisa ? (_valorActual / tasa) : (_valorActual * tasa);
        _valorActual = nuevoValor;
        final textoNuevo = Formateadores.numeroLimpio(nuevoValor);
        _expresionController.value = TextEditingValue(
          text: textoNuevo,
          selection: TextSelection.collapsed(offset: textoNuevo.length),
        );
      } else {
        _expresionController.clear();
        _valorActual = 0.0;
      }
      _editandoDivisa = haciaDivisa;
    });
    HapticFeedback.selectionClick();
  }

  void _convertirTerminoActual() {
    final tasa = _tasaSeleccionada?.promedio ?? 0.0;
    if (tasa <= 0) return;

    final texto = _expresionController.text;
    if (texto.isEmpty) return;

    final seleccion = _expresionController.selection;
    int pos = seleccion.isValid ? seleccion.start : texto.length;
    pos = pos.clamp(0, texto.length);

    int inicioNumero = pos;
    while (inicioNumero > 0 &&
        RegExp(r'[0-9.]').hasMatch(texto[inicioNumero - 1])) {
      inicioNumero--;
    }

    int finNumero = pos;
    while (finNumero < texto.length &&
        RegExp(r'[0-9.]').hasMatch(texto[finNumero])) {
      finNumero++;
    }

    if (inicioNumero == finNumero) return;

    final numero = double.tryParse(texto.substring(inicioNumero, finNumero));
    if (numero == null || numero <= 0) return;

    final convertido = _editandoDivisa ? (numero / tasa) : (numero * tasa);
    final reemplazado = Formateadores.numeroLimpio(convertido);

    HapticFeedback.mediumImpact();
    setState(() {
      final nuevoTexto =
          texto.replaceRange(inicioNumero, finNumero, reemplazado);
      _expresionController.value = TextEditingValue(
        text: nuevoTexto,
        selection:
            TextSelection.collapsed(offset: inicioNumero + reemplazado.length),
      );
      _evaluarExpresion();
    });
  }

  void _presionarTecla(String tecla) {
    HapticFeedback.lightImpact();
    if (!_expresionFocus.hasFocus) _expresionFocus.requestFocus();

    setState(() {
      final texto = _expresionController.text;
      final seleccion = _expresionController.selection;

      int inicio = seleccion.isValid ? seleccion.start : texto.length;
      int fin = seleccion.isValid ? seleccion.end : texto.length;
      if (inicio > fin) {
        final temp = inicio;
        inicio = fin;
        fin = temp;
      }

      if (tecla == 'C') {
        _expresionController.clear();
        _valorActual = 0.0;
        return;
      }

      if (tecla == '⌫') {
        if (texto.isEmpty) return;
        if (inicio != fin) {
          _expresionController.value = TextEditingValue(
            text: texto.replaceRange(inicio, fin, ''),
            selection: TextSelection.collapsed(offset: inicio),
          );
        } else if (inicio > 0) {
          _expresionController.value = TextEditingValue(
            text: texto.replaceRange(inicio - 1, inicio, ''),
            selection: TextSelection.collapsed(offset: inicio - 1),
          );
        }
        _evaluarExpresion();
        return;
      }

      if (tecla == '=') {
        if (texto.isNotEmpty) {
          _evaluarExpresion();
          final resultadoTexto = Formateadores.numeroLimpio(_valorActual);
          _expresionController.value = TextEditingValue(
            text: resultadoTexto,
            selection: TextSelection.collapsed(offset: resultadoTexto.length),
          );
        }
        return;
      }

      const operadores = ['+', '-', '×', '÷'];
      if (operadores.contains(tecla)) {
        if (inicio == 0 && fin == 0) return;
        if (inicio > 0 && operadores.contains(texto[inicio - 1])) {
          _expresionController.value = TextEditingValue(
            text: texto.replaceRange(inicio - 1, fin, tecla),
            selection: TextSelection.collapsed(offset: inicio),
          );
          _evaluarExpresion();
          return;
        }
      }

      if (tecla == '.') {
        final antes = texto.substring(0, inicio);
        final despues = texto.substring(fin);
        final bloqueIzq = antes.split(RegExp(r'[+\-×÷]')).last;
        final bloqueDer = despues.split(RegExp(r'[+\-×÷]')).first;
        if (bloqueIzq.contains('.') || bloqueDer.contains('.')) return;

        final insercion = bloqueIzq.isEmpty ? '0.' : '.';
        _expresionController.value = TextEditingValue(
          text: texto.replaceRange(inicio, fin, insercion),
          selection:
              TextSelection.collapsed(offset: inicio + insercion.length),
        );
        _evaluarExpresion();
        return;
      }

      _expresionController.value = TextEditingValue(
        text: texto.replaceRange(inicio, fin, tecla),
        selection: TextSelection.collapsed(offset: inicio + tecla.length),
      );
      _evaluarExpresion();
    });
  }

  void _evaluarExpresion() {
    final raw = _expresionController.text.trim();
    if (raw.isEmpty) {
      _valorActual = 0.0;
      return;
    }

    try {
      String limpia = raw.replaceAll('×', '*').replaceAll('÷', '/');
      limpia = limpia.replaceAll(RegExp(r'^[+*/]+'), '');
      limpia = limpia.replaceAll(RegExp(r'[+\-*/.]+$'), '');

      if (limpia.isEmpty) {
        _valorActual = 0.0;
        return;
      }

      final parser = ShuntingYardParser();
      final exp = parser.parse(limpia);
      final eval = RealEvaluator(ContextModel()).evaluate(exp).toDouble();

      if (!eval.isNaN && !eval.isInfinite && eval >= 0) {
        _valorActual = eval;
      }
    } catch (_) {}
  }

  void _copiarMonto(double valor, String etiqueta) {
    final textoPlano = valor.toStringAsFixed(2).replaceAll('.', ',');
    Clipboard.setData(ClipboardData(text: textoPlano));
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$etiqueta copiado: $textoPlano'),
        duration: const Duration(milliseconds: 1100),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _abrirDialogoTasaManual() async {
    final nuevaTasa = await showDialog<double>(
      context: context,
      builder: (_) => DialogoTasaManual(
        tasaInicial: _tasaSeleccionada?.promedio,
      ),
    );

    if (nuevaTasa != null && mounted) {
      setState(() {
        final manual = TasaModel(
          fuente: 'manual',
          nombre: 'Manual',
          promedio: nuevaTasa,
          fechaActualizacion: 'Fijada por ti',
        );
        _tasas.removeWhere((t) => t.fuente == 'manual');
        _tasas.add(manual);
        _tasaSeleccionada = manual;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tasaActual = _tasaSeleccionada?.promedio ?? 0.0;
    final fuente = _tasaSeleccionada?.fuente;
    final esEuro = fuente == 'euro';
    final esBinance = fuente == 'binance';
    final esUsdt = fuente == 'usdt';

    final String etiquetaDivisa =
        esEuro ? 'EUR' : (esBinance ? 'BINANCE' : (esUsdt ? 'USDT' : 'USD'));
    final String simboloDivisa = esEuro ? '€' : '\$';
    final String nombreDivisaCopia = esEuro
        ? 'Euros'
        : (esBinance ? 'Binance (USDT)' : (esUsdt ? 'USDT' : 'Dólares'));
    final String monedaActivaVisor = _editandoDivisa
        ? (esEuro
            ? 'Euros (€)'
            : (esBinance
                ? 'Binance (USDT)'
                : (esUsdt ? 'USDT (\$)' : 'Dólares (\$)')))
        : 'Bolívares (Bs.)';

    final double montoDivisa = _editandoDivisa
        ? _valorActual
        : (tasaActual > 0 ? _valorActual / tasaActual : 0.0);

    final double montoBs =
        _editandoDivisa ? _valorActual * tasaActual : _valorActual;

    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                BarraTasas(
                  key: _keyBarraTasas,
                  tasas: _tasas,
                  tasaSeleccionada: _tasaSeleccionada,
                  cargando: _cargando,
                  desdeCache: _desdeCache,
                  esModoOscuro: widget.esModoOscuro,
                  onSeleccionarTasa: (tasa) =>
                      setState(() => _tasaSeleccionada = tasa),
                  onAbrirManual: _abrirDialogoTasaManual,
                  onAlternarTema: widget.onToggleTema,
                  onRefrescar: _cargarTasas,
                  onMostrarGuia: () => setState(() => _mostrarGuia = true),
                ),
                Expanded(
                  flex: 3,
                  child: VisorExpresion(
                    key: _keyVisor,
                    controller: _expresionController,
                    focusNode: _expresionFocus,
                    monedaActiva: monedaActivaVisor,
                  ),
                ),
                Padding(
                  key: _keyResultados,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: CajaResultadoMoneda(
                          etiqueta: etiquetaDivisa,
                          simbolo: simboloDivisa,
                          monto: Formateadores.moneda(montoDivisa),
                          activa: _editandoDivisa,
                          onTap: () => _cambiarMonedaActiva(true),
                          onCopiar: () =>
                              _copiarMonto(montoDivisa, nombreDivisaCopia),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Tooltip(
                          message: 'Invertir moneda',
                          child: Material(
                            color: colors.primaryContainer,
                            shape: const CircleBorder(),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () =>
                                  _cambiarMonedaActiva(!_editandoDivisa),
                              child: Padding(
                                padding: const EdgeInsets.all(8),
                                child: Icon(
                                  Icons.swap_horiz_rounded,
                                  size: 20,
                                  color: colors.primary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: CajaResultadoMoneda(
                          etiqueta: 'BS.',
                          simbolo: 'Bs.',
                          monto: Formateadores.moneda(montoBs),
                          activa: !_editandoDivisa,
                          onTap: () => _cambiarMonedaActiva(false),
                          onCopiar: () => _copiarMonto(montoBs, 'Bolívares'),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 5,
                  child: TecladoCalculadora(
                    key: _keyTeclado,
                    editandoDivisa: _editandoDivisa,
                    simboloDivisa: simboloDivisa,
                    onTeclaPresionada: _presionarTecla,
                    onConvertirTermino: _convertirTerminoActual,
                    keyBotonConvertir: _keyConvertir,
                  ),
                ),
              ],
            ),
          ),
          if (_mostrarGuia)
            Positioned.fill(
              child: GuiaStepper(
                onFinalizar: _completarGuia,
                pasos: [
                  PasoGuia(
                    targetKey: _keyBarraTasas,
                    titulo: 'Tasas de cambio',
                    descripcion:
                        'Elige Dólar BCV, Euro, USDT, Binance o fija una tasa manual. Aquí también cambias el tema o actualizas.',
                    icono: Icons.account_balance_rounded,
                  ),
                  PasoGuia(
                    targetKey: _keyVisor,
                    titulo: 'Visor de operaciones',
                    descripcion:
                        'Muestra tus sumas y cálculos. El punto morado indica en qué moneda estás escribiendo.',
                    icono: Icons.calculate_outlined,
                  ),
                  PasoGuia(
                    targetKey: _keyResultados,
                    titulo: 'Resultados e intercambio',
                    descripcion:
                        'Toca una tarjeta o el botón central para cambiar de moneda, o usa el ícono de copiar.',
                    icono: Icons.swap_horiz_rounded,
                  ),
                  PasoGuia(
                    targetKey: _keyTeclado,
                    titulo: 'Panel de calculadora',
                    descripcion:
                        'Ingresa montos y operaciones con C para limpiar, ⌫ para borrar y = para calcular.',
                    icono: Icons.dialpad_rounded,
                  ),
                  PasoGuia(
                    targetKey: _keyConvertir,
                    titulo: 'Conversión rápida',
                    descripcion:
                        'Convierte solo el número donde está el cursor sin perder el resto de tu operación.',
                    icono: Icons.currency_exchange_rounded,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}