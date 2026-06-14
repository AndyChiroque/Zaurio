import 'dart:developer' as developer;

import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/errors/auth_failure.dart';
import 'firebase_auth_failure_mapper.dart';

class AuthRepository {
  // Instancia oficial de Firebase Auth (nuestra conexión directa con Google)
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  // 1. Función para Registrar un usuario nuevo
  Future<AuthResult<UserCredential>> signUp(
    String email,
    String password,
  ) async {
    try {
      // Va a los servidores de Google y crea el usuario en tu base de datos
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return AuthResult.success(credential);
    } on FirebaseAuthException catch (e, st) {
      final failure = mapFirebaseAuthException(e);
      developer.log(
        'Auth signUp failed',
        name: 'AuthRepository',
        error: e,
        stackTrace: st,
      );
      return AuthResult.failure(failure);
    } catch (e, st) {
      developer.log(
        'Auth signUp failed',
        name: 'AuthRepository',
        error: e,
        stackTrace: st,
      );
      return AuthResult.failure(unknownAuthFailure());
    }
  }

  // 2. Función para Iniciar Sesión con un usuario existente
  Future<AuthResult<UserCredential>> signIn(
    String email,
    String password,
  ) async {
    try {
      // Va a Google y verifica que el correo y contraseña coincidan
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return AuthResult.success(credential);
    } on FirebaseAuthException catch (e, st) {
      final failure = mapFirebaseAuthException(e);
      developer.log(
        'Auth signIn failed',
        name: 'AuthRepository',
        error: e,
        stackTrace: st,
      );
      return AuthResult.failure(failure);
    } catch (e, st) {
      developer.log(
        'Auth signIn failed',
        name: 'AuthRepository',
        error: e,
        stackTrace: st,
      );
      return AuthResult.failure(unknownAuthFailure());
    }
  }

  // 3. Función para Cerrar Sesión
  Future<AuthResult<void>> signOut() async {
    try {
      await _firebaseAuth.signOut();
      return AuthResult.success();
    } on FirebaseAuthException catch (e, st) {
      final failure = mapFirebaseAuthException(e);
      developer.log(
        'Auth signOut failed',
        name: 'AuthRepository',
        error: e,
        stackTrace: st,
      );
      return AuthResult.failure(failure);
    } catch (e, st) {
      developer.log(
        'Auth signOut failed',
        name: 'AuthRepository',
        error: e,
        stackTrace: st,
      );
      return AuthResult.failure(unknownAuthFailure());
    }
  }
}