import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

/// Servicio para obtener rutas reales usando OSRM (Open Source Routing Machine)
class RouteService {
  /// URL base de OSRM público (gratis, sin API key)
  static const String _osrmBaseUrl = 'https://router.project-osrm.org';

  /// Obtener ruta entre dos puntos
  /// Retorna lista de coordenadas que forman la ruta por calles
  Future<RouteResult?> getRoute({
    required LatLng origin,
    required LatLng destination,
  }) async {
    try {
      // OSRM usa formato: longitude,latitude (al revés de lo normal)
      final url = Uri.parse(
        '$_osrmBaseUrl/route/v1/driving/'
        '${origin.longitude},${origin.latitude};'
        '${destination.longitude},${destination.latitude}'
        '?overview=full&geometries=geojson&steps=true'
      );

      final response = await http.get(url).timeout(
        const Duration(seconds: 10),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['code'] == 'Ok' && data['routes'] != null && data['routes'].isNotEmpty) {
          final route = data['routes'][0];
          
          // Extraer coordenadas de la ruta
          final geometry = route['geometry'];
          final coordinates = geometry['coordinates'] as List;
          
          // Convertir a LatLng (OSRM retorna [lng, lat])
          final routePoints = coordinates.map<LatLng>((coord) {
            return LatLng(coord[1].toDouble(), coord[0].toDouble());
          }).toList();

          // Extraer información de la ruta
          final distance = route['distance']?.toDouble() ?? 0.0; // metros
          final duration = route['duration']?.toDouble() ?? 0.0; // segundos
          
          // Extraer instrucciones de navegación
          final legs = route['legs'] as List?;
          List<RouteStep> steps = [];
          
          if (legs != null && legs.isNotEmpty) {
            for (var leg in legs) {
              final legSteps = leg['steps'] as List?;
              if (legSteps != null) {
                for (var step in legSteps) {
                  steps.add(RouteStep(
                    instruction: _translateManeuver(step['maneuver']),
                    distance: step['distance']?.toDouble() ?? 0,
                    duration: step['duration']?.toDouble() ?? 0,
                    streetName: step['name'] ?? '',
                  ));
                }
              }
            }
          }

          return RouteResult(
            points: routePoints,
            distanceMeters: distance,
            durationSeconds: duration,
            steps: steps,
          );
        }
      }
      
      return null;
    } catch (e) {
      print('Error obteniendo ruta: $e');
      return null;
    }
  }

  /// Traducir maniobra de OSRM a español
  String _translateManeuver(Map<String, dynamic>? maneuver) {
    if (maneuver == null) return '';
    
    final type = maneuver['type'] ?? '';
    final modifier = maneuver['modifier'] ?? '';
    
    switch (type) {
      case 'depart':
        return 'Iniciar ruta';
      case 'arrive':
        return '🎯 Has llegado a tu destino';
      case 'turn':
        switch (modifier) {
          case 'left':
            return '↰ Girar a la izquierda';
          case 'right':
            return '↱ Girar a la derecha';
          case 'slight left':
            return '↖ Girar ligeramente a la izquierda';
          case 'slight right':
            return '↗ Girar ligeramente a la derecha';
          case 'sharp left':
            return '⬅ Girar fuerte a la izquierda';
          case 'sharp right':
            return '➡ Girar fuerte a la derecha';
          case 'uturn':
            return '↩ Dar vuelta en U';
          default:
            return 'Girar';
        }
      case 'new name':
        return '➡ Continuar por';
      case 'continue':
        return '⬆ Continuar recto';
      case 'merge':
        return '🔀 Incorporarse';
      case 'on ramp':
        return '🛣 Tomar rampa';
      case 'off ramp':
        return '🛣 Salir por rampa';
      case 'fork':
        if (modifier == 'left') return '↖ Tomar izquierda en bifurcación';
        if (modifier == 'right') return '↗ Tomar derecha en bifurcación';
        return '🔀 Bifurcación';
      case 'roundabout':
        return '🔄 Entrar en la glorieta';
      case 'exit roundabout':
        return '↗ Salir de la glorieta';
      default:
        return type;
    }
  }
}

/// Resultado de una ruta
class RouteResult {
  final List<LatLng> points;
  final double distanceMeters;
  final double durationSeconds;
  final List<RouteStep> steps;

  RouteResult({
    required this.points,
    required this.distanceMeters,
    required this.durationSeconds,
    required this.steps,
  });

  /// Distancia formateada
  String get distanceFormatted {
    if (distanceMeters >= 1000) {
      return '${(distanceMeters / 1000).toStringAsFixed(1)} km';
    }
    return '${distanceMeters.toStringAsFixed(0)} m';
  }

  /// Duración formateada
  String get durationFormatted {
    final minutes = (durationSeconds / 60).round();
    if (minutes >= 60) {
      final hours = minutes ~/ 60;
      final mins = minutes % 60;
      return '${hours}h ${mins}min';
    }
    return '$minutes min';
  }
}

/// Paso de navegación
class RouteStep {
  final String instruction;
  final double distance;
  final double duration;
  final String streetName;

  RouteStep({
    required this.instruction,
    required this.distance,
    required this.duration,
    required this.streetName,
  });

  String get distanceFormatted {
    if (distance >= 1000) {
      return '${(distance / 1000).toStringAsFixed(1)} km';
    }
    return '${distance.toStringAsFixed(0)} m';
  }
}

// Instancia global
final routeService = RouteService();
