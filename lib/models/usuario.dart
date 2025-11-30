/// Modelo de Usuario/Agente
class Usuario {
  final int id;
  final String username;
  final String email;
  final String nombreCompleto;
  final String? telefono;
  final bool activo;
  final DateTime? fechaRegistro;
  final DateTime? ultimoAcceso;

  Usuario({
    required this.id,
    required this.username,
    required this.email,
    required this.nombreCompleto,
    this.telefono,
    this.activo = true,
    this.fechaRegistro,
    this.ultimoAcceso,
  });

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      id: json['id'],
      username: json['username'],
      email: json['email'],
      nombreCompleto: json['nombre_completo'],
      telefono: json['telefono'],
      activo: json['activo'] ?? true,
      fechaRegistro: json['fecha_registro'] != null
          ? DateTime.parse(json['fecha_registro'])
          : null,
      ultimoAcceso: json['ultimo_acceso'] != null
          ? DateTime.parse(json['ultimo_acceso'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'nombre_completo': nombreCompleto,
      'telefono': telefono,
      'activo': activo,
    };
  }
}
