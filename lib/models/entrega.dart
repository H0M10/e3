/// Modelo de Entrega
class Entrega {
  final int id;
  final int paqueteId;
  final String? codigoPaquete;
  final String? destinatario;
  final double latitudEntrega;
  final double longitudEntrega;
  final double? precisionGps;
  final String? fotoEvidenciaUrl;
  final String? notas;
  final String? recibioNombre;
  final String estadoEntrega;
  final String? motivoFallo;
  final DateTime? fechaEntrega;

  Entrega({
    required this.id,
    required this.paqueteId,
    this.codigoPaquete,
    this.destinatario,
    required this.latitudEntrega,
    required this.longitudEntrega,
    this.precisionGps,
    this.fotoEvidenciaUrl,
    this.notas,
    this.recibioNombre,
    required this.estadoEntrega,
    this.motivoFallo,
    this.fechaEntrega,
  });

  factory Entrega.fromJson(Map<String, dynamic> json) {
    return Entrega(
      id: json['id'],
      paqueteId: json['paquete_id'],
      codigoPaquete: json['codigo_paquete'],
      destinatario: json['destinatario'],
      latitudEntrega: json['latitud_entrega'].toDouble(),
      longitudEntrega: json['longitud_entrega'].toDouble(),
      precisionGps: json['precision_gps']?.toDouble(),
      fotoEvidenciaUrl: json['foto_evidencia_url'],
      notas: json['notas'],
      recibioNombre: json['recibio_nombre'],
      estadoEntrega: json['estado_entrega'],
      motivoFallo: json['motivo_fallo'],
      fechaEntrega: json['fecha_entrega'] != null
          ? DateTime.parse(json['fecha_entrega'])
          : null,
    );
  }

  String get estadoTexto {
    switch (estadoEntrega) {
      case 'exitosa':
        return 'Exitosa';
      case 'fallida':
        return 'Fallida';
      case 'parcial':
        return 'Parcial';
      default:
        return estadoEntrega;
    }
  }
}
