import 'package:cloud_firestore/cloud_firestore.dart';

class Brand {
  final String id;
  final String nombre;

  Brand({required this.id, required this.nombre});

  factory Brand.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return Brand(
      id: doc.id,
      nombre: data['nombre'] ?? '',
    );
  }

  // Método para convertir una Brand a un mapa que Firestore pueda guardar
  Map<String, dynamic> toFirestore() {
    return {
      'nombre': nombre,
    };
  }
}
