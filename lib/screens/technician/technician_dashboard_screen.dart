import 'package:flutter/material.dart';
import 'package:gestion/models/asset.dart';
import 'package:gestion/models/movement.dart';
import 'package:gestion/models/product.dart';
import 'package:gestion/models/user.dart';
import 'package:gestion/screens/technician/technician_assets_screen.dart';
import 'package:gestion/services/database_service.dart';
import 'package:intl/intl.dart';

class TechnicianDashboardScreen extends StatelessWidget {
  final User user;
  const TechnicianDashboardScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final dbService = DatabaseService();

    return Scaffold(
      appBar: AppBar(
        title: Text('¡BIENVENIDO, ${user.nombre.split(' ').first.toUpperCase()}!'),
        actions: [
          IconButton(icon: const Icon(Icons.notifications_none), onPressed: () {}),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildSearchBar(),
          const SizedBox(height: 16),
          _buildStatsCards(context, dbService),
          const SizedBox(height: 24),
          _buildSectionTitle(context, 'Alertas Operativas'),
          _buildAlertsList(dbService),
          const SizedBox(height: 24),
          _buildSectionTitle(context, 'Mi Inventario Asignado'),
          _buildRecentMovements(dbService),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return const TextField(
      decoration: InputDecoration(
        hintText: 'Buscar activo o área',
        prefixIcon: Icon(Icons.search),
        border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
      ),
    );
  }

  Widget _buildStatsCards(BuildContext context, DatabaseService dbService) {
    return Row(
      children: [
        StreamBuilder<List<Asset>>(
          stream: dbService.getAssetsStream(assignedTo: user.id),
          builder: (context, snapshot) {
            final count = snapshot.data?.length.toString() ?? '0';
            return Expanded(
              child: _DashboardCard(
                title: 'Activos Asignados',
                value: count,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => TechnicianAssetsScreen(technicianId: user.id),
                    ),
                  );
                },
              ),
            );
          },
        ),
        const SizedBox(width: 8),
        StreamBuilder<List<Movement>>(
          stream: dbService.getMovementsStream(),
          builder: (context, snapshot) {
            final count = snapshot.data?.length.toString() ?? '0';
            return Expanded(
              child: _DashboardCard(title: 'Movimientos Realizados', value: count),
            );
          },
        ),
        const SizedBox(width: 8),
        StreamBuilder<List<Product>>(
          stream: dbService.getProductsStream(), 
          builder: (context, snapshot) {
            final count = snapshot.data?.where((p) => p.cantidad < p.stockMinimo).length.toString() ?? '0';
            return Expanded(
              child: _DashboardCard(title: 'Alertas Activas', value: count, highlighted: true),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, top: 16.0),
      child: Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
    );
  }

   Widget _buildAlertsList(DatabaseService dbService) {
    return StreamBuilder<List<Product>>(
      stream: dbService.getProductsStream(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();
        final lowStockProducts = snapshot.data!.where((p) => p.cantidad < p.stockMinimo && p.cantidad > 0).take(2).toList();
        if (lowStockProducts.isEmpty) return const Card(child: ListTile(title: Text('No hay alertas de bajo stock.')));

        return Column(
          children: lowStockProducts.map((p) => _AlertCard(product: p)).toList(),
        );
      },
    );
  }

  Widget _buildRecentMovements(DatabaseService dbService) {
    return StreamBuilder<List<Movement>>(
       stream: dbService.getMovementsStream(),
      builder: (context, snapshot) {
         if (!snapshot.hasData) return const SizedBox.shrink();
         final recentMovements = snapshot.data!.take(2).toList();
         if (recentMovements.isEmpty) return const Card(child: ListTile(title: Text('No hay movimientos recientes.')));

         return Column(
           children: recentMovements.map((m) => _MovementCard(movement: m)).toList(),
         );
       }
    );
  }
}

class _DashboardCard extends StatelessWidget {
  final String title;
  final String value;
  final bool highlighted;
  final VoidCallback? onTap;

  const _DashboardCard({
    required this.title,
    required this.value,
    this.highlighted = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: highlighted ? Colors.yellow.shade100 : Colors.white,
      elevation: 1,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              Text(title, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(value, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}

class _AlertCard extends StatelessWidget {
  final Product product;
  const _AlertCard({required this.product});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.brown.shade100,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 30),
        title: Text('Bajo Stock: ${product.nombre}', style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('Quedan ${product.cantidad} / Mín. ${product.stockMinimo}'),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {},
      ),
    );
  }
}

class _MovementCard extends StatelessWidget {
  final Movement movement;
  const _MovementCard({required this.movement});

  @override
  Widget build(BuildContext context) {
    final isEntrada = movement.tipoMovimiento == MovementType.entrada;
    return Card(
      elevation: 0,
      color: Colors.grey.shade100,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.white,
          child: Icon(isEntrada ? Icons.arrow_downward : Icons.arrow_upward, color: isEntrada ? Colors.green : Colors.red),
        ),
        title: const Text('Producto ID...'),
        subtitle: Text('${isEntrada ? 'Entrada' : 'Salida'} de ${movement.cantidad} unidades'),
        trailing: Text(DateFormat('d/M/yyyy').format(movement.fechaMovimiento), style: Theme.of(context).textTheme.bodySmall),
      ),
    );
  }
}
