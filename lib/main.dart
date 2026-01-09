import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth/auth_gate.dart';
import 'auth/login_page.dart';
import 'auth/registration_page.dart';
import 'home/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Supabase initialization
  await Supabase.initialize(
    url: 'https://edytvqzjqagzuiihwbja.supabase.co',
    anonKey: 'sb_publishable_3v8FxGGWmdYkW61eBkalfg_hvM3Xxs4',
  );

  runApp(const MyApp());//launches flutter application
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Muslim Day Planner',
      theme: ThemeData(primarySwatch: Colors.purple),


      //  AuthGate handles login / logout automatically
      home: const AuthGate(),

      routes: { // Also can be done by Navigator.push
        '/login': (context) => const LoginPage(),
        '/register': (context) => const RegistrationPage(),
        '/home': (context) => const HomePage(),
      },
    );
  }
}
