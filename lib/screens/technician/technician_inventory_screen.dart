import 'package:flutter/material.dart';
import 'package:gestion/models/product.dart';
import 'package:gestion/screens/register_movement_screen.dart';
import 'package:gestion/screens/reports_screen.dart';
import 'package:gestion/screens/technician/technician_history_screen.dart';
import 'package:gestion/services/database_service.dart';

class TechnicianInventoryScreen extends StatefulWidget {
  final String userId;
  const TechnicianInventoryScreen({super.key, required this.userId});

  @override
  State<TechnicianInventoryScreen> createState() => _TechnicianInventoryScreenState();
}

class _TechnicianInventoryScreenState extends State<TechnicianInventoryScreen> with SingleTickerProviderStateMixin {
  final DatabaseService _dbService = DatabaseService();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventario'),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Actual'),
            Tab(text: 'Bajo Stock'),
            Tab(text: 'Agotado'),
          ],
        ),
      ),
      body: Column(
        children: [
          _buildActionCards(context),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildProductList(context, (p) => p.cantidad > 0),
                _buildProductList(context, (p) => p.cantidad > 0 && p.cantidad < p.stockMinimo),
                _buildProductList(context, (p) => p.cantidad == 0),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCards(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16.0),
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 2.0,
      children: [
        _buildActionCard(context, 'Registrar Entrada', 'Añadir nuevo activo', Icons.arrow_downward, Colors.green, () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => RegisterMovementScreen(userId: widget.userId)));
        }),
        _buildActionCard(context, 'Registrar Salida', 'Retirar un activo', Icons.arrow_upward, Colors.red, () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => RegisterMovementScreen(userId: widget.userId)));
        }),
        _buildActionCard(context, 'Historial', 'Ver movimientos', Icons.history, Colors.blue, () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const TechnicianHistoryScreen()));
        }),
        _buildActionCard(context, 'Generar Reporte', 'Exportar datos', Icons.bar_chart, Colors.orange, () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const ReportsScreen()));
        }),
      ],
    );
  }

  Widget _buildActionCard(BuildContext context, String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return Card(
      elevation: 2.0,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductList(BuildContext context, bool Function(Product) filter) {
    return StreamBuilder<List<Product>>(
      stream: _dbService.getProductsStream(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No hay productos.'));
        }

        final filteredProducts = snapshot.data!.where(filter).toList();

        if (filteredProducts.isEmpty) {
          return const Center(child: Text('No hay productos en esta categoría.'));
        }

        return ListView.builder(
          itemCount: filteredProducts.length,
          itemBuilder: (context, index) {
            final product = filteredProducts[index];
            return _buildProductItem(context, product);
          },
        );
      },
    );
  }

  Widget _buildProductItem(BuildContext context, Product product) {
    final String statusText;
    final Color statusColor;
    if (product.cantidad == 0) {
      statusText = 'Agotado';
      statusColor = Colors.red;
    } else if (product.cantidad < product.stockMinimo) {
      statusText = 'Bajo Stock';
      statusColor = Colors.orange;
    } else {
      statusText = 'Disponible';
      statusColor = Colors.green;
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
      child: ListTile(
        leading: const Icon(Icons.laptop_chromebook, size: 40, color: Colors.grey),
        title: Text(product.nombre, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('ID: ${product.id.substring(0, 10)}...'),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(product.cantidad.toString(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            Chip(
              label: Text(statusText, style: const TextStyle(color: Colors.white, fontSize: 10)),
              backgroundColor: statusColor,
              padding: const EdgeInsets.all(2.0),
            ),
          ],
        ),
      ),
    );
  }
}
