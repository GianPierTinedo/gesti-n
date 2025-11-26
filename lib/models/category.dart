import 'package:cloud_firestore/cloud_firestore.dart';

class Category {
  final String id;
  final String nombre;

  Category({required this.id, required this.nombre});

  factory Category.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return Category(
      id: doc.id,
      nombre: data['nombre'] ?? '',
    );
  }

  // Método para convertir una Category a un mapa que Firestore pueda guardar
  Map<String, dynamic> toFirestore() {
    return {
      'nombre': nombre,
    };
  }
}
