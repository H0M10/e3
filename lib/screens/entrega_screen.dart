import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:e3/models/paquete.dart';
import 'package:e3/providers/paquetes_provider.dart';
import 'package:e3/services/location_service.dart';
import 'package:e3/config/theme.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

/// Pantalla de registro de entrega
class EntregaScreen extends StatefulWidget {
  final Paquete paquete;

  const EntregaScreen({
    super.key,
    required this.paquete,
  });

  @override
  State<EntregaScreen> createState() => _EntregaScreenState();
}

class _EntregaScreenState extends State<EntregaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notasController = TextEditingController();
  final _recibioController = TextEditingController();
  
  XFile? _foto;
  String? _fotoBase64;
  Position? _ubicacion;
  bool _isLoadingLocation = false;
  bool _isSubmitting = false;
  String _estadoEntrega = 'exitosa';
  String? _motivoFallo;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _obtenerUbicacion();
  }

  @override
  void dispose() {
    _notasController.dispose();
    _recibioController.dispose();
    super.dispose();
  }

  Future<void> _obtenerUbicacion() async {
    setState(() {
      _isLoadingLocation = true;
    });

    try {
      final hasPermission = await locationService.checkAndRequestPermission();
      
      if (!hasPermission) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Se requieren permisos de ubicación'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }

      final position = await locationService.getCurrentPosition();
      
      if (mounted) {
        setState(() {
          _ubicacion = position;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al obtener ubicación: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingLocation = false;
        });
      }
    }
  }

  Future<void> _tomarFoto() async {
    try {
      final XFile? foto = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );

      if (foto != null) {
        // Convertir a base64
        final bytes = await foto.readAsBytes();
        final base64String = base64Encode(bytes);

        setState(() {
          _foto = foto;
          _fotoBase64 = 'data:image/jpeg;base64,$base64String';
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al tomar foto: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _seleccionarFoto() async {
    try {
      final XFile? foto = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );

      if (foto != null) {
        final bytes = await foto.readAsBytes();
        final base64String = base64Encode(bytes);

        setState(() {
          _foto = foto;
          _fotoBase64 = 'data:image/jpeg;base64,$base64String';
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al seleccionar foto: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _registrarEntrega() async {
    if (_ubicacion == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Esperando ubicación GPS...'),
          backgroundColor: Colors.orange,
        ),
      );
      await _obtenerUbicacion();
      if (_ubicacion == null) return;
    }

    if (_foto == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Debe tomar una foto como evidencia'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_estadoEntrega == 'fallida' && (_motivoFallo == null || _motivoFallo!.isEmpty)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Debe indicar el motivo del fallo'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final provider = Provider.of<PaquetesProvider>(context, listen: false);

      final result = await provider.registrarEntrega(
        paqueteId: widget.paquete.id,
        latitud: _ubicacion!.latitude,
        longitud: _ubicacion!.longitude,
        precisionGps: _ubicacion!.accuracy,
        fotoBase64: _fotoBase64,
        notas: _notasController.text.isNotEmpty ? _notasController.text : null,
        recibioNombre: _recibioController.text.isNotEmpty ? _recibioController.text : null,
        estadoEntrega: _estadoEntrega,
        motivoFallo: _motivoFallo,
      );

      if (result != null && mounted) {
        await _mostrarConfirmacion(result);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.error ?? 'Error al registrar entrega'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  Future<void> _mostrarConfirmacion(Map<String, dynamic> result) async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              _estadoEntrega == 'exitosa' ? Icons.check_circle : Icons.warning,
              color: _estadoEntrega == 'exitosa' ? Colors.green : Colors.orange,
            ),
            const SizedBox(width: 8),
            const Text('Entrega Registrada'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Paquete: ${widget.paquete.codigoPaquete}'),
            const SizedBox(height: 8),
            Text('Estado: ${_estadoEntrega == 'exitosa' ? 'Entregado' : 'No entregado'}'),
            const SizedBox(height: 8),
            Text(
              'Coordenadas: ${_ubicacion!.latitude.toStringAsFixed(6)}, ${_ubicacion!.longitude.toStringAsFixed(6)}',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop(); // Cerrar diálogo
              Navigator.of(context).pop(); // Volver a la lista
              Navigator.of(context).pop(); // Volver al home
            },
            child: const Text('ACEPTAR'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registrar Entrega'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Info del paquete
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.paquete.codigoPaquete,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.paquete.destinatarioNombre,
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.paquete.direccionCompleta,
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Sección GPS
              _buildSeccion(
                titulo: 'Ubicación GPS',
                icono: Icons.gps_fixed,
                child: _buildUbicacionWidget(),
              ),
              const SizedBox(height: 24),

              // Sección Foto
              _buildSeccion(
                titulo: 'Foto de Evidencia',
                icono: Icons.camera_alt,
                child: _buildFotoWidget(),
              ),
              const SizedBox(height: 24),

              // Estado de entrega
              _buildSeccion(
                titulo: 'Estado de Entrega',
                icono: Icons.assignment_turned_in,
                child: _buildEstadoWidget(),
              ),
              const SizedBox(height: 24),

              // Quien recibió
              TextFormField(
                controller: _recibioController,
                decoration: const InputDecoration(
                  labelText: 'Nombre de quien recibe (opcional)',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 16),

              // Notas
              TextFormField(
                controller: _notasController,
                decoration: const InputDecoration(
                  labelText: 'Notas adicionales (opcional)',
                  prefixIcon: Icon(Icons.note),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 32),

              // Botón de enviar
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: _isSubmitting ? null : _registrarEntrega,
                  icon: _isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.check),
                  label: Text(
                    _isSubmitting ? 'ENVIANDO...' : 'PAQUETE ENTREGADO',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.successColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSeccion({
    required String titulo,
    required IconData icono,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icono, color: AppTheme.primaryColor),
            const SizedBox(width: 8),
            Text(
              titulo,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        child,
      ],
    );
  }

  Widget _buildUbicacionWidget() {
    if (_isLoadingLocation) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 12),
            Text('Obteniendo ubicación...'),
          ],
        ),
      );
    }

    if (_ubicacion == null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.red.shade200),
        ),
        child: Column(
          children: [
            const Icon(Icons.location_off, color: Colors.red, size: 32),
            const SizedBox(height: 8),
            const Text('No se pudo obtener la ubicación'),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _obtenerUbicacion,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Colors.green, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Ubicación obtenida',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
                Text(
                  'Lat: ${_ubicacion!.latitude.toStringAsFixed(6)}',
                  style: const TextStyle(fontSize: 12),
                ),
                Text(
                  'Lng: ${_ubicacion!.longitude.toStringAsFixed(6)}',
                  style: const TextStyle(fontSize: 12),
                ),
                Text(
                  'Precisión: ±${_ubicacion!.accuracy.toStringAsFixed(0)}m',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: _obtenerUbicacion,
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar ubicación',
          ),
        ],
      ),
    );
  }

  Widget _buildFotoWidget() {
    if (_foto == null) {
      return Container(
        height: 200,
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300, style: BorderStyle.solid),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.camera_alt, size: 48, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: _tomarFoto,
                  icon: const Icon(Icons.camera),
                  label: const Text('Cámara'),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: _seleccionarFoto,
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Galería'),
                ),
              ],
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: kIsWeb
              ? Image.network(
                  _foto!.path,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                )
              : Image.file(
                  File(_foto!.path),
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            OutlinedButton.icon(
              onPressed: _tomarFoto,
              icon: const Icon(Icons.camera),
              label: const Text('Cambiar foto'),
            ),
            const SizedBox(width: 12),
            OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  _foto = null;
                  _fotoBase64 = null;
                });
              },
              icon: const Icon(Icons.delete),
              label: const Text('Eliminar'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEstadoWidget() {
    return Column(
      children: [
        ListTile(
          title: const Text('Entrega Exitosa'),
          subtitle: const Text('El paquete fue entregado correctamente'),
          leading: Radio<String>(
            value: 'exitosa',
            groupValue: _estadoEntrega,
            activeColor: Colors.green,
            onChanged: (value) {
              setState(() {
                _estadoEntrega = value!;
                _motivoFallo = null;
              });
            },
          ),
        ),
        ListTile(
          title: const Text('Entrega Fallida'),
          subtitle: const Text('No se pudo entregar el paquete'),
          leading: Radio<String>(
            value: 'fallida',
            groupValue: _estadoEntrega,
            activeColor: Colors.red,
            onChanged: (value) {
              setState(() {
                _estadoEntrega = value!;
              });
            },
          ),
        ),
        if (_estadoEntrega == 'fallida') ...[
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            decoration: const InputDecoration(
              labelText: 'Motivo del fallo',
              border: OutlineInputBorder(),
            ),
            value: _motivoFallo ?? 'no_encontrado',
            items: const [
              DropdownMenuItem(value: 'no_encontrado', child: Text('Destinatario no encontrado')),
              DropdownMenuItem(value: 'direccion_incorrecta', child: Text('Dirección incorrecta')),
              DropdownMenuItem(value: 'rechazado', child: Text('Paquete rechazado')),
              DropdownMenuItem(value: 'cerrado', child: Text('Establecimiento cerrado')),
              DropdownMenuItem(value: 'otro', child: Text('Otro motivo')),
            ],
            onChanged: (value) {
              setState(() {
                _motivoFallo = value;
              });
            },
          ),
        ],
      ],
    );
  }
}
