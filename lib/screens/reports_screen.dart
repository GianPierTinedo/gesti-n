import 'package:csv/csv.dart';
import 'package:flutter/material.dart';
import 'package:gestion/models/brand.dart';
import 'package:gestion/models/category.dart';
import 'package:gestion/models/movement.dart';
import 'package:gestion/models/movement_detail.dart';
import 'package:gestion/screens/manager/product_rotation_report_screen.dart';
import 'package:gestion/services/database_service.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final DatabaseService _dbService = DatabaseService();
  
  DateTime? _startDate;
  DateTime? _endDate;
  String? _selectedCategoryId;
  String? _selectedBrandId;
  bool _isGeneratingCsv = false;
  bool _isGeneratingPdf = false;

  late Stream<List<MovementDetail>> _movementsStream;

  @override
  void initState() {
    super.initState();
    _movementsStream = _dbService.getMovementDetailsStream();
  }

  void _applyFilters() {
    setState(() {
      _movementsStream = _dbService.getMovementDetailsStream(
        startDate: _startDate,
        endDate: _endDate,
        categoryId: _selectedCategoryId,
        brandId: _selectedBrandId,
      );
    });
  }

  Future<void> _generateAndShareCsv(List<MovementDetail> details) async {
    setState(() => _isGeneratingCsv = true);
    try {
      List<List<dynamic>> rows = [['ID Mov.', 'Producto', 'Categoría', 'Marca', 'Tipo', 'Cantidad', 'Fecha', 'Realizado por']];
      for (var detail in details) {
        rows.add([
          detail.movement.id.substring(0, 5),
          detail.product?.nombre ?? 'N/A',
          detail.category?.nombre ?? 'N/A',
          detail.brand?.nombre ?? 'N/A',
          detail.movement.tipoMovimiento.toString().split('.').last,
          detail.movement.cantidad,
          DateFormat('yyyy-MM-dd HH:mm').format(detail.movement.fechaMovimiento),
          detail.user?.nombre ?? 'N/A',
        ]);
      }
      final csv = const ListToCsvConverter().convert(rows);
      final directory = await getApplicationDocumentsDirectory();
      final path = '${directory.path}/reporte_movimientos.csv';
      final file = File(path);
      await file.writeAsString(csv);
      await Share.shareXFiles([XFile(path)], text: 'Reporte de Movimientos CSV');
    } catch (e, s) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error CSV: $e\n$s')));
    } finally {
      if(mounted) setState(() => _isGeneratingCsv = false);
    }
  }

  Future<void> _generateAndSharePdf(List<MovementDetail> details) async {
    setState(() => _isGeneratingPdf = true);
    try {
      final pdf = pw.Document();
      final headers = ['Producto', 'Tipo', 'Cantidad', 'Fecha', 'Usuario'];
      final data = details.map((d) => [
        d.product?.nombre ?? 'N/A',
        d.movement.tipoMovimiento.toString().split('.').last,
        d.movement.cantidad.toString(),
        DateFormat('dd/MM/yy HH:mm').format(d.movement.fechaMovimiento),
        d.user?.nombre ?? 'N/A'
      ]).toList();

      pdf.addPage(pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        header: (pw.Context context) => pw.Header(child: pw.Text('Reporte de Movimientos', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 20))),
        build: (pw.Context context) => [pw.Table.fromTextArray(headers: headers, data: data)],
      ));
      await Printing.sharePdf(bytes: await pdf.save(), filename: 'reporte_movimientos.pdf');
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error PDF: $e')));
    } finally {
      if(mounted) setState(() => _isGeneratingPdf = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reportes y Análisis'),
        actions: [
          IconButton(icon: const Icon(Icons.filter_list), tooltip: 'Filtrar vista previa', onPressed: _showFilterDialog),
        ],
      ),
      body: StreamBuilder<List<MovementDetail>>(
        stream: _movementsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error al cargar datos: ${snapshot.error}'));
          }
          final details = snapshot.data ?? [];

          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              Card(
                child: ListTile(
                  leading: const Icon(Icons.analytics_outlined, color: Colors.blue),
                  title: const Text('Reporte de Rotación de Productos', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text('Ver productos más y menos usados'),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ProductRotationReportScreen())),
                ),
              ),
              const Divider(height: 32),
              const Text('Exportar Movimientos Filtrados', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                icon: _isGeneratingCsv ? const CircularProgressIndicator(strokeWidth: 2, color: Colors.white) : const Icon(Icons.grid_on),
                label: const Text('Exportar a CSV'),
                onPressed: (_isGeneratingCsv || _isGeneratingPdf || details.isEmpty) ? null : () => _generateAndShareCsv(details),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                icon: _isGeneratingPdf ? const CircularProgressIndicator(strokeWidth: 2, color: Colors.white) : const Icon(Icons.picture_as_pdf),
                label: const Text('Exportar a PDF'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                onPressed: (_isGeneratingCsv || _isGeneratingPdf || details.isEmpty) ? null : () => _generateAndSharePdf(details),
              ),
              const Divider(height: 32),
              const Text('Vista Previa de Movimientos', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 8),
              if (details.isEmpty)
                const Center(child: Padding(padding: EdgeInsets.all(32.0), child: Text('No hay movimientos para los filtros seleccionados.')))
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: details.length,
                  itemBuilder: (context, index) {
                    final detail = details[index];
                    return ListTile(
                      leading: Icon(detail.movement.tipoMovimiento == MovementType.entrada ? Icons.arrow_downward : Icons.arrow_upward),
                      title: Text(detail.product?.nombre ?? 'Producto Desconocido'),
                      subtitle: Text(detail.category?.nombre ?? 'Sin Categoría'),
                      trailing: Text(DateFormat.yMd().format(detail.movement.fechaMovimiento)),
                    );
                  },
                ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _showFilterDialog() async {
    DateTime? tempStartDate = _startDate;
    DateTime? tempEndDate = _endDate;
    String? tempCategoryId = _selectedCategoryId;
    String? tempBrandId = _selectedBrandId;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Filtrar Reporte'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    StreamBuilder<List<Category>>(
                      stream: _dbService.getCategoriesStream(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) return const SizedBox.shrink();
                        return DropdownButtonFormField<String>(
                          value: tempCategoryId,
                          hint: const Text('Filtrar por categoría'),
                          items: snapshot.data!.map((c) => DropdownMenuItem(value: c.id, child: Text(c.nombre))).toList(),
                          onChanged: (value) => setDialogState(() => tempCategoryId = value),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                     StreamBuilder<List<Brand>>(
                      stream: _dbService.getBrandsStream(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) return const SizedBox.shrink();
                        return DropdownButtonFormField<String>(
                          value: tempBrandId,
                          hint: const Text('Filtrar por marca'),
                          items: snapshot.data!.map((b) => DropdownMenuItem(value: b.id, child: Text(b.nombre))).toList(),
                          onChanged: (value) => setDialogState(() => tempBrandId = value),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    ListTile(
                      title: Text(tempStartDate == null ? 'Fecha de inicio' : 'Desde: ${DateFormat('dd/MM/yyyy').format(tempStartDate!)}'),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: () async {
                        final picked = await showDatePicker(context: context, initialDate: _startDate ?? DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime.now());
                        if (picked != null) setDialogState(() => tempStartDate = picked);
                      },
                    ),
                    ListTile(
                      title: Text(tempEndDate == null ? 'Fecha de fin' : 'Hasta: ${DateFormat('dd/MM/yyyy').format(tempEndDate!)}'),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: () async {
                        final picked = await showDatePicker(context: context, initialDate: _endDate ?? DateTime.now(), firstDate: tempStartDate ?? DateTime(2020), lastDate: DateTime.now());
                        if (picked != null) setDialogState(() => tempEndDate = DateTime(picked.year, picked.month, picked.day, 23, 59, 59));
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                 TextButton(
                  onPressed: () {
                    setDialogState(() {
                      tempStartDate = null;
                      tempEndDate = null;
                      tempCategoryId = null;
                      tempBrandId = null;
                    });
                  },
                  child: const Text('Limpiar'),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _startDate = tempStartDate;
                      _endDate = tempEndDate;
                      _selectedCategoryId = tempCategoryId;
                      _selectedBrandId = tempBrandId;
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
}
