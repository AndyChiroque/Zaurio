# Auth Module Audit Dump

This dump captures the current state of the authentication module and its direct dependencies.

## UI

### lib/features/auth/presentation/login_screen.dart

```dart
import 'package:flutter/material.dart';

import '../../../core/utils/app_validators.dart';
import '../data/auth_repository.dart'; // Tu motor de datos

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // Conectamos con la capa de datos
  final AuthRepository _authRepository = AuthRepository();

  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    // 1. Llamamos a tu repositorio
    final result = await _authRepository.signIn(
      _emailController.text.trim(),
      _passwordController.text.trim(),
    );

    if (!mounted) {
      return;
    }

    setState(() => _isLoading = false);

    // 2. Manejamos el AuthResult que te generó tu asistente
    if (result.isSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('¡Ingreso exitoso! Preparando notas...'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      // Usamos el mensaje traducido al español
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.failure!.message),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notero - Iniciar Sesión'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.lock_outline, size: 80, color: Colors.indigo),
              const SizedBox(height: 32),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Correo Electrónico',
                  prefixIcon: Icon(Icons.email_outlined),
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: AppValidators.validateEmail,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _passwordController,
                decoration: const InputDecoration(
                  labelText: 'Contraseña',
                  prefixIcon: Icon(Icons.password_outlined),
                  border: OutlineInputBorder(),
                ),
                obscureText: true,
                validator: AppValidators.validatePassword,
              ),
              const SizedBox(height: 32),
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: Colors.indigo,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: _handleLogin,
                      child: const Text(
                        'Ingresar',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
```

## Estado / Logica

No se encontraron Providers, Blocs, Cubits o controladores separados dentro de `features/auth`. La logica de estado del login esta contenida en la clase `_LoginScreenState` y se comunica directamente con `AuthRepository`.

## Datos

### lib/features/auth/data/auth_repository.dart

```dart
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
```

### lib/features/auth/data/firebase_auth_failure_mapper.dart

```dart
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
```

### lib/core/errors/auth_failure.dart

```dart
class AuthFailure {
  final String code;
  final String message;

  const AuthFailure(this.code, this.message);
}

class AuthResult<T> {
  final T? data;
  final AuthFailure? failure;

  bool get isSuccess => failure == null;

  const AuthResult._({this.data, this.failure});

  factory AuthResult.success([T? data]) => AuthResult._(data: data);

  factory AuthResult.failure(AuthFailure failure) =>
      AuthResult._(failure: failure);
}
```

## Herramientas Globales (validadores)

### lib/core/utils/app_validators.dart

```dart
class AppValidators {
  // Función reutilizable para el correo
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Por favor, ingresa tu correo';
    }
    final emailRegExp = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegExp.hasMatch(value.trim())) {
      return 'Ingresa un correo válido';
    }
    return null; // Todo correcto
  }

  // Función reutilizable para la contraseña
  static String? validatePassword(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Por favor, ingresa tu contraseña';
    }
    if (value.trim().length < 6) {
      return 'La contraseña debe tener al menos 6 caracteres';
    }
    return null; // Todo correcto
  }
}
```

## Dependencias

### pubspec.yaml

```yaml
name: notero_flutter_app
description: "A new Flutter project."
# The following line prevents the package from being accidentally published to
# pub.dev using `flutter pub publish`. This is preferred for private packages.
publish_to: 'none' # Remove this line if you wish to publish to pub.dev

# The following defines the version and build number for your application.
# A version number is three numbers separated by dots, like 1.2.43
# followed by an optional build number separated by a +.
# Both the version and the builder number may be overridden in flutter
# build by specifying --build-name and --build-number, respectively.
# In Android, build-name is used as versionName while build-number used as versionCode.
# Read more about Android versioning at https://developer.android.com/studio/publish/versioning
# In iOS, build-name is used as CFBundleShortVersionString while build-number is used as CFBundleVersion.
# Read more about iOS versioning at
# https://developer.apple.com/library/archive/documentation/General/Reference/InfoPlistKeyReference/Articles/CoreFoundationKeys.html
# In Windows, build-name is used as the major, minor, and patch parts
# of the product and file versions while build-number is used as the build suffix.
version: 1.0.0+1

environment:
  sdk: ^3.12.0

# Dependencies specify other packages that your package needs in order to work.
# To automatically upgrade your package dependencies to the latest versions
# consider running `flutter pub upgrade --major-versions`. Alternatively,
# dependencies can be manually updated by changing the version numbers below to
# the latest version available on pub.dev. To see which dependencies have newer
# versions available, run `flutter pub outdated`.
dependencies:
  flutter:
    sdk: flutter

  # The following adds the Cupertino Icons font to your application.
  # Use with the CupertinoIcons class for iOS style icons.
  cupertino_icons: ^1.0.8
  firebase_core: ^4.9.0
  firebase_auth: ^6.5.1
  cloud_firestore: ^6.4.1

dev_dependencies:
  flutter_test:
    sdk: flutter

  # The "flutter_lints" package below contains a set of recommended lints to
  # encourage good coding practices. The lint set provided by the package is
  # activated in the `analysis_options.yaml` file located at the root of your
  # package. See that file for information about deactivating specific lint
  # rules and activating additional ones.
  flutter_lints: ^6.0.0

# For information on the generic Dart part of this file, see the
# following page: https://dart.dev/tools/pub/pubspec

# The following section is specific to Flutter packages.
flutter:

  # The following line ensures that the Material Icons font is
  # included with your application, so that you can use the icons in
  # the material Icons class.
  uses-material-design: true

  # To add assets to your application, add an assets section, like this:
  # assets:
  #   - images/a_dot_burr.jpeg
  #   - images/a_dot_ham.jpeg

  # An image asset can refer to one or more resolution-specific "variants", see
  # https://flutter.dev/to/resolution-aware-images

  # For details regarding adding assets from package dependencies, see
  # https://flutter.dev/to/asset-from-package

  # To add custom fonts to your application, add a fonts section here,
  # in this "flutter" section. Each entry in this list should have a
  # "family" key with the font family name, and a "fonts" key with a
  # list giving the asset and other descriptors for the font. For
  # example:
  # fonts:
  #   - family: Schyler
  #     fonts:
  #       - asset: fonts/Schyler-Regular.ttf
  #       - asset: fonts/Schyler-Italic.ttf
  #         style: italic
  #   - family: Trajan Pro
  #     fonts:
  #       - asset: fonts/TrajanPro.ttf
  #       - asset: fonts/TrajanPro_Bold.ttf
  #         weight: 700
  #
  # For details regarding fonts from package dependencies,
  # see https://flutter.dev/to/font-from-package
```
