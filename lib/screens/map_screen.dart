import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:e3/config/theme.dart';
import 'package:e3/services/location_service.dart';
import 'package:e3/services/route_service.dart';

/// Pantalla de mapa con ruta real por calles usando OSRM
class MapScreen extends StatefulWidget {
  final double latitude;
  final double longitude;
  final String address;
  final String destinatario;

  const MapScreen({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.destinatario,
  });

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late final MapController _mapController;
  late final LatLng _destinoLocation;
  
  LatLng? _currentLocation;
  bool _isLoadingLocation = true;
  bool _isLoadingRoute = false;
  StreamSubscription<Position>? _positionStream;
  
  // Ruta calculada por OSRM
  RouteResult? _routeResult;
  List<LatLng> _routePoints = [];
  
  String _selectedMapStyle = 'streets';

  final Map<String, Map<String, String>> _mapStyles = {
    'streets': {
      'name': 'Calles',
      'url': 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
    },
    'satellite': {
      'name': 'Satélite',
      'url': 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}',
    },
    'dark': {
      'name': 'Oscuro',
      'url': 'https://cartodb-basemaps-a.global.ssl.fastly.net/dark_all/{z}/{x}/{y}.png',
    },
  };

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _destinoLocation = LatLng(widget.latitude, widget.longitude);
    _inicializar();
  }

  @override
  void dispose() {
    _positionStream?.cancel();
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _inicializar() async {
    await _obtenerUbicacionActual();
    _iniciarSeguimientoUbicacion();
  }

  Future<void> _obtenerUbicacionActual() async {
    setState(() => _isLoadingLocation = true);
    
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
        setState(() => _isLoadingLocation = false);
        return;
      }

      final position = await locationService.getCurrentPosition();
      
      if (position != null && mounted) {
        setState(() {
          _currentLocation = LatLng(position.latitude, position.longitude);
          _isLoadingLocation = false;
        });
        
        // Obtener ruta real por calles
        await _calcularRuta();
        _ajustarVistaParaRuta();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingLocation = false);
      }
    }
  }

  /// Calcular ruta real usando OSRM (sigue las calles reales)
  Future<void> _calcularRuta() async {
    if (_currentLocation == null) return;
    
    setState(() => _isLoadingRoute = true);
    
    try {
      final result = await routeService.getRoute(
        origin: _currentLocation!,
        destination: _destinoLocation,
      );
      
      if (mounted && result != null) {
        setState(() {
          _routeResult = result;
          _routePoints = result.points;
          _isLoadingRoute = false;
        });
      } else {
        // Si falla OSRM, usar línea recta como fallback
        setState(() {
          _routePoints = [_currentLocation!, _destinoLocation];
          _isLoadingRoute = false;
        });
      }
    } catch (e) {
      debugPrint('Error calculando ruta: $e');
      setState(() {
        _routePoints = [_currentLocation!, _destinoLocation];
        _isLoadingRoute = false;
      });
    }
  }

  void _iniciarSeguimientoUbicacion() {
    _positionStream = locationService.getPositionStream().listen(
      (Position position) {
        if (mounted) {
          final newLocation = LatLng(position.latitude, position.longitude);
          
          // Solo recalcular ruta si nos movimos más de 50 metros
          if (_currentLocation != null) {
            final distancia = locationService.calculateDistance(
              _currentLocation!.latitude,
              _currentLocation!.longitude,
              newLocation.latitude,
              newLocation.longitude,
            );
            
            if (distancia > 50) {
              setState(() => _currentLocation = newLocation);
              _calcularRuta();
            } else {
              setState(() => _currentLocation = newLocation);
            }
          } else {
            setState(() => _currentLocation = newLocation);
          }
        }
      },
    );
  }

  void _ajustarVistaParaRuta() {
    if (_currentLocation == null) return;

    final bounds = LatLngBounds.fromPoints([
      _currentLocation!,
      _destinoLocation,
    ]);

    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: bounds,
        padding: const EdgeInsets.all(80),
      ),
    );
  }

  Future<void> _abrirGoogleMaps() async {
    final url = Uri.parse(
      'https://www.google.com/maps/dir/?api=1'
      '&destination=${widget.latitude},${widget.longitude}'
      '&travelmode=driving'
    );
    
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _abrirWaze() async {
    final url = Uri.parse(
      'https://waze.com/ul?ll=${widget.latitude},${widget.longitude}&navigate=yes'
    );
    
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  void _mostrarOpcionesNavegacion() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              '🧭 Abrir navegación GPS',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.map, color: Colors.red.shade400, size: 28),
              ),
              title: const Text('Google Maps', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text('Navegación con voz'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                Navigator.pop(context);
                _abrirGoogleMaps();
              },
            ),
            const Divider(),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.cyan.shade50,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.navigation, color: Colors.cyan.shade600, size: 28),
              ),
              title: const Text('Waze', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text('Con tráfico en tiempo real'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                Navigator.pop(context);
                _abrirWaze();
              },
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  void _mostrarInstrucciones() {
    if (_routeResult == null || _routeResult!.steps.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay instrucciones disponibles')),
      );
      return;
    }
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.5,
        minChildSize: 0.3,
        maxChildSize: 0.8,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    '📍 Instrucciones de ruta',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  if (_routeResult != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        '${_routeResult!.distanceFormatted} • ${_routeResult!.durationFormatted}',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                itemCount: _routeResult!.steps.length,
                itemBuilder: (context, index) {
                  final step = _routeResult!.steps[index];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppTheme.primaryColor,
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                    title: Text(step.instruction),
                    subtitle: step.streetName.isNotEmpty
                        ? Text('${step.streetName} • ${step.distanceFormatted}')
                        : Text(step.distanceFormatted),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ruta de Entrega'),
        actions: [
          if (_routeResult != null)
            IconButton(
              icon: const Icon(Icons.list_alt),
              tooltip: 'Ver instrucciones',
              onPressed: _mostrarInstrucciones,
            ),
          IconButton(
            icon: const Icon(Icons.my_location),
            tooltip: 'Mi ubicación',
            onPressed: _currentLocation != null
                ? () => _mapController.move(_currentLocation!, 16)
                : null,
          ),
          IconButton(
            icon: const Icon(Icons.zoom_out_map),
            tooltip: 'Ver ruta completa',
            onPressed: _ajustarVistaParaRuta,
          ),
        ],
      ),
      body: Column(
        children: [
          // Panel de información
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.person, color: AppTheme.primaryColor),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.destinatario,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                    // Distancia y tiempo de OSRM
                    if (_routeResult != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.directions_car, color: Colors.white, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              '${_routeResult!.distanceFormatted} • ${_routeResult!.durationFormatted}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.location_on, color: Colors.red, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.address,
                        style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
                      ),
                    ),
                  ],
                ),
                if (_isLoadingRoute)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Row(
                      children: [
                        SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                        SizedBox(width: 8),
                        Text('Calculando ruta por calles...', style: TextStyle(fontSize: 12, color: Colors.grey)),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // Selector de estilo de mapa
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _mapStyles.entries.map((entry) {
                  final isSelected = _selectedMapStyle == entry.key;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(entry.value['name']!),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() => _selectedMapStyle = entry.key);
                      },
                      selectedColor: AppTheme.primaryColor.withValues(alpha: 0.2),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          // Mapa con ruta real
          Expanded(
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _destinoLocation,
                initialZoom: 14.0,
                minZoom: 5.0,
                maxZoom: 18.0,
              ),
              children: [
                // Capa de tiles
                TileLayer(
                  urlTemplate: _mapStyles[_selectedMapStyle]!['url']!,
                  userAgentPackageName: 'com.paquexpress.e3',
                  maxZoom: 19,
                ),
                
                // RUTA REAL POR CALLES (polyline de OSRM)
                if (_routePoints.isNotEmpty)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: _routePoints,
                        strokeWidth: 5.0,
                        color: Colors.blue.shade600,
                      ),
                    ],
                  ),
                
                // Marcadores
                MarkerLayer(
                  markers: [
                    // Marcador de destino
                    Marker(
                      point: _destinoLocation,
                      width: 100,
                      height: 80,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(4),
                              boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4)],
                            ),
                            child: const Text('📦 Destino', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                          ),
                          const Icon(Icons.location_on, color: Colors.red, size: 40),
                        ],
                      ),
                    ),
                    
                    // Marcador de mi ubicación
                    if (_currentLocation != null)
                      Marker(
                        point: _currentLocation!,
                        width: 100,
                        height: 80,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(4),
                                boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4)],
                              ),
                              child: const Text('🚗 Tú', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                            ),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryColor,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 3),
                              ),
                              child: const Icon(Icons.delivery_dining, color: Colors.white, size: 18),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),

          // Botón de navegación GPS
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 4,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: ElevatedButton.icon(
              onPressed: _mostrarOpcionesNavegacion,
              icon: const Icon(Icons.navigation, size: 24),
              label: const Text(
                'INICIAR NAVEGACIÓN GPS',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
      
      // FAB para recalcular ruta
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await _obtenerUbicacionActual();
        },
        backgroundColor: AppTheme.primaryColor,
        tooltip: 'Recalcular ruta',
        child: _isLoadingLocation || _isLoadingRoute
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
              )
            : const Icon(Icons.refresh, color: Colors.white),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
    );
  }
}
