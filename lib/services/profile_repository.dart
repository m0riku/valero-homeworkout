import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/profile.dart';

// Profil disimpan di tabel Supabase "profil", dimuat sekali saat startup
class ProfileRepository {
  ProfileRepository._();
  static final instance = ProfileRepository._();

  SupabaseClient get _db => Supabase.instance.client;

  Profile? _profile;
  Profile? get profile => _profile;

  Future<void> load() async {
    final userId = _db.auth.currentUser?.id;
    if (userId == null) {
      _profile = null;
      return;
    }
    final row = await _db
        .from('profil')
        .select('nama, id_tujuan, waktu_menit')
        .eq('user_id', userId)
        .maybeSingle();
    try {
      _profile = row == null ? null : Profile.fromJson(row);
      // Pastikan tujuan yang tersimpan masih ada di daftar pilihan
      _profile?.goal;
    } catch (_) {
      // Data lama atau tidak valid: anggap belum ada profil dan ulang onboarding
      _profile = null;
    }
  }

  Future<void> save(Profile profile) async {
    await _db.from('profil').upsert({
      ...profile.toJson(),
      'user_id': _db.auth.currentUser!.id,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
    _profile = profile;
  }

}
