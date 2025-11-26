import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:gestion/models/user.dart';

class AuthService {
  final firebase_auth.FirebaseAuth _firebaseAuth = firebase_auth.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Obtener detalles del usuario desde Firestore
  Future<User?> getUserDetails(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return User.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Error en getUserDetails: $e');
      return null;
    }
  }

  // Iniciar sesión con correo y contraseña
  Future<User?> login(String correo, String contrasena) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: correo,
        password: contrasena,
      );
      if (credential.user != null) {
        return await getUserDetails(credential.user!.uid);
      }
      return null;
    } on firebase_auth.FirebaseAuthException catch (e) {
      print('Error de login: ${e.message}');
      return null;
    }
  }

  // Registrar un nuevo usuario
  Future<User?> signUp({
    required String nombre,
    required String correo,
    required String contrasena,
    required UserRole tipoUsuario,
  }) async {
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: correo,
        password: contrasena,
      );
      if (credential.user != null) {
        final newUser = User(
          id: credential.user!.uid,
          nombre: nombre,
          correo: correo,
          tipoUsuario: tipoUsuario,
        );
        await _firestore
            .collection('users')
            .doc(credential.user!.uid)
            .set(newUser.toFirestore());
        return newUser;
      }
      return null;
    } on firebase_auth.FirebaseAuthException catch (e) {
      print('Error de signUp: ${e.message}');
      return null;
    }
  }

  // Cerrar sesión
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }
}
