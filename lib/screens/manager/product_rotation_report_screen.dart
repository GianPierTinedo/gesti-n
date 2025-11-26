import 'package:flutter/material.dart';
import 'package:gestion/models/movement.dart';
import 'package:gestion/models/movement_detail.dart';
import 'package:gestion/models/product.dart';
import 'package:gestion/services/database_service.dart';

class ProductRotationInfo {
  final Product product;
  final int movementCount;

  ProductRotationInfo({required this.product, required this.movementCount});
}

class ProductRotationReportScreen extends StatefulWidget {
  const ProductRotationReportScreen({super.key});

  @override
  State<ProductRotationReportScreen> createState() => _ProductRotationReportScreenState();
}

class _ProductRotationReportScreenState extends State<ProductRotationReportScreen> {
  final DatabaseService _dbService = DatabaseService();

  List<ProductRotationInfo> _processMovementData(List<MovementDetail> details) {
    final approvedMovements = details.where((d) => d.movement.estado == MovementStatus.aprobado);

    final Map<String, int> productMovementCount = {};

    for (var detail in approvedMovements) {
      if (detail.product != null) {
        productMovementCount.update(detail.product!.id, (value) => value + 1, ifAbsent: () => 1);
      }
    }

    final List<ProductRotationInfo> rotationInfoList = [];
    productMovementCount.forEach((productId, count) {
      final product = approvedMovements.firstWhere((d) => d.product?.id == productId).product;
      if (product != null) {
        rotationInfoList.add(ProductRotationInfo(product: product, movementCount: count));
      }
    });

    return rotationInfoList;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reporte de Rotación'),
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
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No hay movimientos para generar el reporte.'));
          }

          final rotationData = _processMovementData(snapshot.data!);

          if (rotationData.isEmpty) {
            return const Center(child: Text('No hay movimientos aprobados.'));
          }

          final mostRotated = List<ProductRotationInfo>.from(rotationData);
          mostRotated.sort((a, b) => b.movementCount.compareTo(a.movementCount));

          final leastRotated = List<ProductRotationInfo>.from(rotationData);
          leastRotated.sort((a, b) => a.movementCount.compareTo(b.movementCount));

          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              _buildReportSection(context, 'Productos con Mayor Rotación', mostRotated.take(5).toList()),
              const SizedBox(height: 24),
              _buildReportSection(context, 'Productos con Menor Rotación', leastRotated.take(5).toList()),
            ],
          );
        },
      ),
    );
  }

  Widget _buildReportSection(BuildContext context, String title, List<ProductRotationInfo> data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: data.map((info) {
              return ListTile(
                leading: CircleAvatar(child: Text(info.movementCount.toString())),
                title: Text(info.product.nombre),
                subtitle: Text('Stock actual: ${info.product.cantidad}'),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
