import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class MySqlHelper {
  // Configuración del host dinámico para conectar desde web, emulador Android o escritorio
  static final String _baseUrl = kIsWeb 
      ? 'http://localhost:3000/hometask_api/api.php' 
      : (defaultTargetPlatform == TargetPlatform.android 
          ? 'http://10.0.2.2:3000/hometask_api/api.php' 
          : 'http://localhost:3000/hometask_api/api.php');

  // Método auxiliar para realizar peticiones POST a la API PHP en XAMPP
  static Future<dynamic> post(String action, [Map<String, dynamic>? params]) async {
    final Map<String, dynamic> body = {'action': action};
    if (params != null) {
      body.addAll(params);
    }

    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map && decoded.containsKey('error')) {
          throw Exception(decoded['error']);
        }
        return decoded;
      } else {
        throw Exception('Error del servidor: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error en la petición API HTTP ($action): $e');
      rethrow;
    }
  }
}
