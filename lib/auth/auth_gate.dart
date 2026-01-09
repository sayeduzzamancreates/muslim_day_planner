import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'login_page.dart';
import '../home/home_page.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final Stream<AuthState> _authStream;

  @override
  void initState() { //it runs once when widget is created
    super.initState();
    _authStream = Supabase.instance.client.auth.onAuthStateChange; //stores the authentication state
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: _authStream,
      builder: (context, snapshot) {
        final session = Supabase.instance.client.auth.currentSession;

// the stream has started listening
// but has not received any data yet
        if (snapshot.connectionState == ConnectionState.waiting) { 
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()), //loading is happening
          );
        }

        if (session == null) {
          return const LoginPage(); //new/logged out user
        }

        return const HomePage(); //logged in user
      },
    );
  }
}
