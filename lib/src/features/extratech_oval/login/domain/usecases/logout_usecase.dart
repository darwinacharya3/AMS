// lib/src/features/extratech_oval/login/domain/usecases/logout_usecase.dart

import 'package:dartz/dartz.dart';
import '../failures/auth_failures.dart';
import '../repositories/auth_repository.dart';

class LogoutUseCase {
  final AuthRepository repository;

  LogoutUseCase(this.repository);

  Future<Either<AuthFailure, Unit>> call() async {
    return await repository.logout();
  }
}