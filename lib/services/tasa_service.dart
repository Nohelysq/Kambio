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
  static const String _cacheKey = 'tasas_guardadas_v2';

  Future<ResultadoTasas> obtenerTasas() async {
    try {
      // Consultamos ambos endpoints en paralelo para mayor velocidad
      final respuestas = await Future.wait([
        http.get(Uri.parse(_urlDolares)).timeout(const Duration(seconds: 6)),
        http
            .get(Uri.parse(_urlEuroOficial))
            .timeout(const Duration(seconds: 6)),
      ]);

      final resDolares = respuestas[0];
      final resEuro = respuestas[1];

      if (resDolares.statusCode == 200) {
        final List<dynamic> listaDolares = json.decode(resDolares.body);
        final mapasDolares = listaDolares.whereType<Map<String, dynamic>>().toList();
        final List<TasaModel> tasasFiltradas = [];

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

        // 2. Euro BCV (Oficial)
        if (resEuro.statusCode == 200) {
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

        // 3. USDT (Paralelo)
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

        if (tasasFiltradas.isNotEmpty) {
          await _guardarEnCache(tasasFiltradas);
          return ResultadoTasas(tasas: tasasFiltradas, desdeCache: false);
        }
      }
    } catch (_) {
      // Si falla la red, cargamos desde el almacenamiento local
    }

    final tasasCacheadas = await _leerDesdeCache();
    return ResultadoTasas(tasas: tasasCacheadas, desdeCache: true);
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