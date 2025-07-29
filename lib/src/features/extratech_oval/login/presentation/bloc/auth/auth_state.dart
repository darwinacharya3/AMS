// lib/src/features/extratech_oval/login/presentation/bloc/auth/auth_state.dart

import 'package:equatable/equatable.dart';
import '../../../domain/entities/user_entity.dart';
import '../../../domain/entities/login_credentials_entity.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthAuthenticated extends AuthState {
  final UserEntity user;

  const AuthAuthenticated({required this.user});

  @override
  List<Object> get props => [user];
}

class AuthUnauthenticated extends AuthState {
  final LoginCredentialsEntity? savedCredentials;

  const AuthUnauthenticated({this.savedCredentials});

  @override
  List<Object?> get props => [savedCredentials];
}

class AuthError extends AuthState {
  final String message;

  const AuthError({required this.message});

  @override
  List<Object> get props => [message];
}

class AuthPasswordChangeSuccess extends AuthState {
  const AuthPasswordChangeSuccess();
}

class AuthPasswordChangeLoading extends AuthState {
  const AuthPasswordChangeLoading();
}