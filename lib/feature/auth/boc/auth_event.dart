abstract class AuthEvent {}

class LoginEvent extends AuthEvent {
  final String email;
  final String password;
  LoginEvent(this.email, this.password);
}

class SignUpEvent extends AuthEvent {
  final String name;
  final String phoneNumber;
  final String email;
  final String password;
  SignUpEvent(this.name, this.phoneNumber, this.email, this.password);
}

class ForgotPasswordEvent extends AuthEvent {
  final String email;
  ForgotPasswordEvent(this.email);
}

class SignOutEvent extends AuthEvent {}
