import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'features/auth/presentation/login_screen.dart'; // Importamos tu nueva pantalla

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const NoteroApp());
}

class NoteroApp extends StatelessWidget {
  const NoteroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Notero App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
      ),
      // ¡Aquí está el cambio clave!
      home: const LoginScreen(), 
    );
  }
}