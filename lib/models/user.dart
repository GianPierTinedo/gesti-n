import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole { gerente, tecnico }

class User {
  final String id;
  final String nombre;
  final String correo;
  final UserRole tipoUsuario;

  User({
    required this.id,
    required this.nombre,
    required this.correo,
    required this.tipoUsuario,
  });

  // Método para convertir un User a un mapa que Firestore pueda guardar
  Map<String, dynamic> toFirestore() {
    return {
      'nombre': nombre,
      'correo': correo,
      'tipoUsuario': tipoUsuario.toString().split('.').last,
    };
  }

  factory User.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return User(
      id: doc.id,
      nombre: data['nombre'] ?? '',
      correo: data['correo'] ?? '',
      tipoUsuario: UserRole.values.firstWhere(
        (e) => e.toString().split('.').last == data['tipoUsuario'],
        orElse: () => UserRole.tecnico,
      ),
    );
  }
}
