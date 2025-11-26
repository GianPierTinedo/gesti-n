import 'package:flutter/material.dart';
import 'package:gestion/models/movement.dart';
import 'package:gestion/models/movement_detail.dart';
import 'package:gestion/services/database_service.dart';

class ApprovalsScreen extends StatefulWidget {
  const ApprovalsScreen({super.key});

  @override
  State<ApprovalsScreen> createState() => _ApprovalsScreenState();
}

class _ApprovalsScreenState extends State<ApprovalsScreen> {
  final DatabaseService _dbService = DatabaseService();
  final Set<String> _processingMovements = {};

  Future<void> _handleApproval(MovementDetail detail, bool approve) async {
    if (!mounted) return;

    setState(() {
      _processingMovements.add(detail.movement.id);
    });

    final scaffoldMessenger = ScaffoldMessenger.of(context);
    try {
      if (approve) {
        await _dbService.approveMovement(detail.movement);
        scaffoldMessenger.showSnackBar(const SnackBar(content: Text('Movimiento aprobado.'), backgroundColor: Colors.green));
      } else {
        await _dbService.updateMovementStatus(detail.movement.id, MovementStatus.rechazado);
        scaffoldMessenger.showSnackBar(const SnackBar(content: Text('Movimiento rechazado.'), backgroundColor: Colors.red));
      }
    } catch (e) {
      scaffoldMessenger.showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _processingMovements.remove(detail.movement.id);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Solicitudes Pendientes'),
      ),
      body: StreamBuilder<List<MovementDetail>>(
        stream: _dbService.getMovementDetailsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final pendingMovements = snapshot.data?.where((d) => d.movement.estado == MovementStatus.pendiente).toList() ?? [];

          if (pendingMovements.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.thumb_up_alt_outlined, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('¡Todo en orden!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text('No hay solicitudes por ahora.', style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: pendingMovements.length,
            itemBuilder: (context, index) {
              final detail = pendingMovements[index];
              return _buildApprovalCard(detail);
            },
          );
        },
      ),
    );
  }

  Widget _buildApprovalCard(MovementDetail detail) {
    final bool isProcessing = _processingMovements.contains(detail.movement.id);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(detail.product?.nombre ?? 'N/A', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Solicitado por: ${detail.user?.nombre ?? 'N/A'}'),
            Text('Cantidad: ${detail.movement.cantidad}'),
            Text('Tipo: ${detail.movement.tipoMovimiento.toString().split('.').last}'),
            if(detail.movement.motivo != null && detail.movement.motivo!.isNotEmpty)
              Text('Motivo: ${detail.movement.motivo}'),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: isProcessing
                  ? [const CircularProgressIndicator()]
                  : [
                      TextButton(
                        onPressed: () => _handleApproval(detail, false),
                        child: const Text('Rechazar', style: TextStyle(color: Colors.red)),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () => _handleApproval(detail, true),
                        child: const Text('Aprobar'),
                      ),
                    ],
            ),
          ],
        ),
      ),
    );
  }
}
