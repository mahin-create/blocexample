import 'package:filemanager/feature/auth/bloc/auth_event.dart';
import 'package:filemanager/feature/auth/bloc/auth_state.dart';
import 'package:filemanager/feature/auth/repo/auth_repository.dart';
import 'package:filemanager/core/error/error_message.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository repository;

  AuthBloc(this.repository) : super(AuthInitial()) {
    on<LoginEvent>(_login);
    on<SignUpEvent>(_signUp);
    on<ForgotPasswordEvent>(_forgotPassword);
    on<SignOutEvent>(_logOut);
  }

  // Login
  Future<void> _login(LoginEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());

    try {
      await repository.login(event.email, event.password);

      emit(AuthSuccess());
    } on AuthException catch (e) {
      emit(AuthFailure(ErrorMessage.auth(e)));
    } catch (e) {
      emit(AuthFailure(ErrorMessage.auth(e)));
    }
  }

  // Sign Up
  Future<void> _signUp(SignUpEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());

    try {
      await repository.signUp(
        name: event.name,
        phoneNumber: event.phoneNumber,
        email: event.email,
        password: event.password,
      );

      emit(AuthSuccess());
    } on AuthException catch (e) {
      emit(AuthFailure(ErrorMessage.auth(e)));
    } catch (e) {
      emit(AuthFailure(ErrorMessage.auth(e)));
    }
  }

  // Forgot Password
  Future<void> _forgotPassword(
    ForgotPasswordEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    try {
      await repository.forgotPassword(event.email);

      emit(AuthSuccess());
    } on AuthException catch (e) {
      emit(AuthFailure(ErrorMessage.auth(e)));
    } catch (e) {
      emit(AuthFailure(ErrorMessage.auth(e)));
    }
  }

  // Logout
  Future<void> _logOut(SignOutEvent event, Emitter<AuthState> emit) async {
    try {
      emit(AuthLoading());
      await repository.logOut();

      emit(AuthInitial());
    } on AuthException catch (e) {
      emit(AuthFailure(ErrorMessage.auth(e)));
    } catch (e) {
      emit(AuthFailure(ErrorMessage.auth(e)));
    }
  }
}
