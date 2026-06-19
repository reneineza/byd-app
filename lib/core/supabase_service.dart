import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static Future<void> initialize() async {
    // Replace these placeholders with your actual Supabase URL and Anon Key
    const supabaseUrl = 'https://vglmqzmufodwqglfpgvt.supabase.co';
    const supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZnbG1xem11Zm9kd3FnbGZwZ3Z0Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzY3ODk2MzYsImV4cCI6MjA5MjM2NTYzNn0.LAKYPcPWse-CBnqO55-XpIGcAcrzv02a-xDoWqr7m3g';

    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
    );
  }

  static SupabaseClient get client => Supabase.instance.client;
}
