import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../common/app_shell.dart';
import '../features/auth/screen/login_screen.dart';

class SadiaFitnessZone extends StatefulWidget {
  const SadiaFitnessZone({super.key});

  @override
  State<SadiaFitnessZone> createState() => _SadiaFitnessZoneState();
}

class _SadiaFitnessZoneState extends State<SadiaFitnessZone> {
  bool _isLoading = true;
  bool _isAuthenticated = false;

  @override
  void initState() {
    super.initState();
    _checkSession();
    // Listen to auth state changes
    Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      final session = data.session;
      setState(() {
        _isAuthenticated = session != null;
        _isLoading = false;
      });
    });
  }

  Future<void> _checkSession() async {
    final session = Supabase.instance.client.auth.currentSession;
    setState(() {
      _isAuthenticated = session != null;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Sadia Fitness Zone",
      debugShowCheckedModeBanner: false,
      home: _isLoading
          ? const Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            )
          : (_isAuthenticated ? const AppShell() : const LoginScreen()),
    );
  }
}