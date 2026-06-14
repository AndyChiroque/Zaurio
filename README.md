# Notero Flutter App

Aplicacion Flutter para gestionar notas con autenticacion mediante Firebase.

Actualmente el proyecto incluye una pantalla de inicio de sesion conectada a Firebase Auth. Tambien tiene `cloud_firestore` instalado para integrar persistencia de notas en Firestore.

## Tecnologias

- Flutter
- Dart SDK `^3.12.0`
- Firebase Core
- Firebase Auth
- Cloud Firestore
- Material 3

## Requisitos

- Flutter SDK instalado
- Un proyecto Firebase configurado
- Firebase CLI y FlutterFire CLI si necesitas regenerar la configuracion Firebase
- Android Studio, Xcode o el entorno de escritorio/web segun la plataforma objetivo

## Configuracion Inicial

Instala las dependencias:

```sh
flutter pub get
```

Verifica el entorno local:

```sh
flutter doctor
```

Ejecuta la app:

```sh
flutter run
```

## Firebase

La app inicializa Firebase en `lib/main.dart`:

```dart
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

La configuracion por plataforma se genera en `lib/firebase_options.dart` mediante FlutterFire CLI.

Para regenerarla:

```sh
dart pub global activate flutterfire_cli
flutterfire configure
```

Archivos relevantes:

- `lib/firebase_options.dart`: opciones Firebase por plataforma.
- `android/app/google-services.json`: configuracion Android de Firebase.
- `ios/Runner/GoogleService-Info.plist`: configuracion iOS, si se habilita iOS.
- `macos/Runner/GoogleService-Info.plist`: configuracion macOS, si se habilita macOS.

Estos archivos contienen configuracion de cliente. No deben incluir llaves privadas de servidor ni credenciales de service accounts.

## Variables y Secretos

El proyecto ignora archivos `.env` locales y permite versionar plantillas como `.env.example`.

No guardes secretos reales en el frontend, por ejemplo:

- `FIREBASE_PRIVATE_KEY`
- `SERVICE_ACCOUNT_JSON`
- `DATABASE_URL`
- `JWT_SECRET`
- claves secretas de Stripe, SMTP u otros servicios privados

Para operaciones sensibles usa un backend, Cloud Functions o un servicio equivalente.

## Autenticacion

La capa de autenticacion esta en:

```txt
lib/features/auth/data/auth_repository.dart
```

Actualmente usa Firebase Auth para:

- iniciar sesion con correo y contrasena
- registrar usuarios desde el repositorio
- cerrar sesion
- mapear errores de Firebase a mensajes controlados

La pantalla principal actual es:

```txt
lib/features/auth/presentation/login_screen.dart
```

## Estructura del Proyecto

```txt
lib/
  core/
    errors/
    utils/
  features/
    auth/
      data/
      presentation/
  firebase_options.dart
  main.dart
```

## Comandos Utiles

Analizar el codigo:

```sh
flutter analyze
```

Ejecutar tests:

```sh
flutter test
```

Compilar Android:

```sh
flutter build apk
```

Compilar web:

```sh
flutter build web
```

## Estado Actual

- Firebase se inicializa al arrancar la app.
- La pantalla inicial es `LoginScreen`.
- Firebase Auth esta integrado para login, registro y logout desde `AuthRepository`.
- Firestore esta agregado como dependencia, pero todavia no se usa en una feature de notas.

## Siguientes Pasos Sugeridos

1. Crear el flujo de registro desde UI.
2. Agregar pantalla principal de notas despues del login exitoso.
3. Persistir notas en Cloud Firestore.
4. Agregar reglas de seguridad para Firestore basadas en `request.auth.uid`.
5. Agregar tests para validadores y repositorio de autenticacion.
