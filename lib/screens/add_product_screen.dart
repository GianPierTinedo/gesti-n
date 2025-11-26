import 'package:flutter/material.dart';
import 'package:gestion/models/brand.dart';
import 'package:gestion/models/category.dart';
import 'package:gestion/models/company.dart';
import 'package:gestion/models/product.dart';
import 'package:gestion/services/database_service.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _dbService = DatabaseService();

  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _quantityController = TextEditingController();
  final _stockMinimoController = TextEditingController();

  String? _selectedCategoryId;
  String? _selectedBrandId;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadDefaultThreshold();
  }

  Future<void> _loadDefaultThreshold() async {
    final companySettings = await _dbService.getCompanyStream().first;
    if (mounted) {
      setState(() {
        _stockMinimoController.text = companySettings.defaultLowStockThreshold.toString();
      });
    }
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null || _selectedBrandId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, selecciona una categoría y una marca.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final newProduct = Product(
      id: '',
      nombre: _nameController.text,
      descripcion: _descriptionController.text,
      precio: double.tryParse(_priceController.text) ?? 0.0,
      cantidad: int.tryParse(_quantityController.text) ?? 0,
      categoriaId: _selectedCategoryId!,
      marcaId: _selectedBrandId!,
      stockMinimo: int.tryParse(_stockMinimoController.text) ?? 10,
    );

    try {
      await _dbService.addProduct(newProduct);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Producto añadido con éxito')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al añadir el producto: $e')),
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
        title: const Text('Añadir Nuevo Producto'),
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
                return DropdownButtonFormField<String>(
                  value: _selectedCategoryId,
                  hint: const Text('Selecciona una categoría'),
                  items: snapshot.data!.map((c) => DropdownMenuItem(value: c.id, child: Text(c.nombre))).toList(),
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
                return DropdownButtonFormField<String>(
                  value: _selectedBrandId,
                  hint: const Text('Selecciona una marca'),
                  items: snapshot.data!.map((b) => DropdownMenuItem(value: b.id, child: Text(b.nombre))).toList(),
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
                    decoration: const InputDecoration(labelText: 'Stock Inicial'),
                    keyboardType: TextInputType.number,
                    validator: (value) => value!.isEmpty ? 'Campo requerido' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _stockMinimoController,
              decoration: const InputDecoration(labelText: 'Stock Mínimo de Alerta', hintText: 'Ej: 10'),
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
              onPressed: _isLoading ? null : _saveProduct,
              child: _isLoading
                  ? const CircularProgressIndicator(valueColor: AlwaysStoppedAnimation(Colors.white))
                  : const Text('Guardar Producto'),
            ),
          ],
        ),
      ),
    );
  }
}
