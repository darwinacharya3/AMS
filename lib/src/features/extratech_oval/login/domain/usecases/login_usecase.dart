// lib/src/features/extratech_oval/login/domain/usecases/login_usecase.dart

import 'package:dartz/dartz.dart';
import '../entities/user_entity.dart';
import '../entities/login_credentials_entity.dart';
import '../failures/auth_failures.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository repository;

  LoginUseCase(this.repository);

  Future<Either<AuthFailure, UserEntity>> call(LoginCredentialsEntity credentials) async {
    // Basic validation
    if (credentials.email.isEmpty) {
      return const Left(ValidationFailure('Email is required'));
    }

    if (credentials.password.isEmpty) {
      return const Left(ValidationFailure('Password is required'));
    }

    // Email format validation
    if (!_isValidEmail(credentials.email)) {
      return const Left(ValidationFailure('Please enter a valid email address'));
    }

    // Password length validation
    if (credentials.password.length < 6) {
      return const Left(ValidationFailure('Password must be at least 6 characters'));
    }

    return await repository.login(credentials);
  }

  bool _isValidEmail(String email) {
    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
    return emailRegex.hasMatch(email);
  }
}