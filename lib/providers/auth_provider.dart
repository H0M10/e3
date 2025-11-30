import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:e3/models/usuario.dart';
import 'package:e3/services/api_service.dart';

/// Provider para manejo de autenticación
class AuthProvider with ChangeNotifier {
  Usuario? _usuario;
  String? _token;
  bool _isLoading = false;
  String? _error;

  Usuario? get usuario => _usuario;
  String? get token => _token;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _token != null && _usuario != null;

  AuthProvider() {
    _loadSavedSession();
  }

  /// Cargar sesión guardada
  Future<void> _loadSavedSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _token = prefs.getString('auth_token');
      
      if (_token != null) {
        apiService.setToken(_token!);
        
        // Validar token con el servidor
        final isValid = await apiService.validateToken();
        if (isValid) {
          final userData = await apiService.getCurrentUser();
          _usuario = Usuario.fromJson(userData);
        } else {
          await _clearSession();
        }
      }
    } catch (e) {
      await _clearSession();
    }
    notifyListeners();
  }

  /// Iniciar sesión
  Future<bool> login(String username, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await apiService.login(username, password);
      
      _token = response['access_token'];
      _usuario = Usuario(
        id: response['agente_id'],
        username: username,
        email: '',
        nombreCompleto: response['nombre'],
      );

      // Guardar token
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', _token!);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Cerrar sesión
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      await apiService.logout();
    } catch (e) {
      // Ignorar errores de logout
    }

    await _clearSession();
    _isLoading = false;
    notifyListeners();
  }

  /// Limpiar sesión local
  Future<void> _clearSession() async {
    _token = null;
    _usuario = null;
    apiService.clearToken();
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  /// Verificar si hay sesión válida
  Future<bool> checkSession() async {
    if (_token == null) return false;
    
    try {
      return await apiService.validateToken();
    } catch (e) {
      return false;
    }
  }

  /// Limpiar error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
