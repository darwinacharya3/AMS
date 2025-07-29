// lib/src/features/extratech_oval/login/data/models/login_request_model.dart

import '../../domain/entities/login_credentials_entity.dart';

class LoginRequestModel {
  final String email;
  final String password;

  const LoginRequestModel({
    required this.email,
    required this.password,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'password': password,
    };
  }

  factory LoginRequestModel.fromEntity(LoginCredentialsEntity credentials) {
    return LoginRequestModel(
      email: credentials.email,
      password: credentials.password,
    );
  }
}