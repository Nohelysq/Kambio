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
  static const String _urlApi = 'https://ve.dolarapi.com/v1/dolares';
  static const String _cacheKey = 'tasas_guardadas_v1';

  Future<ResultadoTasas> obtenerTasas() async {
    try {
      final respuesta = await http
          .get(Uri.parse(_urlApi))
          .timeout(const Duration(seconds: 6));

      if (respuesta.statusCode == 200) {
        final List<dynamic> datos = json.decode(respuesta.body);
        final tasas = datos
            .map((item) => TasaModel.fromJson(item as Map<String, dynamic>))
            .where((t) => t.promedio > 0)
            .toList();

        if (tasas.isNotEmpty) {
          await _guardarEnCache(tasas);
          return ResultadoTasas(tasas: tasas, desdeCache: false);
        }
      }
    } catch (_) {
      // Si no hay internet o la API tarda demasiado, pasamos al respaldo local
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

    // Respaldo inicial por si es la primera vez que abre la app sin internet
    return [
      TasaModel(
        fuente: 'oficial',
        nombre: 'BCV (Oficial)',
        promedio: 0.0,
        fechaActualizacion: '',
      ),
    ];
  }
}