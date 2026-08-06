import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRepository {
  final SupabaseClient _supabase;

  // Constructor menerima instance Supabase
  AuthRepository(this._supabase);

  // Mendapatkan sesi user saat ini
  User? get currentUser => _supabase.auth.currentUser;

  // Stream (aliran data real-time) untuk memantau perubahan status login/logout
  Stream<AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;

  // Fungsi Login
  Future<AuthResponse> login({required String email, required String password}) async {
    return await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  // Fungsi Logout
  Future<void> logout() async {
    await _supabase.auth.signOut();
  }
}