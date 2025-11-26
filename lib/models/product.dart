import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  final String id;
  final String nombre;
  final String categoriaId;
  final String marcaId;
  final double precio;
  final String descripcion;
  final int cantidad;
  final int stockMinimo;

  Product({
    required this.id,
    required this.nombre,
    required this.categoriaId,
    required this.marcaId,
    required this.precio,
    required this.descripcion,
    required this.cantidad,
    required this.stockMinimo,
  });

  factory Product.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return Product(
      id: doc.id,
      nombre: data['nombre'] ?? '',
      categoriaId: data['categoriaId'] ?? '',
      marcaId: data['marcaId'] ?? '',
      precio: (data['precio'] ?? 0).toDouble(),
      descripcion: data['descripcion'] ?? '',
      cantidad: data['cantidad'] ?? 0,
      stockMinimo: data['stockMinimo'] ?? 5,
    );
  }

  // Método para convertir un Product a un mapa que Firestore pueda guardar
  Map<String, dynamic> toFirestore() {
    return {
      'nombre': nombre,
      'categoriaId': categoriaId,
      'marcaId': marcaId,
      'precio': precio,
      'descripcion': descripcion,
      'cantidad': cantidad,
      'stockMinimo': stockMinimo,
    };
  }
}
