import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:e3/config/api_config.dart';

/// Servicio para comunicación con la API
class ApiService {
  String? _token;

  void setToken(String token) {
    _token = token;
  }

  void clearToken() {
    _token = null;
  }

  Map<String, String> get _headers {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (_token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  /// Login de usuario
  Future<Map<String, dynamic>> login(String username, String password) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.login}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username,
        'password': password,
      }),
    ).timeout(ApiConfig.timeout);

    final data = jsonDecode(response.body);
    
    if (response.statusCode == 200) {
      _token = data['access_token'];
      return data;
    } else {
      throw Exception(data['detail'] ?? 'Error de autenticación');
    }
  }

  /// Logout
  Future<void> logout() async {
    try {
      await http.post(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.logout}'),
        headers: _headers,
      ).timeout(ApiConfig.timeout);
    } finally {
      _token = null;
    }
  }

  /// Obtener información del usuario actual
  Future<Map<String, dynamic>> getCurrentUser() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.me}'),
      headers: _headers,
    ).timeout(ApiConfig.timeout);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al obtener información del usuario');
    }
  }

  /// Validar token
  Future<bool> validateToken() async {
    if (_token == null) return false;
    
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.validateToken}'),
        headers: _headers,
      ).timeout(ApiConfig.timeout);
      
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// Obtener paquetes del agente
  Future<List<Map<String, dynamic>>> getMisPaquetes({String? estado}) async {
    var url = '${ApiConfig.baseUrl}${ApiConfig.misPaquetes}';
    if (estado != null) {
      url += '?estado=$estado';
    }

    final response = await http.get(
      Uri.parse(url),
      headers: _headers,
    ).timeout(ApiConfig.timeout);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Error al obtener paquetes');
    }
  }

  /// Obtener detalle de un paquete
  Future<Map<String, dynamic>> getPaquete(int id) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.paqueteDetail}/$id'),
      headers: _headers,
    ).timeout(ApiConfig.timeout);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al obtener paquete');
    }
  }

  /// Iniciar ruta de un paquete
  Future<void> iniciarRuta(int paqueteId) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.iniciarRuta}/$paqueteId/iniciar-ruta'),
      headers: _headers,
    ).timeout(ApiConfig.timeout);

    if (response.statusCode != 200) {
      final data = jsonDecode(response.body);
      throw Exception(data['detail'] ?? 'Error al iniciar ruta');
    }
  }

  /// Registrar entrega
  Future<Map<String, dynamic>> registrarEntrega({
    required int paqueteId,
    required double latitud,
    required double longitud,
    double? precisionGps,
    String? fotoBase64,
    String? notas,
    String? recibioNombre,
    String estadoEntrega = 'exitosa',
    String? motivoFallo,
  }) async {
    final body = {
      'paquete_id': paqueteId,
      'latitud_entrega': latitud,
      'longitud_entrega': longitud,
      'precision_gps': precisionGps,
      'foto_evidencia_base64': fotoBase64,
      'notas': notas,
      'recibio_nombre': recibioNombre,
      'estado_entrega': estadoEntrega,
      'motivo_fallo': motivoFallo,
    };

    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.registrarEntrega}'),
      headers: _headers,
      body: jsonEncode(body),
    ).timeout(const Duration(seconds: 60)); // Mayor timeout para fotos

    final data = jsonDecode(response.body);
    
    if (response.statusCode == 200) {
      return data;
    } else {
      throw Exception(data['detail'] ?? 'Error al registrar entrega');
    }
  }

  /// Obtener historial de entregas
  Future<List<Map<String, dynamic>>> getMisEntregas({int limit = 50}) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.misEntregas}?limit=$limit'),
      headers: _headers,
    ).timeout(ApiConfig.timeout);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Error al obtener entregas');
    }
  }
}

// Instancia global del servicio
final apiService = ApiService();
