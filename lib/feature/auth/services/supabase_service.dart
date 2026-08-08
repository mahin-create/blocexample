import 'package:supabase_flutter/supabase_flutter.dart';

class AppSupabaseService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // =========================
  // SIGN UP
  // =========================
  Future<AuthResponse> signUp({
    required String name,
    required String phoneNumber,
    required String email,
    required String password,
  }) async {
    final AuthResponse response = await _supabase.auth.signUp(
      email: email,
      password: password,
      data: {'name': name, 'phoneNumber': phoneNumber},
    );

    return response;
  }

  // =========================
  // LOGIN
  // =========================
  Future<AuthResponse> logIn(String email, String password) async {
    final AuthResponse response = await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );

    return response;
  }

  // =========================
  // FORGOT PASSWORD
  // =========================
  Future<void> forgotPassword(String email) async {
    await _supabase.auth.resetPasswordForEmail(email);
  }

  // =========================
  // SIGN OUT
  // =========================
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  // =========================
  // CURRENT USER
  // =========================
  User? get currentUser {
    return _supabase.auth.currentUser;
  }

  // =========================
  // CURRENT SESSION
  // =========================
  Session? get currentSession {
    return _supabase.auth.currentSession;
  }

  // =========================
  // AUTH STATE CHANGES
  // =========================
  Stream<AuthState> get authStateChanges {
    return _supabase.auth.onAuthStateChange;
  }
}
