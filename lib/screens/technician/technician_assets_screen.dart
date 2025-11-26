import 'package:flutter/material.dart';
import 'package:gestion/models/asset.dart';
import 'package:gestion/services/database_service.dart';

class TechnicianAssetsScreen extends StatefulWidget {
  final String technicianId;
  
  const TechnicianAssetsScreen({super.key, required this.technicianId});

  @override
  State<TechnicianAssetsScreen> createState() => _TechnicianAssetsScreenState();
}

class _TechnicianAssetsScreenState extends State<TechnicianAssetsScreen> {
  final DatabaseService _dbService = DatabaseService();
  late Stream<List<Asset>> _assetsStream;

  @override
  void initState() {
    super.initState();
    _assetsStream = _dbService.getAssetsStream(assignedTo: widget.technicianId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Activos Asignados'),
      ),
      body: StreamBuilder<List<Asset>>(
        stream: _assetsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No tienes activos asignados.'));
          }

          final assets = snapshot.data!;

          return ListView.builder(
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
                ),
              );
            },
          );
        },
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
