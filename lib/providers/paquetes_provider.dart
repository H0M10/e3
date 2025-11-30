import 'package:flutter/material.dart';
import 'package:e3/models/paquete.dart';
import 'package:e3/models/entrega.dart';
import 'package:e3/services/api_service.dart';

/// Provider para manejo de paquetes y entregas
class PaquetesProvider with ChangeNotifier {
  List<Paquete> _paquetes = [];
  List<Entrega> _entregas = [];
  bool _isLoading = false;
  String? _error;

  List<Paquete> get paquetes => _paquetes;
  List<Paquete> get paquetesPendientes =>
      _paquetes.where((p) => p.estado == 'pendiente' || p.estado == 'en_ruta').toList();
  List<Entrega> get entregas => _entregas;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Cargar paquetes del agente
  Future<void> loadPaquetes({String? estado}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await apiService.getMisPaquetes(estado: estado);
      _paquetes = data.map((json) => Paquete.fromJson(json)).toList();
      _error = null;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Iniciar ruta de un paquete
  Future<bool> iniciarRuta(int paqueteId) async {
    try {
      await apiService.iniciarRuta(paqueteId);
      
      // Actualizar estado local
      final index = _paquetes.indexWhere((p) => p.id == paqueteId);
      if (index != -1) {
        final paquete = _paquetes[index];
        _paquetes[index] = Paquete(
          id: paquete.id,
          codigoPaquete: paquete.codigoPaquete,
          descripcion: paquete.descripcion,
          destinatarioNombre: paquete.destinatarioNombre,
          destinatarioTelefono: paquete.destinatarioTelefono,
          direccionCompleta: paquete.direccionCompleta,
          direccionCalle: paquete.direccionCalle,
          direccionColonia: paquete.direccionColonia,
          direccionCiudad: paquete.direccionCiudad,
          direccionEstado: paquete.direccionEstado,
          direccionCp: paquete.direccionCp,
          direccionReferencias: paquete.direccionReferencias,
          latitudDestino: paquete.latitudDestino,
          longitudDestino: paquete.longitudDestino,
          estado: 'en_ruta',
          pesoKg: paquete.pesoKg,
          fechaEntregaEstimada: paquete.fechaEntregaEstimada,
          fechaRegistro: paquete.fechaRegistro,
        );
        notifyListeners();
      }
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  /// Registrar una entrega
  Future<Map<String, dynamic>?> registrarEntrega({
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
    _isLoading = true;
    notifyListeners();

    try {
      final result = await apiService.registrarEntrega(
        paqueteId: paqueteId,
        latitud: latitud,
        longitud: longitud,
        precisionGps: precisionGps,
        fotoBase64: fotoBase64,
        notas: notas,
        recibioNombre: recibioNombre,
        estadoEntrega: estadoEntrega,
        motivoFallo: motivoFallo,
      );

      // Remover paquete de la lista de pendientes
      _paquetes.removeWhere((p) => p.id == paqueteId);
      
      _isLoading = false;
      notifyListeners();
      return result;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  /// Cargar historial de entregas
  Future<void> loadEntregas({int limit = 50}) async {
    _isLoading = true;
    notifyListeners();

    try {
      final data = await apiService.getMisEntregas(limit: limit);
      _entregas = data.map((json) => Entrega.fromJson(json)).toList();
      _error = null;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Obtener paquete por ID
  Paquete? getPaqueteById(int id) {
    try {
      return _paquetes.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Limpiar datos
  void clear() {
    _paquetes = [];
    _entregas = [];
    _error = null;
    notifyListeners();
  }

  /// Limpiar error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
