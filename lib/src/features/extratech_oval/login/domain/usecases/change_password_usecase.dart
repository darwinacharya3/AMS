// lib/src/features/extratech_oval/login/domain/usecases/change_password_usecase.dart

import 'package:dartz/dartz.dart';
import '../failures/auth_failures.dart';
import '../repositories/auth_repository.dart';

class ChangePasswordUseCase {
  final AuthRepository repository;

  ChangePasswordUseCase(this.repository);

  Future<Either<AuthFailure, Unit>> call({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    // Validation
    if (currentPassword.isEmpty) {
      return const Left(ValidationFailure('Current password is required'));
    }

    if (newPassword.isEmpty) {
      return const Left(ValidationFailure('New password is required'));
    }

    if (confirmPassword.isEmpty) {
      return const Left(ValidationFailure('Please confirm your password'));
    }

    if (newPassword.length < 6) {
      return const Left(ValidationFailure('Password must be at least 6 characters'));
    }

    if (newPassword != confirmPassword) {
      return const Left(ValidationFailure('Passwords do not match'));
    }

    if (currentPassword == newPassword) {
      return const Left(ValidationFailure('New password must be different from current password'));
    }

    return await repository.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
      confirmPassword: confirmPassword,
    );
  }
}