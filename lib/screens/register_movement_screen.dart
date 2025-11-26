import 'package:flutter/material.dart';
import 'package:gestion/models/movement.dart';
import 'package:gestion/models/product.dart';
import 'package:gestion/services/database_service.dart';

class RegisterMovementScreen extends StatefulWidget {
  final String userId;
  const RegisterMovementScreen({super.key, required this.userId});

  @override
  State<RegisterMovementScreen> createState() => _RegisterMovementScreenState();
}

class _RegisterMovementScreenState extends State<RegisterMovementScreen> {
  final _formKey = GlobalKey<FormState>();
  final _dbService = DatabaseService();

  final _quantityController = TextEditingController();
  final _motivoController = TextEditingController();
  final _comentariosController = TextEditingController();
  final _proveedorController = TextEditingController();
  final _numeroGuiaController = TextEditingController();

  String? _selectedProductId;
  MovementType _movementType = MovementType.salida;
  bool _isLoading = false;

  @override
  void dispose() {
    _quantityController.dispose();
    _motivoController.dispose();
    _comentariosController.dispose();
    _proveedorController.dispose();
    _numeroGuiaController.dispose();
    super.dispose();
  }

  Future<void> _saveMovement() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedProductId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, selecciona un producto.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final newMovement = Movement(
      id: '',
      productoId: _selectedProductId!,
      usuarioId: widget.userId,
      tipoMovimiento: _movementType,
      estado: MovementStatus.pendiente,
      cantidad: int.tryParse(_quantityController.text) ?? 0,
      fechaMovimiento: DateTime.now(),
      motivo: _motivoController.text.isNotEmpty ? _motivoController.text : null,
      comentarios: _comentariosController.text.isNotEmpty ? _comentariosController.text : null,
      proveedor: _proveedorController.text.isNotEmpty ? _proveedorController.text : null,
      numeroGuia: _numeroGuiaController.text.isNotEmpty ? _numeroGuiaController.text : null,
    );

    try {
      // Usamos el método simplificado que solo guarda el documento
      await _dbService.addMovement(newMovement);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Solicitud de movimiento enviada para aprobación.')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al enviar la solicitud: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Solicitar Movimiento'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            StreamBuilder<List<Product>>(
              stream: _dbService.getProductsStream(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                final products = snapshot.data!;
                return DropdownButtonFormField<String>(
                  value: _selectedProductId,
                  hint: const Text('Selecciona un producto'),
                  items: products.map((product) {
                    return DropdownMenuItem(value: product.id, child: Text(product.nombre));
                  }).toList(),
                  onChanged: (value) => setState(() => _selectedProductId = value),
                  validator: (value) => value == null ? 'Campo requerido' : null,
                );
              },
            ),
            const SizedBox(height: 16),
            SegmentedButton<MovementType>(
              segments: const [
                ButtonSegment(value: MovementType.salida, label: Text('Salida'), icon: Icon(Icons.arrow_upward)),
                ButtonSegment(value: MovementType.entrada, label: Text('Entrada'), icon: Icon(Icons.arrow_downward)),
              ],
              selected: {_movementType},
              onSelectionChanged: (newSelection) {
                setState(() {
                  _movementType = newSelection.first;
                });
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _quantityController,
              decoration: const InputDecoration(labelText: 'Cantidad'),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) return 'Campo requerido';
                if (int.tryParse(value) == null || int.parse(value) <= 0) return 'La cantidad debe ser mayor a 0';
                return null;
              },
            ),
            const SizedBox(height: 16),
            if (_movementType == MovementType.salida)
              Column(
                children: [
                  TextFormField(
                    controller: _motivoController,
                    decoration: const InputDecoration(labelText: 'Destino/Motivo de Uso'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _comentariosController,
                    decoration: const InputDecoration(labelText: 'Comentarios (Opcional)'),
                  ),
                ],
              )
            else
              Column(
                children: [
                  TextFormField(
                    controller: _proveedorController,
                    decoration: const InputDecoration(labelText: 'Proveedor/Origen'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _numeroGuiaController,
                    decoration: const InputDecoration(labelText: 'Nº de Guía/Factura (Opcional)'),
                  ),
                ],
              ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _isLoading ? null : _saveMovement,
              child: _isLoading
                  ? const CircularProgressIndicator(valueColor: AlwaysStoppedAnimation(Colors.white))
                  : const Text('Enviar Solicitud'),
            ),
          ],
        ),
      ),
    );
  }
}
