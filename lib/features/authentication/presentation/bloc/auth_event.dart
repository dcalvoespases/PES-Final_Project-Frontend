import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class LoginWithEmailRequested extends AuthEvent {
  final String email;
  final String password;

  const LoginWithEmailRequested({
    required this.email,
    required this.password,
  });

  @override
  List<Object?> get props => [email, password];
}

class LoginWithGoogleRequested extends AuthEvent {
  const LoginWithGoogleRequested();
}

class RegisterRequested extends AuthEvent {
  final String email;
  final String password;
  final String name;
  final String username;

  const RegisterRequested({
    required this.email,
    required this.password,
    required this.name,
    required this.username,
  });

  @override
  List<Object?> get props => [email, password, name, username];
}

class PasswordResetRequested extends AuthEvent {
  final String email;

  const PasswordResetRequested(this.email);

  @override
  List<Object?> get props => [email];
}

class LogoutRequested extends AuthEvent {
  const LogoutRequested();
}

class CheckAuthStatusRequested extends AuthEvent {
  const CheckAuthStatusRequested();
}

class AuthErrorDismissed extends AuthEvent {
  const AuthErrorDismissed();
}

class ContinueWithoutLoginRequested extends AuthEvent {
  const ContinueWithoutLoginRequested();
}

class DeletionRequested extends AuthEvent {
  const DeletionRequested();
}
