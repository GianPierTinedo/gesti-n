import 'package:flutter/material.dart';
import 'package:gestion/models/product.dart';
import 'package:gestion/screens/add_product_screen.dart';
import 'package:gestion/screens/edit_product_screen.dart';
import 'package:gestion/services/database_service.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final DatabaseService _dbService = DatabaseService();
  final TextEditingController _searchController = TextEditingController();

  String _sortOrder = 'Nombre (A-Z)';
  String _statusFilter = 'Todos';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      if (mounted) {
        setState(() {
          _searchQuery = _searchController.text;
        });
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showDeleteConfirmation(BuildContext context, Product product) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirmar Eliminación'),
          content: Text('¿Estás seguro de que quieres eliminar el producto "${product.nombre}"?'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancelar'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
              onPressed: () async {
                await _dbService.deleteProduct(product.id);
                Navigator.of(context).pop();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Producto eliminado'), backgroundColor: Colors.red),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventario'),
        actions: [
          IconButton(icon: const Icon(Icons.notifications_none), onPressed: () {}),
        ],
      ),
      body: Column(
        children: [
          _buildFilterControls(),
          _buildListHeader(),
          Expanded(child: _buildProductList()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => const AddProductScreen())),
        label: const Text('Añadir Producto'),
        icon: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildFilterControls() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Buscar producto...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _statusFilter,
                  decoration: InputDecoration(labelText: 'Filtrar por', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                  items: ['Todos', 'En Stock', 'Bajo Stock', 'Agotado'].map((String value) {
                    return DropdownMenuItem<String>(value: value, child: Text(value));
                  }).toList(),
                  onChanged: (val) => setState(() => _statusFilter = val!),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _sortOrder,
                  decoration: InputDecoration(labelText: 'Ordenar por', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                  items: ['Nombre (A-Z)', 'Nombre (Z-A)', 'Stock (Mayor a menor)', 'Stock (Menor a mayor)'].map((String value) {
                    return DropdownMenuItem<String>(value: value, child: Text(value));
                  }).toList(),
                  onChanged: (val) => setState(() => _sortOrder = val!),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildListHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
      child: Row(
        children: [
          const Expanded(flex: 3, child: Text('PRODUCTO', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold))),
          const Expanded(flex: 1, child: Text('STOCK', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold))),
          const Expanded(flex: 2, child: Text('ESTADO', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold))),
          const SizedBox(width: 80),
        ],
      ),
    );
  }

  Widget _buildProductList() {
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
            return const Center(child: Text('No hay productos. Añade uno para empezar.'));
        }

        List<Product> products = snapshot.data!;

        // Filtrado
        if (_searchQuery.isNotEmpty) {
          products = products.where((p) => p.nombre.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
        }
        if (_statusFilter != 'Todos') {
          products = products.where((p) {
            if (_statusFilter == 'En Stock') return p.cantidad >= 20;
            if (_statusFilter == 'Bajo Stock') return p.cantidad > 0 && p.cantidad < 20;
            if (_statusFilter == 'Agotado') return p.cantidad == 0;
            return true;
          }).toList();
        }

        // Ordenamiento
        products.sort((a, b) {
          switch (_sortOrder) {
            case 'Nombre (Z-A)': return b.nombre.compareTo(a.nombre);
            case 'Stock (Mayor a menor)': return b.cantidad.compareTo(a.cantidad);
            case 'Stock (Menor a mayor)': return a.cantidad.compareTo(b.cantidad);
            default: return a.nombre.compareTo(b.nombre);
          }
        });

        if (products.isEmpty) return const Center(child: Text('No se encontraron productos con esos filtros.'));

        return ListView.builder(
          padding: const EdgeInsets.only(bottom: 80),
          itemCount: products.length,
          itemBuilder: (context, index) {
            final product = products[index];
            final String statusText;
            final Color statusColor;
            if (product.cantidad == 0) {
              statusText = 'Agotado';
              statusColor = Colors.red;
            } else if (product.cantidad < 20) {
              statusText = 'Bajo Stock';
              statusColor = Colors.orange;
            } else {
              statusText = 'En Stock';
              statusColor = Colors.green;
            }
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
              elevation: 1.5,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  children: [
                    Expanded(flex: 3, child: ListTile(title: Text(product.nombre), subtitle: Text('ID: ${product.id.substring(0, 5)}...'))),
                    Expanded(flex: 1, child: Text(product.cantidad.toString(), textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold))),
                    Expanded(
                      flex: 2,
                      child: Center(
                        child: Chip(
                          label: Text(statusText, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
                          backgroundColor: statusColor.withOpacity(0.2),
                          side: BorderSide.none,
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        ),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(icon: const Icon(Icons.edit, color: Colors.grey, size: 20), onPressed: () {
                          Navigator.of(context).push(MaterialPageRoute(builder: (context) => EditProductScreen(product: product)));
                        }),
                        IconButton(icon: const Icon(Icons.delete, color: Colors.red, size: 20), onPressed: () => _showDeleteConfirmation(context, product)),
                      ],
                    )
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
