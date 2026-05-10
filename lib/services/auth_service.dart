// Servicio de autenticacion con Firebase Auth
// Maneja el registro, inicio de sesion y cierre de sesion

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Stream que emite el usuario actual cada vez que cambia su estado
  Stream<User?> get estadoAuth => _auth.authStateChanges();

  // Devuelve el usuario de Firebase actualmente autenticado
  User? get usuarioActual => _auth.currentUser;

  // Registra un nuevo usuario con correo y contrasena
  Future<UserModel?> registrar({
    required String nombre,
    required String email,
    required String password,
  }) async {
    try {
      final credencial = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final firebaseUser = credencial.user;
      if (firebaseUser == null) return null;

      // Actualiza el nombre en el perfil de Firebase Auth
      await firebaseUser.updateDisplayName(nombre);

      // Crea el documento del usuario en Firestore
      final nuevoUsuario = UserModel(
        uid: firebaseUser.uid,
        nombre: nombre,
        email: email,
        ultimaSesion: DateTime.now(),
      );

      await _firestore
          .collection('usuarios')
          .doc(firebaseUser.uid)
          .set(nuevoUsuario.toFirestore());

      return nuevoUsuario;
    } on FirebaseAuthException catch (e) {
      throw _traducirError(e.code);
    }
  }

  // Inicia sesion con correo y contrasena existentes
  Future<UserModel?> iniciarSesion({
    required String email,
    required String password,
  }) async {
    try {
      final credencial = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final firebaseUser = credencial.user;
      if (firebaseUser == null) return null;

      // Obtiene los datos del usuario desde Firestore
      final doc = await _firestore
          .collection('usuarios')
          .doc(firebaseUser.uid)
          .get();

      if (!doc.exists || doc.data() == null) return null;

      return UserModel.fromFirestore(doc.data()!);
    } on FirebaseAuthException catch (e) {
      throw _traducirError(e.code);
    }
  }

  // Cierra la sesion del usuario actual
  Future<void> cerrarSesion() async {
    await _auth.signOut();
  }

  // Traduce los codigos de error de Firebase a mensajes en espanol
  String _traducirError(String codigo) {
    switch (codigo) {
      case 'email-already-in-use':
        return 'Este correo ya esta registrado';
      case 'invalid-email':
        return 'El correo no es valido';
      case 'user-not-found':
        return 'No existe una cuenta con este correo';
      case 'wrong-password':
        return 'La contrasena es incorrecta';
      case 'weak-password':
        return 'La contrasena debe tener al menos 6 caracteres';
      default:
        return 'Ocurrio un error. Intenta de nuevo';
    }
  }
}
