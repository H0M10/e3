import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:e3/providers/paquetes_provider.dart';
import 'package:e3/models/entrega.dart';

/// Pantalla de historial de entregas
class HistorialScreen extends StatefulWidget {
  const HistorialScreen({super.key});

  @override
  State<HistorialScreen> createState() => _HistorialScreenState();
}

class _HistorialScreenState extends State<HistorialScreen> {
  @override
  void initState() {
    super.initState();
    _loadEntregas();
  }

  Future<void> _loadEntregas() async {
    final provider = Provider.of<PaquetesProvider>(context, listen: false);
    await provider.loadEntregas();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de Entregas'),
      ),
      body: RefreshIndicator(
        onRefresh: _loadEntregas,
        child: Consumer<PaquetesProvider>(
          builder: (context, provider, child) {
            if (provider.isLoading && provider.entregas.isEmpty) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (provider.entregas.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.history,
                      size: 80,
                      color: Colors.grey.shade300,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'No hay entregas registradas',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Las entregas que realices aparecerán aquí',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.entregas.length,
              itemBuilder: (context, index) {
                final entrega = provider.entregas[index];
                return _EntregaCard(entrega: entrega);
              },
            );
          },
        ),
      ),
    );
  }
}

class _EntregaCard extends StatelessWidget {
  final Entrega entrega;

  const _EntregaCard({required this.entrega});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Código y estado
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  entrega.codigoPaquete ?? 'Paquete #${entrega.paqueteId}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: entrega.estadoEntrega == 'exitosa'
                        ? Colors.green.withValues(alpha: 0.1)
                        : Colors.red.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: entrega.estadoEntrega == 'exitosa'
                          ? Colors.green
                          : Colors.red,
                    ),
                  ),
                  child: Text(
                    entrega.estadoTexto,
                    style: TextStyle(
                      color: entrega.estadoEntrega == 'exitosa'
                          ? Colors.green
                          : Colors.red,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Destinatario
            if (entrega.destinatario != null) ...[
              Row(
                children: [
                  const Icon(Icons.person, size: 16, color: Colors.grey),
                  const SizedBox(width: 8),
                  Text(entrega.destinatario!),
                ],
              ),
              const SizedBox(height: 8),
            ],

            // Quien recibió
            if (entrega.recibioNombre != null) ...[
              Row(
                children: [
                  const Icon(Icons.person_pin, size: 16, color: Colors.grey),
                  const SizedBox(width: 8),
                  Text('Recibió: ${entrega.recibioNombre}'),
                ],
              ),
              const SizedBox(height: 8),
            ],

            // Fecha
            Row(
              children: [
                const Icon(Icons.access_time, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Text(
                  entrega.fechaEntrega != null
                      ? dateFormat.format(entrega.fechaEntrega!)
                      : 'Fecha no disponible',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ],
            ),

            // Coordenadas
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.location_on, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Text(
                  '${entrega.latitudEntrega.toStringAsFixed(6)}, ${entrega.longitudEntrega.toStringAsFixed(6)}',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),

            // Notas
            if (entrega.notas != null && entrega.notas!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  entrega.notas!,
                  style: const TextStyle(fontSize: 13),
                ),
              ),
            ],

            // Foto de evidencia
            if (entrega.fotoEvidenciaUrl != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.photo, size: 16, color: Colors.green.shade700),
                  const SizedBox(width: 8),
                  Text(
                    'Foto de evidencia disponible',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.green.shade700,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
