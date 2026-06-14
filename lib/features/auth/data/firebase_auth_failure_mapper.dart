import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/errors/auth_failure.dart';

const String _genericErrorMessage =
    'Ocurrio un error inesperado. Intenta de nuevo.';

AuthFailure unknownAuthFailure() {
  return const AuthFailure('unknown', _genericErrorMessage);
}

AuthFailure mapFirebaseAuthException(FirebaseAuthException exception) {
  switch (exception.code) {
    case 'invalid-email':
      return const AuthFailure('invalid-email', 'Correo invalido.');
    case 'user-disabled':
      return const AuthFailure('user-disabled', 'Usuario deshabilitado.');
    case 'user-not-found':
      return const AuthFailure('user-not-found', 'Usuario no encontrado.');
    case 'wrong-password':
      return const AuthFailure('wrong-password', 'Contrasena incorrecta.');
    case 'email-already-in-use':
      return const AuthFailure(
        'email-already-in-use',
        'El correo ya esta registrado.',
      );
    case 'weak-password':
      return const AuthFailure(
        'weak-password',
        'La contrasena es muy debil.',
      );
    case 'operation-not-allowed':
      return const AuthFailure(
        'operation-not-allowed',
        'Operacion no permitida.',
      );
    case 'too-many-requests':
      return const AuthFailure(
        'too-many-requests',
        'Demasiados intentos. Intenta mas tarde.',
      );
    case 'network-request-failed':
      return const AuthFailure(
        'network-request-failed',
        'Error de red. Verifica tu conexion.',
      );
    default:
      return unknownAuthFailure();
  }
}
