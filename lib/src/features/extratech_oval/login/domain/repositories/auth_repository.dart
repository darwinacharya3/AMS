// lib/src/features/extratech_oval/login/domain/repositories/auth_repository.dart

import 'package:dartz/dartz.dart';
import '../entities/user_entity.dart';
import '../entities/login_credentials_entity.dart';
import '../failures/auth_failures.dart';

abstract class AuthRepository {
  Future<Either<AuthFailure, UserEntity>> login(LoginCredentialsEntity credentials);
  Future<Either<AuthFailure, Unit>> logout();
  Future<Either<AuthFailure, bool>> isAuthenticated();
  Future<Either<AuthFailure, LoginCredentialsEntity?>> getSavedCredentials();
  Future<Either<AuthFailure, Unit>> saveCredentials(LoginCredentialsEntity credentials);
  Future<Either<AuthFailure, Unit>> clearCredentials();
  Future<Either<AuthFailure, Unit>> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  });
}