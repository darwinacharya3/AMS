// lib/src/features/extratech_oval/login/di/login_dependencies.dart

import 'package:http/http.dart' as http;
// Import the global getIt from your main dependency injection file
import 'package:ems/src/core/di/dependency_injection.dart';
// Data layer
import '../data/datasources/auth_remote_datasource.dart';
import '../data/repositories/auth_repository_impl.dart';

// Domain layer
import '../domain/repositories/auth_repository.dart';
import '../domain/usecases/login_usecase.dart';
import '../domain/usecases/logout_usecase.dart';
import '../domain/usecases/check_auth_status_usecase.dart';
import '../domain/usecases/change_password_usecase.dart';

// Presentation layer
import '../presentation/bloc/auth/auth_bloc.dart';

void initLoginDependencies() {
  // Use the existing http.Client if already registered, otherwise register it
  if (!getIt.isRegistered<http.Client>()) {
    getIt.registerLazySingleton<http.Client>(() => http.Client());
  }

  // Data sources
  getIt.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(client: getIt<http.Client>()),
  );

  // Repositories
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: getIt<AuthRemoteDataSource>()),
  );

  // Use cases
  getIt.registerLazySingleton<LoginUseCase>(
    () => LoginUseCase(getIt<AuthRepository>()),
  );
  getIt.registerLazySingleton<LogoutUseCase>(
    () => LogoutUseCase(getIt<AuthRepository>()),
  );
  getIt.registerLazySingleton<CheckAuthStatusUseCase>(
    () => CheckAuthStatusUseCase(getIt<AuthRepository>()),
  );
  getIt.registerLazySingleton<ChangePasswordUseCase>(
    () => ChangePasswordUseCase(getIt<AuthRepository>()),
  );

  // BLoC
  getIt.registerFactory<AuthBloc>(
    () => AuthBloc(
      loginUseCase: getIt<LoginUseCase>(),
      logoutUseCase: getIt<LogoutUseCase>(),
      checkAuthStatusUseCase: getIt<CheckAuthStatusUseCase>(),
      changePasswordUseCase: getIt<ChangePasswordUseCase>(),
      authRepository: getIt<AuthRepository>(),
    ),
  );
}

void resetLoginDependencies() {
  if (getIt.isRegistered<AuthBloc>()) getIt.unregister<AuthBloc>();
  if (getIt.isRegistered<ChangePasswordUseCase>()) getIt.unregister<ChangePasswordUseCase>();
  if (getIt.isRegistered<CheckAuthStatusUseCase>()) getIt.unregister<CheckAuthStatusUseCase>();
  if (getIt.isRegistered<LogoutUseCase>()) getIt.unregister<LogoutUseCase>();
  if (getIt.isRegistered<LoginUseCase>()) getIt.unregister<LoginUseCase>();
  if (getIt.isRegistered<AuthRepository>()) getIt.unregister<AuthRepository>();
  if (getIt.isRegistered<AuthRemoteDataSource>()) getIt.unregister<AuthRemoteDataSource>();
}
