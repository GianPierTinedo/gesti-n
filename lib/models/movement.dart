import 'package:cloud_firestore/cloud_firestore.dart';

enum MovementType { entrada, salida }

enum MovementStatus { pendiente, aprobado, rechazado }

class Movement {
  final String id;
  final String productoId;
  final String usuarioId;
  final MovementType tipoMovimiento;
  final MovementStatus estado;
  final int cantidad;
  final DateTime fechaMovimiento;
  final String? motivo;
  final String? comentarios;
  final String? proveedor;
  final String? numeroGuia;

  Movement({
    required this.id,
    required this.productoId,
    required this.usuarioId,
    required this.tipoMovimiento,
    required this.estado,
    required this.cantidad,
    required this.fechaMovimiento,
    this.motivo,
    this.comentarios,
    this.proveedor,
    this.numeroGuia,
  });

  factory Movement.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return Movement(
      id: doc.id,
      productoId: data['productoId'] ?? '',
      usuarioId: data['usuarioId'] ?? '',
      tipoMovimiento: MovementType.values.firstWhere(
        (e) => e.toString().split('.').last == data['tipoMovimiento'],
        orElse: () => MovementType.salida,
      ),
      estado: MovementStatus.values.firstWhere(
        (e) => e.toString().split('.').last == data['estado'],
        orElse: () => MovementStatus.aprobado,
      ),
      cantidad: data['cantidad'] ?? 0,
      fechaMovimiento: (data['fechaMovimiento'] as Timestamp).toDate(),
      motivo: data['motivo'],
      comentarios: data['comentarios'],
      proveedor: data['proveedor'],
      numeroGuia: data['numeroGuia'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'productoId': productoId,
      'usuarioId': usuarioId,
      'tipoMovimiento': tipoMovimiento.toString().split('.').last,
      'estado': estado.toString().split('.').last,
      'cantidad': cantidad,
      'fechaMovimiento': Timestamp.fromDate(fechaMovimiento),
      if (motivo != null) 'motivo': motivo,
      if (comentarios != null) 'comentarios': comentarios,
      if (proveedor != null) 'proveedor': proveedor,
      if (numeroGuia != null) 'numeroGuia': numeroGuia,
    };
  }
}
