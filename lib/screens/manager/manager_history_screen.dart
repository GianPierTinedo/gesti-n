import 'package:flutter/material.dart';
import 'package:gestion/models/movement.dart';
import 'package:gestion/models/movement_detail.dart';
import 'package:gestion/models/product.dart';
import 'package:gestion/models/user.dart';
import 'package:gestion/services/database_service.dart';
import 'package:intl/intl.dart';

class ManagerHistoryScreen extends StatefulWidget {
  const ManagerHistoryScreen({super.key});

  @override
  State<ManagerHistoryScreen> createState() => _ManagerHistoryScreenState();
}

class _ManagerHistoryScreenState extends State<ManagerHistoryScreen> {
  final DatabaseService _dbService = DatabaseService();
  late Stream<List<MovementDetail>> _movementsStream;

  String? _selectedProductId;
  String? _selectedUserId;
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    _movementsStream = _dbService.getMovementDetailsStream();
  }

  void _applyFilters() {
    setState(() {
      _movementsStream = _dbService.getMovementDetailsStream(
        productId: _selectedProductId,
        userId: _selectedUserId, 
        startDate: _startDate,
        endDate: _endDate,
      );
    });
  }

  void _clearFilters() {
    setState(() {
      _selectedProductId = null;
      _selectedUserId = null;
      _startDate = null;
      _endDate = null;
      _applyFilters();
    });
  }

  Future<void> _showFilterDialog() async {
    String? tempProductId = _selectedProductId;
    String? tempUserId = _selectedUserId;
    DateTime? tempStartDate = _startDate;
    DateTime? tempEndDate = _endDate;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Filtrar Movimientos'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    StreamBuilder<List<Product>>(
                      stream: _dbService.getProductsStream(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) return const SizedBox.shrink();
                        return DropdownButtonFormField<String>(
                          value: tempProductId,
                          hint: const Text('Filtrar por producto'),
                          isExpanded: true,
                          items: snapshot.data!.map((product) {
                            return DropdownMenuItem(value: product.id, child: Text(product.nombre));
                          }).toList(),
                          onChanged: (value) => setDialogState(() => tempProductId = value),
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                    StreamBuilder<List<User>>(
                      stream: _dbService.getUsersStream(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) return const SizedBox.shrink();
                        return DropdownButtonFormField<String>(
                          value: tempUserId,
                          hint: const Text('Filtrar por usuario'),
                          isExpanded: true,
                          items: snapshot.data!.map((user) {
                            return DropdownMenuItem(value: user.id, child: Text(user.nombre));
                          }).toList(),
                          onChanged: (value) => setDialogState(() => tempUserId = value),
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                    ListTile(
                      title: Text(tempStartDate == null
                          ? 'Fecha de inicio'
                          : 'Desde: ${DateFormat('dd/MM/yyyy').format(tempStartDate!)}'),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: tempStartDate ?? DateTime.now(),
                          firstDate: DateTime(2020), 
                          lastDate: DateTime.now(),
                        );
                        if (picked != null) setDialogState(() => tempStartDate = picked);
                      },
                    ),
                    ListTile(
                      title: Text(tempEndDate == null
                          ? 'Fecha de fin'
                          : 'Hasta: ${DateFormat('dd/MM/yyyy').format(tempEndDate!)}'),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: tempEndDate ?? DateTime.now(),
                          firstDate: tempStartDate ?? DateTime(2020),
                          lastDate: DateTime.now(),
                        );
                        if (picked != null) {
                           setDialogState(() => tempEndDate = DateTime(picked.year, picked.month, picked.day, 23, 59, 59));
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    setDialogState(() {
                      tempProductId = null;
                      tempUserId = null;
                      tempStartDate = null;
                      tempEndDate = null;
                    });
                  },
                  child: const Text('Limpiar'),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _selectedProductId = tempProductId;
                      _selectedUserId = tempUserId;
                      _startDate = tempStartDate;
                      _endDate = tempEndDate;
                    });
                    _applyFilters();
                    Navigator.of(context).pop();
                  },
                  child: const Text('Aplicar'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de Movimientos'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
          if (_selectedProductId != null || _selectedUserId != null || _startDate != null || _endDate != null)
            IconButton(
              icon: const Icon(Icons.clear),
              tooltip: 'Limpiar filtros',
              onPressed: _clearFilters,
            ),
        ],
      ),
      body: StreamBuilder<List<MovementDetail>>(
        stream: _movementsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
                child: Text('No se encontraron movimientos con los filtros seleccionados.'));
          }

          final movementDetails = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(8.0),
            itemCount: movementDetails.length,
            itemBuilder: (context, index) {
              final detail = movementDetails[index];
              return _buildHistoryCard(detail);
            },
          );
        },
      ),
    );
  }
  
  Widget _buildHistoryCard(MovementDetail detail) {
    final movement = detail.movement;
    final product = detail.product;
    final user = detail.user;
    final isEntrada = movement.tipoMovimiento == MovementType.entrada;

    final Color cardColor = isEntrada ? Colors.green.shade50 : Colors.red.shade50;
    final IconData iconData = isEntrada ? Icons.arrow_downward : Icons.arrow_upward;
    final String title = product?.nombre ?? 'Producto Desconocido';
    final String quantityText = '${isEntrada ? '+' : '-'}${movement.cantidad} Unidades';
    final String date = DateFormat("dd/MM/yyyy 'a las' HH:mm").format(movement.fechaMovimiento);
    final String userName = user?.nombre ?? 'Usuario Desconocido';

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
      color: cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ExpansionTile(
        leading: Icon(iconData, color: isEntrada ? Colors.green : Colors.red),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(quantityText, style: TextStyle(color: isEntrada ? Colors.green.shade800 : Colors.red.shade800, fontWeight: FontWeight.w500)),
        trailing: Text(date, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDetailRow('Realizado por:', userName),
                if (movement.motivo != null)
                  _buildDetailRow('Motivo/Destino:', movement.motivo!),
                if (movement.proveedor != null)
                  _buildDetailRow('Proveedor/Origen:', movement.proveedor!),
                if (movement.comentarios != null)
                  _buildDetailRow('Comentarios:', movement.comentarios!),
                if (movement.numeroGuia != null)
                  _buildDetailRow('Nº Guía/Factura:', movement.numeroGuia!),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: RichText(
        text: TextSpan(
          style: DefaultTextStyle.of(context).style,
          children: [
            TextSpan(text: '$label ', style: const TextStyle(fontWeight: FontWeight.bold)),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}
