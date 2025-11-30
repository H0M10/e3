/// Modelo de Paquete
class Paquete {
  final int id;
  final String codigoPaquete;
  final String? descripcion;
  final String destinatarioNombre;
  final String? destinatarioTelefono;
  final String direccionCompleta;
  final String direccionCalle;
  final String? direccionColonia;
  final String direccionCiudad;
  final String direccionEstado;
  final String? direccionCp;
  final String? direccionReferencias;
  final double? latitudDestino;
  final double? longitudDestino;
  final String estado;
  final double? pesoKg;
  final DateTime? fechaEntregaEstimada;
  final DateTime? fechaRegistro;

  Paquete({
    required this.id,
    required this.codigoPaquete,
    this.descripcion,
    required this.destinatarioNombre,
    this.destinatarioTelefono,
    required this.direccionCompleta,
    required this.direccionCalle,
    this.direccionColonia,
    required this.direccionCiudad,
    required this.direccionEstado,
    this.direccionCp,
    this.direccionReferencias,
    this.latitudDestino,
    this.longitudDestino,
    required this.estado,
    this.pesoKg,
    this.fechaEntregaEstimada,
    this.fechaRegistro,
  });

  factory Paquete.fromJson(Map<String, dynamic> json) {
    return Paquete(
      id: json['id'],
      codigoPaquete: json['codigo_paquete'],
      descripcion: json['descripcion'],
      destinatarioNombre: json['destinatario_nombre'],
      destinatarioTelefono: json['destinatario_telefono'],
      direccionCompleta: json['direccion_completa'] ?? '',
      direccionCalle: json['direccion_calle'] ?? '',
      direccionColonia: json['direccion_colonia'],
      direccionCiudad: json['direccion_ciudad'] ?? '',
      direccionEstado: json['direccion_estado'] ?? '',
      direccionCp: json['direccion_cp'],
      direccionReferencias: json['direccion_referencias'],
      latitudDestino: json['latitud_destino']?.toDouble(),
      longitudDestino: json['longitud_destino']?.toDouble(),
      estado: json['estado'],
      pesoKg: json['peso_kg']?.toDouble(),
      fechaEntregaEstimada: json['fecha_entrega_estimada'] != null
          ? DateTime.parse(json['fecha_entrega_estimada'])
          : null,
      fechaRegistro: json['fecha_registro'] != null
          ? DateTime.parse(json['fecha_registro'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'codigo_paquete': codigoPaquete,
      'descripcion': descripcion,
      'destinatario_nombre': destinatarioNombre,
      'destinatario_telefono': destinatarioTelefono,
      'direccion_completa': direccionCompleta,
      'direccion_calle': direccionCalle,
      'direccion_colonia': direccionColonia,
      'direccion_ciudad': direccionCiudad,
      'direccion_estado': direccionEstado,
      'direccion_cp': direccionCp,
      'direccion_referencias': direccionReferencias,
      'latitud_destino': latitudDestino,
      'longitud_destino': longitudDestino,
      'estado': estado,
      'peso_kg': pesoKg,
    };
  }

  String get estadoTexto {
    switch (estado) {
      case 'pendiente':
        return 'Pendiente';
      case 'en_ruta':
        return 'En Ruta';
      case 'entregado':
        return 'Entregado';
      case 'no_entregado':
        return 'No Entregado';
      case 'devuelto':
        return 'Devuelto';
      default:
        return estado;
    }
  }

  bool get tieneCoordenadasDestino =>
      latitudDestino != null && longitudDestino != null;
}
