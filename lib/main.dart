import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app/app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Try to load from .env file (for development)
  // In production, these should be set via environment variables or build configuration
  String supabaseUrl = '';
  String supabaseAnonKey = '';

  try {
    await dotenv.load(fileName: ".env");
    supabaseUrl = dotenv.env['SUPABASE_URL'] ?? '';
    supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY'] ?? '';
  } catch (e) {
    // .env file not found - use environment variables or constants
    // For production builds, set these via:
    // - Android: local.properties or gradle config
    // - CI/CD: Environment variables
    supabaseUrl = const String.fromEnvironment('SUPABASE_URL', defaultValue: '');
    supabaseAnonKey = const String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: '');
  }

  // Validate that we have credentials
  if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) {
    throw Exception(
      'Supabase credentials not found. '
      'For development: create a .env file with SUPABASE_URL and SUPABASE_ANON_KEY. '
      'For production: set SUPABASE_URL and SUPABASE_ANON_KEY environment variables.'
    );
  }

  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseAnonKey
  );

  runApp(const SadiaFitnessZone());
}

