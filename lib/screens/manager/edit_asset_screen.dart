import 'package:flutter/material.dart';
import 'package:gestion/models/asset.dart';
import 'package:gestion/models/user.dart';
import 'package:gestion/services/database_service.dart';

class EditAssetScreen extends StatefulWidget {
  final Asset? asset;

  const EditAssetScreen({super.key, this.asset});

  @override
  State<EditAssetScreen> createState() => _EditAssetScreenState();
}

class _EditAssetScreenState extends State<EditAssetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _dbService = DatabaseService();
  bool get _isEditing => widget.asset != null;

  late TextEditingController _nameController;
  late TextEditingController _codeController;
  late AssetStatus _selectedStatus;
  String? _selectedTechnicianId;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.asset?.nombre);
    _codeController = TextEditingController(text: widget.asset?.codigo);
    _selectedStatus = widget.asset?.estado ?? AssetStatus.disponible;
    _selectedTechnicianId = widget.asset?.usuarioAsignadoId;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _saveAsset() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final data = {
      'nombre': _nameController.text,
      'codigo': _codeController.text,
      'estado': _selectedStatus.toString().split('.').last,
      'usuarioAsignadoId': _selectedTechnicianId,
    };

    try {
      if (_isEditing) {
        await _dbService.updateAsset(widget.asset!.id, data);
      } else {
        final newAsset = Asset(
          id: '',
          nombre: _nameController.text,
          codigo: _codeController.text,
          estado: _selectedStatus,
          usuarioAsignadoId: _selectedTechnicianId,
        );
        await _dbService.addAsset(newAsset);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Activo guardado con éxito')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al guardar: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar Activo' : 'Nuevo Activo'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Nombre del Activo'),
              validator: (v) => v == null || v.isEmpty ? 'Campo requerido' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _codeController,
              decoration: const InputDecoration(labelText: 'Código/Identificador'),
              validator: (v) => v == null || v.isEmpty ? 'Campo requerido' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<AssetStatus>(
              value: _selectedStatus,
              decoration: const InputDecoration(labelText: 'Estado'),
              items: AssetStatus.values.map((status) {
                return DropdownMenuItem(value: status, child: Text(status.toString().split('.').last));
              }).toList(),
              onChanged: (v) => setState(() => _selectedStatus = v!),
            ),
            const SizedBox(height: 16),
            StreamBuilder<List<User>>(
              stream: _dbService.getUsersStream(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                final technicians = snapshot.data!.where((u) => u.tipoUsuario == UserRole.tecnico).toList();
                return DropdownButtonFormField<String>(
                  value: _selectedTechnicianId,
                  hint: const Text('Asignar a un técnico (Opcional)'),
                  items: technicians.map((tech) {
                    return DropdownMenuItem(value: tech.id, child: Text(tech.nombre));
                  }).toList(),
                  onChanged: (v) => setState(() => _selectedTechnicianId = v),
                );
              },
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _isLoading ? null : _saveAsset,
              child: _isLoading
                  ? const CircularProgressIndicator(valueColor: AlwaysStoppedAnimation(Colors.white))
                  : const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }
}
