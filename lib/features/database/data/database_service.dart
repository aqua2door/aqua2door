import 'package:supabase_flutter/supabase_flutter.dart';

class DatabaseService {
  DatabaseService(this._client);

  final SupabaseClient _client;

  Future<List<Map<String, dynamic>>> fetchProfile() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return [];
    return _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .limit(1);
  }

  Future<void> upsertProfile({
    required String name,
    required String phone,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw Exception('User is not authenticated.');
    await _client.from('profiles').upsert({
      'id': userId,
      'name': name,
      'phone': phone,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
  }
}
