import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/tasa_model.dart';

class ResultadoTasas {
  final List<TasaModel> tasas;
  final bool desdeCache;

  ResultadoTasas({required this.tasas, required this.desdeCache});
}

class TasaService {
  static const String _urlDolares = 'https://ve.dolarapi.com/v1/dolares';
  static const String _urlEuroOficial =
      'https://ve.dolarapi.com/v1/euros/oficial';
  static const String _urlBinanceP2P =
      'https://p2p.binance.com/bapi/c2c/v2/friendly/c2c/adv/search';
  static const String _cacheKey = 'tasas_guardadas_v4';

  Future<ResultadoTasas> obtenerTasas() async {
    try {
      // Consultamos DolarApi (Dólar/Euro) y Binance P2P en paralelo
      final resultados = await Future.wait([
        _safeGet(_urlDolares),
        _safeGet(_urlEuroOficial),
        _obtenerTasaBinanceP2P(),
      ]);

      final resDolares = resultados[0] as http.Response?;
      final resEuro = resultados[1] as http.Response?;
      final double? tasaBinance = resultados[2] as double?;

      final List<TasaModel> tasasFiltradas = [];
      List<Map<String, dynamic>> mapasDolares = [];

      if (resDolares != null && resDolares.statusCode == 200) {
        final List<dynamic> listaDolares = json.decode(resDolares.body);
        mapasDolares = listaDolares.whereType<Map<String, dynamic>>().toList();

        // 1. Dólar BCV (Oficial)
        final oficialRaw = mapasDolares.firstWhere(
          (item) =>
              (item['fuente'] ?? '').toString().toLowerCase() == 'oficial',
          orElse: () => {},
        );
        if (oficialRaw.isNotEmpty && (oficialRaw['promedio'] ?? 0) > 0) {
          tasasFiltradas.add(
            TasaModel(
              fuente: 'bcv',
              nombre: 'Dólar BCV',
              promedio: (oficialRaw['promedio'] as num).toDouble(),
              fechaActualizacion:
                  (oficialRaw['fechaActualizacion'] ?? '').toString(),
            ),
          );
        }
      }

      // 2. Euro BCV (Oficial)
      if (resEuro != null && resEuro.statusCode == 200) {
        final Map<String, dynamic> euroRaw = json.decode(resEuro.body);
        if ((euroRaw['promedio'] ?? 0) > 0) {
          tasasFiltradas.add(
            TasaModel(
              fuente: 'euro',
              nombre: 'Euro BCV',
              promedio: (euroRaw['promedio'] as num).toDouble(),
              fechaActualizacion:
                  (euroRaw['fechaActualizacion'] ?? '').toString(),
            ),
          );
        }
      }

      // 3. USDT (Paralelo desde DolarApi)
      if (mapasDolares.isNotEmpty) {
        final paraleloRaw = mapasDolares.firstWhere(
          (item) =>
              (item['fuente'] ?? '').toString().toLowerCase() == 'paralelo',
          orElse: () => {},
        );
        if (paraleloRaw.isNotEmpty && (paraleloRaw['promedio'] ?? 0) > 0) {
          tasasFiltradas.add(
            TasaModel(
              fuente: 'usdt',
              nombre: 'USDT',
              promedio: (paraleloRaw['promedio'] as num).toDouble(),
              fechaActualizacion:
                  (paraleloRaw['fechaActualizacion'] ?? '').toString(),
            ),
          );
        }
      }

      // 4. Binance (Directo de Binance P2P)
      if (tasaBinance != null && tasaBinance > 0) {
        tasasFiltradas.add(
          TasaModel(
            fuente: 'binance',
            nombre: 'Binance',
            promedio: tasaBinance,
            fechaActualizacion: DateTime.now().toIso8601String(),
          ),
        );
      }

      if (tasasFiltradas.isNotEmpty) {
        await _guardarEnCache(tasasFiltradas);
        return ResultadoTasas(tasas: tasasFiltradas, desdeCache: false);
      }
    } catch (_) {
      // Si falla la red, cargamos desde el almacenamiento local
    }

    final tasasCacheadas = await _leerDesdeCache();
    return ResultadoTasas(tasas: tasasCacheadas, desdeCache: true);
  }

  Future<http.Response?> _safeGet(String url) async {
    try {
      return await http.get(Uri.parse(url)).timeout(const Duration(seconds: 6));
    } catch (_) {
      return null;
    }
  }

  Future<double?> _obtenerTasaBinanceP2P() async {
    try {
      final response = await http
          .post(
            Uri.parse(_urlBinanceP2P),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: json.encode({
              'fiat': 'VES',
              'page': 1,
              'rows': 8,
              'tradeType': 'BUY',
              'asset': 'USDT',
              'countries': [],
              'proMerchantAds': false,
              'publisherType': 'merchant',
            }),
          )
          .timeout(const Duration(seconds: 6));

      if (response.statusCode != 200) return null;

      final Map<String, dynamic> decoded = json.decode(response.body);
      final List<dynamic> anuncios = decoded['data'] ?? [];
      final List<double> precios = [];

      for (final item in anuncios) {
        if (item is Map<String, dynamic> &&
            item['adv'] is Map<String, dynamic>) {
          final precioStr = (item['adv']['price'] ?? '').toString();
          final precio = double.tryParse(precioStr);
          if (precio != null && precio > 0) {
            precios.add(precio);
          }
        }
      }

      if (precios.isEmpty) return null;

      // Descartamos el primer anuncio si hay suficientes para evitar precios gancho
      final muestra = precios.length > 3 ? precios.sublist(1) : precios;
      final suma = muestra.reduce((a, b) => a + b);
      return suma / muestra.length;
    } catch (_) {
      return null;
    }
  }

  Future<void> _guardarEnCache(List<TasaModel> tasas) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = json.encode(tasas.map((t) => t.toJson()).toList());
    await prefs.setString(_cacheKey, jsonString);
  }

  Future<List<TasaModel>> _leerDesdeCache() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_cacheKey);

    if (jsonString != null && jsonString.isNotEmpty) {
      final List<dynamic> decodificado = json.decode(jsonString);
      return decodificado
          .map((item) => TasaModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    return [
      TasaModel(
        fuente: 'bcv',
        nombre: 'Dólar BCV',
        promedio: 0.0,
        fechaActualizacion: '',
      ),
    ];
  }
}