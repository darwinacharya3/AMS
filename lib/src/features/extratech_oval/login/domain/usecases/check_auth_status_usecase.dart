// lib/src/features/extratech_oval/login/domain/usecases/check_auth_status_usecase.dart

import 'package:dartz/dartz.dart';
import '../failures/auth_failures.dart';
import '../repositories/auth_repository.dart';

class CheckAuthStatusUseCase {
  final AuthRepository repository;

  CheckAuthStatusUseCase(this.repository);

  Future<Either<AuthFailure, bool>> call() async {
    return await repository.isAuthenticated();
  }
}