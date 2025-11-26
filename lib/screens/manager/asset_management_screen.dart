import 'package:flutter/material.dart';
import 'package:gestion/models/asset.dart';
import 'package:gestion/screens/manager/edit_asset_screen.dart';
import 'package:gestion/services/database_service.dart';

class AssetManagementScreen extends StatefulWidget {
  const AssetManagementScreen({super.key});

  @override
  State<AssetManagementScreen> createState() => _AssetManagementScreenState();
}

class _AssetManagementScreenState extends State<AssetManagementScreen> {
  final DatabaseService _dbService = DatabaseService();

  void _navigate(Asset? asset) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditAssetScreen(asset: asset),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Activos'),
      ),
      body: StreamBuilder<List<Asset>>(
        stream: _dbService.getAssetsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text('No hay activos registrados. Añade uno para empezar.'),
            );
          }

          final assets = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 80),
            itemCount: assets.length,
            itemBuilder: (context, index) {
              final asset = assets[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  title: Text(asset.nombre, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Código: ${asset.codigo}'),
                  trailing: Chip(
                    label: Text(asset.estado.toString().split('.').last),
                    backgroundColor: _getStatusColor(asset.estado),
                  ),
                  onTap: () => _navigate(asset),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Nuevo Activo'),
        onPressed: () => _navigate(null),
      ),
    );
  }

  Color _getStatusColor(AssetStatus status) {
    switch (status) {
      case AssetStatus.enUso:
        return Colors.blue.shade100;
      case AssetStatus.enMantenimiento:
        return Colors.orange.shade100;
      case AssetStatus.disponible:
        return Colors.green.shade100;
      case AssetStatus.deBaja:
        return Colors.red.shade100;
      default:
        return Colors.grey.shade200;
    }
  }
}
