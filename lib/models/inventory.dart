class Inventory {
  final int id;
  final int productoId;
  final int cantidad;
  final double valorTotal;
  final DateTime fechaActualizacion;

  Inventory({
    required this.id,
    required this.productoId,
    required this.cantidad,
    required this.valorTotal,
    required this.fechaActualizacion,
  });
}
