import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import '../../../domain/entities/login_credentials_entity.dart';
import '../../../domain/usecases/login_usecase.dart';
import '../../../domain/usecases/logout_usecase.dart';
import '../../../domain/usecases/check_auth_status_usecase.dart';
import '../../../domain/usecases/change_password_usecase.dart';
import '../../../domain/repositories/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase loginUseCase;
  final LogoutUseCase logoutUseCase;
  final CheckAuthStatusUseCase checkAuthStatusUseCase;
  final ChangePasswordUseCase changePasswordUseCase;
  final AuthRepository authRepository;

  AuthBloc({
    required this.loginUseCase,
    required this.logoutUseCase,
    required this.checkAuthStatusUseCase,
    required this.changePasswordUseCase,
    required this.authRepository,
  }) : super(const AuthInitial()) {
    on<AuthCheckRequested>(_onAuthCheckRequested);
    on<AuthLoginRequested>(_onAuthLoginRequested);
    on<AuthLogoutRequested>(_onAuthLogoutRequested);
    on<AuthLoadSavedCredentials>(_onAuthLoadSavedCredentials);
    on<AuthChangePasswordRequested>(_onAuthChangePasswordRequested);
    on<AuthClearError>(_onAuthClearError);
  }

  Future<void> _onAuthCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (!emit.isDone) {
      emit(const AuthLoading());
    }
    
    try {
      final result = await checkAuthStatusUseCase();
      
      if (!emit.isDone) {
        result.fold(
          (failure) {
            debugPrint('Auth check failed: ${failure.message}');
            // Load saved credentials after auth check fails
            _loadSavedCredentialsSync(emit);
          },
          (isAuthenticated) {
            if (isAuthenticated) {
              // For now, create a basic user entity since we need user data
              // In a real app, you might want to fetch user details here
              _loadSavedCredentialsSync(emit);
            } else {
              _loadSavedCredentialsSync(emit);
            }
          },
        );
      }
    } catch (e) {
      debugPrint('Error in auth check: $e');
      if (!emit.isDone) {
        emit(const AuthUnauthenticated());
      }
    }
  }

  Future<void> _onAuthLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (!emit.isDone) {
      emit(const AuthLoading());
    }
    
    try {
      final credentials = LoginCredentialsEntity(
        email: event.email,
        password: event.password,
        rememberMe: event.rememberMe,
      );
      
      final result = await loginUseCase(credentials);
      
      if (!emit.isDone) {
        result.fold(
          (failure) {
            debugPrint('Login failed: ${failure.message}');
            emit(AuthError(message: failure.message));
          },
          (user) {
            debugPrint('Login successful: ${user.email}');
            emit(AuthAuthenticated(user: user));
          },
        );
      }
    } catch (e) {
      debugPrint('Error in login request: $e');
      if (!emit.isDone) {
        emit(const AuthError(message: 'An unexpected error occurred'));
      }
    }
  }

  Future<void> _onAuthLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (!emit.isDone) {
      emit(const AuthLoading());
    }
    
    try {
      final result = await logoutUseCase();
      
      if (!emit.isDone) {
        result.fold(
          (failure) {
            debugPrint('Logout failed: ${failure.message}');
            emit(AuthError(message: failure.message));
          },
          (_) {
            debugPrint('Logout successful');
            emit(const AuthUnauthenticated());
          },
        );
      }
    } catch (e) {
      debugPrint('Error in logout request: $e');
      if (!emit.isDone) {
        emit(const AuthError(message: 'Logout failed'));
      }
    }
  }

  Future<void> _onAuthLoadSavedCredentials(
    AuthLoadSavedCredentials event,
    Emitter<AuthState> emit,
  ) async {
    _loadSavedCredentialsSync(emit);
  }

  Future<void> _onAuthChangePasswordRequested(
    AuthChangePasswordRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (!emit.isDone) {
      emit(const AuthPasswordChangeLoading());
    }
    
    try {
      final result = await changePasswordUseCase(
        currentPassword: event.currentPassword,
        newPassword: event.newPassword,
        confirmPassword: event.confirmPassword,
      );
      
      if (!emit.isDone) {
        result.fold(
          (failure) {
            debugPrint('Password change failed: ${failure.message}');
            emit(AuthError(message: failure.message));
          },
          (_) {
            debugPrint('Password changed successfully');
            emit(const AuthPasswordChangeSuccess());
          },
        );
      }
    } catch (e) {
      debugPrint('Error in password change: $e');
      if (!emit.isDone) {
        emit(const AuthError(message: 'Password change failed'));
      }
    }
  }

  void _onAuthClearError(
    AuthClearError event,
    Emitter<AuthState> emit,
  ) {
    // Return to unauthenticated state with saved credentials if available
    _loadSavedCredentialsSync(emit);
  }

  // Synchronous version to avoid async issues with emit
  void _loadSavedCredentialsSync(Emitter<AuthState> emit) {
    if (!emit.isDone) {
      // Use a simple approach - just emit unauthenticated for now
      // The credentials will be loaded by the UI when needed
      emit(const AuthUnauthenticated());
      
      // Load credentials asynchronously and emit again if needed
      _loadSavedCredentialsAsync(emit);
    }
  }

  // Async version that safely checks emit.isDone
  Future<void> _loadSavedCredentialsAsync(Emitter<AuthState> emit) async {
    try {
      final result = await authRepository.getSavedCredentials();
      
      if (!emit.isDone) {
        result.fold(
          (failure) {
            debugPrint('Failed to load saved credentials: ${failure.message}');
            // Don't emit here since we already emitted unauthenticated
          },
          (credentials) {
            if (credentials != null) {
              emit(AuthUnauthenticated(savedCredentials: credentials));
            }
          },
        );
      }
    } catch (e) {
      debugPrint('Error loading saved credentials: $e');
      // Don't emit here to avoid the error
    }
  }
}