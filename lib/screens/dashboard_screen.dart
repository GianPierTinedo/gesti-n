import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:gestion/models/movement.dart';
import 'package:gestion/models/movement_detail.dart';
import 'package:gestion/models/product.dart';
import 'package:gestion/screens/edit_product_screen.dart';
import 'package:gestion/screens/inventory_screen.dart';
import 'package:gestion/screens/manager/approvals_screen.dart';
import 'package:gestion/screens/manager/asset_management_screen.dart';
import 'package:gestion/screens/manager/manager_history_screen.dart';
import 'package:gestion/screens/reports_screen.dart';
import 'package:gestion/screens/user_management_screen.dart';
import 'package:gestion/services/database_service.dart';
import 'package:intl/intl.dart';

class DashboardScreen extends StatefulWidget {
  final Function(int) navigateTo;
  const DashboardScreen({super.key, required this.navigateTo});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final DatabaseService _dbService = DatabaseService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel de Gerente'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Text(
            'Hoy es ${DateFormat.yMMMMd('es').format(DateTime.now())}',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.grey.shade600),
          ),
          const SizedBox(height: 24),
          Text(
            'Acciones Rápidas',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _buildActionGrid(context),
          const SizedBox(height: 24),
          Text(
            'Alertas de Stock Bajo',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _buildStockAlerts(),
          const SizedBox(height: 24),
          Text(
            'Tendencia de Movimientos (Últimos 7 días)',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _buildMovementsChart(),
        ],
      ),
    );
  }

  Widget _buildActionGrid(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _ActionCard(
          icon: Icons.inventory_2_outlined,
          title: 'Inventario',
          subtitle: 'Gestionar productos',
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const InventoryScreen())),
        ),
        StreamBuilder<List<MovementDetail>>(
          stream: _dbService.getMovementDetailsStream(),
          builder: (context, snapshot) {
            final pendingCount = snapshot.data?.where((d) => d.movement.estado == MovementStatus.pendiente).length ?? 0;
            return _ActionCard(
              icon: Icons.approval_outlined,
              title: 'Aprobaciones',
              subtitle: 'Solicitudes pendientes',
              badgeCount: pendingCount,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ApprovalsScreen())),
            );
          },
        ),
        _ActionCard(
          icon: Icons.people_outline,
          title: 'Usuarios',
          subtitle: 'Gestionar personal',
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const UserManagementScreen())),
        ),
        _ActionCard(
          icon: Icons.devices_other_outlined,
          title: 'Activos',
          subtitle: 'Gestionar equipos',
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AssetManagementScreen())),
        ),
        _ActionCard(
          icon: Icons.history_outlined,
          title: 'Historial',
          subtitle: 'Ver todos los movimientos',
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ManagerHistoryScreen())),
        ),
        _ActionCard(
          icon: Icons.bar_chart_outlined,
          title: 'Reportes',
          subtitle: 'Generar y exportar',
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ReportsScreen())),
        ),
      ],
    );
  }

  Widget _buildStockAlerts() {
    return StreamBuilder<List<Product>>(
      stream: _dbService.getProductsStream(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final lowStockProducts = snapshot.data!.where((p) => p.cantidad <= p.stockMinimo).toList();
        if (lowStockProducts.isEmpty) {
          return Card(
            color: Colors.green.shade50,
            elevation: 0,
            child: const ListTile(
              leading: Icon(Icons.check_circle_outline, color: Colors.green),
              title: Text('¡Todo en orden!'),
              subtitle: Text('No hay productos con stock bajo.'),
            ),
          );
        }
        return Column(
          children: lowStockProducts.map((product) {
            return _AlertCard(product: product, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => EditProductScreen(product: product))));
          }).toList(),
        );
      },
    );
  }

  Widget _buildMovementsChart() {
    return StreamBuilder<List<Movement>>(
      stream: _dbService.getMovementsStream(startDate: DateTime.now().subtract(const Duration(days: 6))),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) return const SizedBox(height: 150, child: Center(child: Text('No hay datos suficientes.')));
        final spots = _processDataForChart(snapshot.data!);
        return SizedBox(
          height: 180,
          child: Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: false),
                  titlesData: FlTitlesData(leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)), rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)), topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)), bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 30, interval: 1, getTitlesWidget: (value, meta) {
                    final day = DateTime.now().subtract(Duration(days: 6 - value.toInt()));
                    return SideTitleWidget(axisSide: meta.axisSide, space: 10, child: Text(DateFormat('d/M').format(day), style: const TextStyle(fontSize: 10)));
                  }))),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [LineChartBarData(spots: spots, isCurved: true, color: Theme.of(context).primaryColor, barWidth: 4, isStrokeCapRound: true, dotData: const FlDotData(show: true), belowBarData: BarAreaData(show: true, color: Theme.of(context).primaryColor.withOpacity(0.2)))]
                )
              )
            )
          )
        );
      }
    );
  }

  List<FlSpot> _processDataForChart(List<Movement> movements) {
    final Map<int, int> movementsPerDay = {};
    final now = DateTime.now();
    for (int i = 0; i < 7; i++) { movementsPerDay[now.subtract(Duration(days: i)).day] = 0; }
    for (final movement in movements) { if (movementsPerDay.containsKey(movement.fechaMovimiento.day)) { movementsPerDay[movement.fechaMovimiento.day] = movementsPerDay[movement.fechaMovimiento.day]! + 1; } }
    return List.generate(7, (index) {
      final day = now.subtract(Duration(days: 6 - index));
      final count = movementsPerDay[day.day] ?? 0;
      return FlSpot(index.toDouble(), count.toDouble());
    }).toList();
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final int? badgeCount;
  final VoidCallback onTap;

  const _ActionCard({required this.icon, required this.title, required this.subtitle, required this.onTap, this.badgeCount});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2.0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, size: 32, color: Theme.of(context).primaryColor),
                  const Spacer(),
                  Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            if (badgeCount != null && badgeCount! > 0)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                  child: Text(badgeCount.toString(), style: const TextStyle(color: Colors.white, fontSize: 12)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AlertCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;

  const _AlertCard({required this.product, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.orange.shade50,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 30),
        title: Text(product.nombre, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('Stock actual: ${product.cantidad} (Mínimo: ${product.stockMinimo})'),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
