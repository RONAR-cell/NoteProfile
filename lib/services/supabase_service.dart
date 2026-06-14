import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  SupabaseService._();

  static const url = 'https://bhhplazgrbnwsuyprvhi.supabase.co';
  static const publishableKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.'
      'eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJoaHBsYXpncmJud3N1eXBydmhpIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODEyNjU1MzAsImV4cCI6MjA5Njg0MTUzMH0.'
      'XR4jRFqnq-pqf6MVkrvznqUGbFZaAqZcYL2Ouin3IsM';

  static Future<void> initialize() async {
    if (publishableKey.isEmpty) {
      throw StateError('Missing Supabase publishable key.');
    }

    await Supabase.initialize(
      url: url,
      publishableKey: publishableKey,
    );
  }
}

final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});
