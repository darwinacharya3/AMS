// File: lib/src/core/di/dependency_injection.dart

import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import '../../features/onboarding/data/datasources/events_remote_datasource.dart';
import '../../features/onboarding/data/repositories/events_repository_impl.dart';
import '../../features/onboarding/domain/repositories/events_repository.dart';
import '../../features/onboarding/presentation/bloc/welcome_bloc.dart';
import '../../features/extratech_oval/login/di/login_dependencies.dart';
// Add this import for membership
import '../../features/extratech_oval/membership/presentation/bloc/membership_bloc.dart';

/// Global service locator instance
final getIt = GetIt.instance;

/// Sets up all dependency injection for the application
/// This method should be called in main() before running the app
Future<void> setupDependencyInjection() async {
  // =============================================================================
  // EXTERNAL DEPENDENCIES
  // =============================================================================
  
  /// HTTP client for making API requests
  /// Using singleton pattern since HTTP client should be reused
  getIt.registerLazySingleton<http.Client>(() => http.Client());
  
  // =============================================================================
  // API CONFIGURATION
  // =============================================================================
  
  /// Base URL for the API
  
  /// For development: Use your local server URL (e.g., 'http://localhost:8000')
  /// For staging: Use your staging server URL
  /// For production: Use your production server URL
  const String apiBaseUrl = 'https://extratech.extratechweb.com/api';
  
  // You can also use different URLs based on build mode:
  // const String apiBaseUrl = kDebugMode 
  //     ? 'http://localhost:8000'  // Development
  //     : 'https://api.extratech.com';  // Production
  
  // =============================================================================
  // DATA SOURCES
  // =============================================================================
  
  /// Remote data source for events
  /// This handles all API communication for events
  /// Currently returns dummy data but ready for real API integration
  getIt.registerLazySingleton<EventsRemoteDataSource>(
    () => EventsRemoteDataSourceImpl(
      client: getIt<http.Client>(),
      baseUrl: apiBaseUrl,
    ),
  );
  
  // Alternative: Use mock data source for faster development
  // Uncomment this and comment the above if you want instant responses during development
  /*
  getIt.registerLazySingleton<EventsRemoteDataSource>(
    () => EventsRemoteDataSourceMock(),
  );
  */
  
  // =============================================================================
  // REPOSITORIES
  // =============================================================================
  
  /// Events repository implementation
  /// This implements the domain layer interface and uses the data source
  getIt.registerLazySingleton<EventsRepository>(
    () => EventsRepositoryImpl(
      remoteDataSource: getIt<EventsRemoteDataSource>(),
    ),
  );
  
  // =============================================================================
  // BLOCS
  // =============================================================================
  
  /// Welcome screen BLoC
  /// Using factory pattern since BLoCs should be created fresh for each use
  /// This manages welcome screen state including events and carousel
  getIt.registerFactory<WelcomeBloc>(
    () => WelcomeBloc(
      eventsRepository: getIt<EventsRepository>(),
    ),
  );
  
  /// Membership BLoC
  /// Using factory pattern since BLoCs should be created fresh for each use
  /// This manages membership form state and submission
  getIt.registerFactory<MembershipBloc>(
    () => MembershipBloc(),
  );
  
  // =============================================================================
  // FEATURE DEPENDENCIES
  // =============================================================================
  
  /// Initialize login-related dependencies
  initLoginDependencies();
  
  // =============================================================================
  // FUTURE DEPENDENCIES
  // =============================================================================
  
  // TODO: Add these when you implement them:
  
  // Local database for caching
  // getIt.registerLazySingleton<Database>(() => ...);
  
  // Local data sources for caching
  // getIt.registerLazySingleton<EventsLocalDataSource>(() => ...);
  
  // Authentication service
  // getIt.registerLazySingleton<AuthService>(() => ...);
  
  // Notification service
  // getIt.registerLazySingleton<NotificationService>(() => ...);
  
  // Analytics service
  // getIt.registerLazySingleton<AnalyticsService>(() => ...);
}

/// Cleanup method to reset all dependencies
/// Useful for testing or when you need to reset the app state
Future<void> resetDependencies() async {
  await getIt.reset();
}

/// Method to check if dependencies are registered
/// Useful for debugging dependency issues
void checkDependencies() {
  print('=== DEPENDENCY INJECTION STATUS ===');
  print('HTTP Client registered: ${getIt.isRegistered<http.Client>()}');
  print('Events DataSource registered: ${getIt.isRegistered<EventsRemoteDataSource>()}');
  print('Events Repository registered: ${getIt.isRegistered<EventsRepository>()}');
  print('Welcome BLoC registered: ${getIt.isRegistered<WelcomeBloc>()}');
  print('Membership BLoC registered: ${getIt.isRegistered<MembershipBloc>()}');
  print('===================================');
}





















// import 'package:get_it/get_it.dart';
// import 'package:http/http.dart' as http;
// import '../../features/onboarding/data/datasources/events_remote_datasource.dart';
// import '../../features/onboarding/data/repositories/events_repository_impl.dart';
// import '../../features/onboarding/domain/repositories/events_repository.dart';
// import '../../features/onboarding/presentation/bloc/welcome_bloc.dart';

// final getIt = GetIt.instance;

// Future<void> setupDependencyInjection() async {
//   // External dependencies
//   getIt.registerLazySingleton<http.Client>(() => http.Client());
  
//   // Data sources
//   getIt.registerLazySingleton<EventsRemoteDataSource>(
//     () => EventsRemoteDataSourceImpl(
//       client: getIt(),
//       baseUrl: 'https://your-api-base-url.com', // Replace with your actual API URL
//     ),
//   );
  
//   // Repositories
//   getIt.registerLazySingleton<EventsRepository>(
//     () => EventsRepositoryImpl(
//       remoteDataSource: getIt(),
//     ),
//   );
  
//   // BLoCs
//   getIt.registerFactory<WelcomeBloc>(
//     () => WelcomeBloc(
//       eventsRepository: getIt(),
//     ),
//   );
// }