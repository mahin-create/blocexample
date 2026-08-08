import 'package:filemanager/feature/auth/services/supabase_service.dart';

class AuthRepository {
  final AppSupabaseService service;

  AuthRepository(this.service);

  Future login(String email, String password) => service.logIn(email, password);

  Future signUp({
    required String name,
    required String phoneNumber,
    required String email,
    required String password,
  }) => service.signUp(
    name: name,
    phoneNumber: phoneNumber,
    email: email,
    password: password,
  );

  Future forgotPassword(String email) => service.forgotPassword(email);

  Future logOut() => service.signOut();
}
