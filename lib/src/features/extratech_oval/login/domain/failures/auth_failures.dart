// lib/src/features/extratech_oval/login/domain/failures/auth_failures.dart

import 'package:equatable/equatable.dart';

abstract class AuthFailure extends Equatable {
  final String message;
  
  const AuthFailure(this.message);
  
  @override
  List<Object> get props => [message];
}

class ServerFailure extends AuthFailure {
  const ServerFailure(super.message);
}

class NetworkFailure extends AuthFailure {
  const NetworkFailure(super.message);
}

class AuthenticationFailure extends AuthFailure {
  const AuthenticationFailure(super.message);
}

class ValidationFailure extends AuthFailure {
  const ValidationFailure(super.message);
}

class CacheFailure extends AuthFailure {
  const CacheFailure(super.message);
}

class UnknownFailure extends AuthFailure {
  const UnknownFailure(super.message);
}