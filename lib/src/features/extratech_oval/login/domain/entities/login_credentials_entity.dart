// lib/src/features/extratech_oval/login/domain/entities/login_credentials_entity.dart

import 'package:equatable/equatable.dart';

class LoginCredentialsEntity extends Equatable {
  final String email;
  final String password;
  final bool rememberMe;

  const LoginCredentialsEntity({
    required this.email,
    required this.password,
    this.rememberMe = false,
  });

  @override
  List<Object> get props => [email, password, rememberMe];

  LoginCredentialsEntity copyWith({
    String? email,
    String? password,
    bool? rememberMe,
  }) {
    return LoginCredentialsEntity(
      email: email ?? this.email,
      password: password ?? this.password,
      rememberMe: rememberMe ?? this.rememberMe,
    );
  }
}