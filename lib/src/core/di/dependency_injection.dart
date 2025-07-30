// lib/src/core/di/dependency_injection.dart
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import '../../features/onboarding/data/datasources/events_remote_datasource.dart';
import '../../features/onboarding/data/repositories/events_repository_impl.dart';
import '../../features/onboarding/domain/repositories/events_repository.dart';
import '../../features/onboarding/presentation/bloc/welcome_bloc.dart';
import '../../features/extratech_oval/login/di/login_dependencies.dart';
import '../../features/extratech_oval/membership/di/membership_dependencies.dart';
import '../../features/extratech_oval/membership/presentation/bloc/membership_card/membershipcard_bloc.dart';

/// Global service locator instance
final getIt = GetIt.instance;

/// Sets up all dependency injection for the application
Future<void> setupDependencyInjection() async {
  print('🚀 Starting dependency injection setup...');
  
  // =============================================================================
  // EXTERNAL DEPENDENCIES
  // =============================================================================
  
  /// HTTP client for making API requests
  if (!getIt.isRegistered<http.Client>()) {
    getIt.registerLazySingleton<http.Client>(() => http.Client());
    print('✅ HTTP Client registered');
  }
  
  // =============================================================================
  // API CONFIGURATION
  // =============================================================================
  
  const String apiBaseUrl = 'https://extratech.extratechweb.com/api';
  print('🌐 API Base URL: $apiBaseUrl');
  
  // =============================================================================
  // DATA SOURCES
  // =============================================================================
  
  if (!getIt.isRegistered<EventsRemoteDataSource>()) {
    getIt.registerLazySingleton<EventsRemoteDataSource>(
      () => EventsRemoteDataSourceImpl(
        client: getIt<http.Client>(),
        baseUrl: apiBaseUrl,
      ),
    );
    print('✅ Events Remote DataSource registered');
  }
  
  // =============================================================================
  // REPOSITORIES
  // =============================================================================
  
  if (!getIt.isRegistered<EventsRepository>()) {
    getIt.registerLazySingleton<EventsRepository>(
      () => EventsRepositoryImpl(
        remoteDataSource: getIt<EventsRemoteDataSource>(),
      ),
    );
    print('✅ Events Repository registered');
  }
  
  // =============================================================================
  // BLOCS
  // =============================================================================
  
  if (!getIt.isRegistered<WelcomeBloc>()) {
    getIt.registerFactory<WelcomeBloc>(
      () => WelcomeBloc(
        eventsRepository: getIt<EventsRepository>(),
      ),
    );
    print('✅ Welcome BLoC registered');
  }
  
  // =============================================================================
  // FEATURE DEPENDENCIES
  // =============================================================================
  
  try {
    /// Initialize login-related dependencies
    initLoginDependencies();
    print('✅ Login dependencies initialized');
  } catch (e) {
    print('⚠️  Login dependencies initialization failed: $e');
  }
  
  try {
    /// Initialize membership-related dependencies
    setupMembershipDependencies();
    print('✅ Membership dependencies initialized');
  } catch (e) {
    print('❌ Membership dependencies initialization failed: $e');
    rethrow;
  }
  
  // =============================================================================
  // FINAL VERIFICATION
  // =============================================================================
  
  checkDependencies();
  print('🎉 Dependency injection setup completed successfully!');
}

/// Cleanup method to reset all dependencies
Future<void> resetDependencies() async {
  print('🧹 Resetting all dependencies...');
  await getIt.reset();
  print('✅ Dependencies reset completed');
}

/// Method to check if dependencies are registered
void checkDependencies() {
  print('');
  print('=== DEPENDENCY INJECTION STATUS ===');
  print('HTTP Client registered: ${getIt.isRegistered<http.Client>()}');
  print('Events DataSource registered: ${getIt.isRegistered<EventsRemoteDataSource>()}');
  print('Events Repository registered: ${getIt.isRegistered<EventsRepository>()}');
  print('Welcome BLoC registered: ${getIt.isRegistered<WelcomeBloc>()}');
  print('Membership BLoC registered: ${getIt.isRegistered<MembershipBloc>()}');
  print('===================================');
  print('');
}

/// Verify critical dependencies are available
bool verifyCriticalDependencies() {
  final criticalDependencies = [
    getIt.isRegistered<http.Client>(),
    getIt.isRegistered<MembershipBloc>(),
  ];
  
  return criticalDependencies.every((registered) => registered);
}