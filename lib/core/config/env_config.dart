import 'package:flutter_dotenv/flutter_dotenv.dart';

class EnvConfig {
  EnvConfig._();

  static const String _dartDefineUrl = String.fromEnvironment('SUPABASE_URL');
  static const String _dartDefineAnonKey =
      String.fromEnvironment('SUPABASE_ANON_KEY');

  static Future<void> load() async {
    try {
      await dotenv.load(fileName: '.env');
    } catch (_) {}
  }

  static String get supabaseUrl {
    if (_dartDefineUrl.isNotEmpty) {
      return _dartDefineUrl;
    }
    final envUrl = dotenv.maybeGet('SUPABASE_URL') ?? '';
    if (envUrl.isEmpty) {
      throw StateError('SUPABASE_URL belum dikonfigurasi.');
    }
    return envUrl;
  }

  static String get supabaseAnonKey {
    if (_dartDefineAnonKey.isNotEmpty) {
      return _dartDefineAnonKey;
    }
    final envKey = dotenv.maybeGet('SUPABASE_ANON_KEY') ?? '';
    if (envKey.isEmpty) {
      throw StateError('SUPABASE_ANON_KEY belum dikonfigurasi.');
    }
    return envKey;
  }
}
