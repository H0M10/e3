/// Configuración de la API
class ApiConfig {
  // Cambiar esta URL según el entorno
  // Para emulador Android: 10.0.2.2
  // Para dispositivo físico: IP de tu computadora
  // Para web: localhost
  static const String baseUrl = 'http://127.0.0.1:8000';
  
  // Endpoints de autenticación
  static const String login = '/api/auth/login';
  static const String logout = '/api/auth/logout';
  static const String me = '/api/auth/me';
  static const String validateToken = '/api/auth/validate-token';
  
  // Endpoints de paquetes
  static const String misPaquetes = '/api/paquetes/mis-paquetes';
  static const String paqueteDetail = '/api/paquetes'; // + /{id}
  static const String iniciarRuta = '/api/paquetes'; // + /{id}/iniciar-ruta
  
  // Endpoints de entregas
  static const String registrarEntrega = '/api/entregas/registrar';
  static const String misEntregas = '/api/entregas/mis-entregas';
  
  // Timeout de conexión
  static const Duration timeout = Duration(seconds: 30);
}
