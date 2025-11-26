import 'package:cloud_firestore/cloud_firestore.dart';

enum AssetStatus { enUso, enMantenimiento, disponible, deBaja }

class Asset {
  final String id;
  final String nombre;
  final String codigo;
  final AssetStatus estado;
  final String? usuarioAsignadoId;

  Asset({
    required this.id,
    required this.nombre,
    required this.codigo,
    required this.estado,
    this.usuarioAsignadoId,
  });

  factory Asset.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return Asset(
      id: doc.id,
      nombre: data['nombre'] ?? '',
      codigo: data['codigo'] ?? '',
      estado: AssetStatus.values.firstWhere(
        (e) => e.toString().split('.').last == data['estado'],
        orElse: () => AssetStatus.disponible,
      ),
      usuarioAsignadoId: data['usuarioAsignadoId'],
    );
  }

  // Método para convertir un Asset a un mapa para guardarlo en Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'nombre': nombre,
      'codigo': codigo,
      'estado': estado.toString().split('.').last,
      'usuarioAsignadoId': usuarioAsignadoId,
    };
  }
}
