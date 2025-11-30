import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:e3/providers/auth_provider.dart';
import 'package:e3/providers/paquetes_provider.dart';
import 'package:e3/models/paquete.dart';
import 'package:e3/config/theme.dart';

/// Pantalla principal con lista de paquetes
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadPaquetes();
  }
  
  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadPaquetes() async {
    final provider = Provider.of<PaquetesProvider>(context, listen: false);
    await provider.loadPaquetes();
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cerrar Sesión'),
        content: const Text('¿Estás seguro de que deseas cerrar sesión?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
            ),
            child: const Text('Cerrar Sesión'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final paquetesProvider = Provider.of<PaquetesProvider>(context, listen: false);
      
      await authProvider.logout();
      paquetesProvider.clear();
      
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Entregas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Historial',
            onPressed: () => Navigator.pushNamed(context, '/historial'),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar Sesión',
            onPressed: _logout,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          tabs: [
            Consumer<PaquetesProvider>(
              builder: (context, provider, _) {
                final enRuta = provider.paquetes.where((p) => p.estado == 'en_ruta').length;
                return Tab(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.local_shipping, size: 20),
                      const SizedBox(width: 8),
                      const Text('EN ENTREGA'),
                      if (enRuta > 0) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.orange,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '$enRuta',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
            Consumer<PaquetesProvider>(
              builder: (context, provider, _) {
                final pendientes = provider.paquetes.where((p) => p.estado == 'pendiente').length;
                return Tab(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.inbox, size: 20),
                      const SizedBox(width: 8),
                      const Text('PENDIENTES'),
                      if (pendientes > 0) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.white24,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '$pendientes',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Información del usuario
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppTheme.primaryColor,
                  child: Text(
                    authProvider.usuario?.nombreCompleto.substring(0, 1).toUpperCase() ?? 'A',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '¡Hola, ${authProvider.usuario?.nombreCompleto.split(' ').first ?? 'Agente'}!',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        'Agente ID: ${authProvider.usuario?.id ?? '-'}',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                // Resumen rápido
                Consumer<PaquetesProvider>(
                  builder: (context, provider, _) {
                    final total = provider.paquetesPendientes.length;
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '$total entregas hoy',
                        style: const TextStyle(
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          
          // Lista de paquetes con tabs
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // TAB 1: En Entrega (en_ruta)
                _buildPaquetesList(estado: 'en_ruta'),
                
                // TAB 2: Pendientes por iniciar
                _buildPaquetesList(estado: 'pendiente'),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildPaquetesList({required String estado}) {
    return RefreshIndicator(
      onRefresh: _loadPaquetes,
      child: Consumer<PaquetesProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.paquetes.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null && provider.paquetes.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: AppTheme.errorColor),
                  const SizedBox(height: 16),
                  Text(provider.error!, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _loadPaquetes,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }

          final paquetesFiltrados = provider.paquetes
              .where((p) => p.estado == estado)
              .toList();

          if (paquetesFiltrados.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    estado == 'en_ruta' ? Icons.local_shipping_outlined : Icons.inbox_outlined,
                    size: 80,
                    color: Colors.grey.shade300,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    estado == 'en_ruta' 
                        ? 'No hay entregas en curso'
                        : 'No hay paquetes pendientes',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    estado == 'en_ruta'
                        ? 'Selecciona un paquete pendiente para iniciar la ruta'
                        : '¡Excelente! Has completado todas las entregas',
                    style: const TextStyle(color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: paquetesFiltrados.length + 1, // +1 para el header
            itemBuilder: (context, index) {
              if (index == 0) {
                // Header explicativo
                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: estado == 'en_ruta' 
                        ? Colors.blue.shade50 
                        : Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: estado == 'en_ruta' 
                          ? Colors.blue.shade200 
                          : Colors.orange.shade200,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        estado == 'en_ruta' ? Icons.info_outline : Icons.touch_app,
                        color: estado == 'en_ruta' ? Colors.blue : Colors.orange,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          estado == 'en_ruta'
                              ? '🚚 Paquetes que ya seleccionaste para entregar. Toca uno para ver la ruta y registrar la entrega.'
                              : '📦 Paquetes asignados. Toca "INICIAR RUTA" para comenzar la entrega.',
                          style: TextStyle(
                            color: estado == 'en_ruta' ? Colors.blue.shade700 : Colors.orange.shade700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }
              
              final paquete = paquetesFiltrados[index - 1];
              return _PaqueteCard(
                paquete: paquete,
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    '/paquete-detail',
                    arguments: {'paquete': paquete},
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _PaqueteCard extends StatelessWidget {
  final Paquete paquete;
  final VoidCallback onTap;

  const _PaqueteCard({
    required this.paquete,
    required this.onTap,
  });

  Color _getEstadoColor() {
    switch (paquete.estado) {
      case 'pendiente':
        return Colors.orange;
      case 'en_ruta':
        return Colors.blue;
      case 'entregado':
        return Colors.green;
      case 'no_entregado':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
  
  IconData _getEstadoIcon() {
    switch (paquete.estado) {
      case 'pendiente':
        return Icons.inbox;
      case 'en_ruta':
        return Icons.local_shipping;
      case 'entregado':
        return Icons.check_circle;
      case 'no_entregado':
        return Icons.cancel;
      default:
        return Icons.help;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool enRuta = paquete.estado == 'en_ruta';
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: enRuta ? 4 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: enRuta 
            ? const BorderSide(color: Colors.blue, width: 2)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          children: [
            // Header con estado
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: _getEstadoColor().withValues(alpha: 0.1),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              ),
              child: Row(
                children: [
                  Icon(_getEstadoIcon(), color: _getEstadoColor(), size: 20),
                  const SizedBox(width: 8),
                  Text(
                    enRuta ? '🚚 ENTREGANDO' : '📦 POR ENTREGAR',
                    style: TextStyle(
                      color: _getEstadoColor(),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: _getEstadoColor(),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      paquete.codigoPaquete,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Contenido
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Destinatario
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.person, size: 20, color: Colors.grey),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Destinatario',
                              style: TextStyle(fontSize: 11, color: Colors.grey),
                            ),
                            Text(
                              paquete.destinatarioNombre,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  
                  // Dirección
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(Icons.location_on, size: 20, color: Colors.red.shade400),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Dirección de entrega',
                              style: TextStyle(fontSize: 11, color: Colors.grey),
                            ),
                            Text(
                              paquete.direccionCompleta,
                              style: const TextStyle(fontSize: 14),
                            ),
                            if (paquete.direccionReferencias != null && 
                                paquete.direccionReferencias!.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                '📍 ${paquete.direccionReferencias}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Botones de acción
                  Row(
                    children: [
                      // Indicador de GPS
                      if (paquete.tieneCoordenadasDestino)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.gps_fixed, size: 14, color: Colors.green.shade700),
                              const SizedBox(width: 4),
                              Text(
                                'GPS',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.green.shade700,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      
                      const Spacer(),
                      
                      // Botón principal
                      ElevatedButton.icon(
                        onPressed: onTap,
                        icon: Icon(
                          enRuta ? Icons.map : Icons.play_arrow,
                          size: 18,
                        ),
                        label: Text(
                          enRuta ? 'VER RUTA' : 'INICIAR RUTA',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: enRuta ? Colors.blue : Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

