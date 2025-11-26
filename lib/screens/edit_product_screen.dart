import 'package:flutter/material.dart';
import 'package:gestion/models/brand.dart';
import 'package:gestion/models/category.dart';
import 'package:gestion/models/product.dart';
import 'package:gestion/services/database_service.dart';

class EditProductScreen extends StatefulWidget {
  final Product product;

  const EditProductScreen({super.key, required this.product});

  @override
  State<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _dbService = DatabaseService();

  late TextEditingController _nameController;
  late TextEditingController _priceController;
  late TextEditingController _descriptionController;
  late TextEditingController _quantityController;
  late TextEditingController _stockMinimoController;
  
  String? _selectedCategoryId;
  String? _selectedBrandId;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.product.nombre);
    _priceController = TextEditingController(text: widget.product.precio.toString());
    _descriptionController = TextEditingController(text: widget.product.descripcion);
    _quantityController = TextEditingController(text: widget.product.cantidad.toString());
    _stockMinimoController = TextEditingController(text: widget.product.stockMinimo.toString());
    _selectedCategoryId = widget.product.categoriaId;
    _selectedBrandId = widget.product.marcaId;
  }

  Future<void> _updateProduct() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final updatedData = {
      'nombre': _nameController.text,
      'descripcion': _descriptionController.text,
      'precio': double.tryParse(_priceController.text) ?? 0.0,
      'cantidad': int.tryParse(_quantityController.text) ?? 0,
      'stockMinimo': int.tryParse(_stockMinimoController.text) ?? 5,
      'categoriaId': _selectedCategoryId,
      'marcaId': _selectedBrandId,
    };

    try {
      await _dbService.updateProduct(widget.product.id, updatedData);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Producto actualizado con éxito')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al actualizar el producto: $e')),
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
        title: const Text('Editar Producto'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Nombre del Producto'),
              validator: (value) => value!.isEmpty ? 'Campo requerido' : null,
            ),
            const SizedBox(height: 16),
            StreamBuilder<List<Category>>(
              stream: _dbService.getCategoriesStream(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                final categories = snapshot.data!;
                return DropdownButtonFormField<String>(
                  value: _selectedCategoryId,
                  items: categories.map((category) {
                    return DropdownMenuItem(value: category.id, child: Text(category.nombre));
                  }).toList(),
                  onChanged: (value) => setState(() => _selectedCategoryId = value),
                  validator: (value) => value == null ? 'Campo requerido' : null,
                );
              },
            ),
            const SizedBox(height: 16),
            StreamBuilder<List<Brand>>(
              stream: _dbService.getBrandsStream(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                final brands = snapshot.data!;
                return DropdownButtonFormField<String>(
                  value: _selectedBrandId,
                  items: brands.map((brand) {
                    return DropdownMenuItem(value: brand.id, child: Text(brand.nombre));
                  }).toList(),
                  onChanged: (value) => setState(() => _selectedBrandId = value),
                  validator: (value) => value == null ? 'Campo requerido' : null,
                );
              },
            ),
            const SizedBox(height: 16),
             Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _priceController,
                    decoration: const InputDecoration(labelText: 'Precio'),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: (value) => value!.isEmpty ? 'Campo requerido' : null,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _quantityController,
                    decoration: const InputDecoration(labelText: 'Stock Actual'),
                    keyboardType: TextInputType.number,
                    validator: (value) => value!.isEmpty ? 'Campo requerido' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _stockMinimoController,
              decoration: const InputDecoration(labelText: 'Stock Mínimo de Alerta'),
              keyboardType: TextInputType.number,
               validator: (value) {
                if (value == null || value.isEmpty) return 'Campo requerido';
                if (int.tryParse(value) == null) return 'Debe ser un número';
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: 'Descripción'),
              maxLines: 3,
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _isLoading ? null : _updateProduct,
              child: _isLoading
                  ? const CircularProgressIndicator(valueColor: AlwaysStoppedAnimation(Colors.white))
                  : const Text('Actualizar Producto'),
            ),
          ],
        ),
      ),
    );
  }
}
