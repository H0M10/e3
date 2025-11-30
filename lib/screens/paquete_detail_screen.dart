import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:e3/models/paquete.dart';
import 'package:e3/providers/paquetes_provider.dart';
import 'package:e3/config/theme.dart';
import 'package:e3/screens/map_screen.dart';

/// Pantalla de detalle del paquete
class PaqueteDetailScreen extends StatelessWidget {
  final Paquete paquete;

  const PaqueteDetailScreen({
    super.key,
    required this.paquete,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(paquete.codigoPaquete),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Estado del paquete
            _buildEstadoCard(),
            const SizedBox(height: 16),

            // Información del destinatario
            _buildInfoCard(
              title: 'Destinatario',
              icon: Icons.person,
              children: [
                _buildInfoRow('Nombre', paquete.destinatarioNombre),
                if (paquete.destinatarioTelefono != null)
                  _buildInfoRow('Teléfono', paquete.destinatarioTelefono!),
              ],
            ),
            const SizedBox(height: 16),

            // Dirección de entrega
            _buildInfoCard(
              title: 'Dirección de Entrega',
              icon: Icons.location_on,
              children: [
                _buildInfoRow('Calle', paquete.direccionCalle),
                if (paquete.direccionColonia != null)
                  _buildInfoRow('Colonia', paquete.direccionColonia!),
                _buildInfoRow('Ciudad', '${paquete.direccionCiudad}, ${paquete.direccionEstado}'),
                if (paquete.direccionCp != null)
                  _buildInfoRow('C.P.', paquete.direccionCp!),
                if (paquete.direccionReferencias != null)
                  _buildInfoRow('Referencias', paquete.direccionReferencias!),
              ],
            ),
            const SizedBox(height: 16),

            // Información del paquete
            _buildInfoCard(
              title: 'Información del Paquete',
              icon: Icons.inventory_2,
              children: [
                if (paquete.descripcion != null)
                  _buildInfoRow('Descripción', paquete.descripcion!),
                if (paquete.pesoKg != null)
                  _buildInfoRow('Peso', '${paquete.pesoKg} kg'),
              ],
            ),
            const SizedBox(height: 16),

            // Botón de mapa
            if (paquete.tieneCoordenadasDestino)
              _buildMapButton(context),
            
            const SizedBox(height: 16),

            // Botones de acción
            _buildActionButtons(context),
          ],
        ),
      ),
    );
  }

  Widget _buildEstadoCard() {
    Color color;
    IconData icon;
    
    switch (paquete.estado) {
      case 'pendiente':
        color = Colors.orange;
        icon = Icons.pending;
        break;
      case 'en_ruta':
        color = Colors.blue;
        icon = Icons.local_shipping;
        break;
      case 'entregado':
        color = Colors.green;
        icon = Icons.check_circle;
        break;
      default:
        color = Colors.grey;
        icon = Icons.help;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 2),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(width: 12),
          Text(
            paquete.estadoTexto.toUpperCase(),
            style: TextStyle(
              color: color,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MapScreen(
                latitude: paquete.latitudDestino!,
                longitude: paquete.longitudDestino!,
                address: paquete.direccionCompleta,
                destinatario: paquete.destinatarioNombre,
              ),
            ),
          );
        },
        icon: const Icon(Icons.map),
        label: const Text('VER EN MAPA'),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          side: const BorderSide(color: AppTheme.primaryColor, width: 2),
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      children: [
        // Botón iniciar ruta (solo si está pendiente)
        if (paquete.estado == 'pendiente')
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _iniciarRuta(context),
              icon: const Icon(Icons.play_arrow),
              label: const Text('INICIAR RUTA'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),

        if (paquete.estado == 'pendiente')
          const SizedBox(height: 12),

        // Botón entregar paquete
        if (paquete.estado == 'pendiente' || paquete.estado == 'en_ruta')
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  '/entrega',
                  arguments: {'paquete': paquete},
                );
              },
              icon: const Icon(Icons.camera_alt),
              label: const Text('REGISTRAR ENTREGA'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.successColor,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _iniciarRuta(BuildContext context) async {
    final provider = Provider.of<PaquetesProvider>(context, listen: false);
    
    final success = await provider.iniciarRuta(paquete.id);
    
    if (success && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ruta iniciada'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'Error al iniciar ruta'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
