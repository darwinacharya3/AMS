// lib/src/features/extratech_oval/membership/di/membership_dependencies.dart
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import '../data/datasources/membership_remote_datasource.dart';
import '../data/datasources/membership_local_datasource.dart';
import '../data/repositories/membership_repository_impl.dart';
import '../domain/repositories/membership_repository.dart';
import '../domain/usecases/get_membership_details.dart';
import '../domain/usecases/download_membership_card.dart';
import '../domain/usecases/refresh_membership_data.dart';
import 'package:ems/src/features/extratech_oval/membership/presentation/bloc/membership_card/membershipcard_bloc.dart';

/// Reference to the global GetIt instance
final getIt = GetIt.instance;

/// Sets up all membership-related dependencies
void setupMembershipDependencies() {
  // =============================================================================
  // DATA SOURCES
  // =============================================================================
  
  if (!getIt.isRegistered<MembershipRemoteDataSource>()) {
    getIt.registerLazySingleton<MembershipRemoteDataSource>(
      () => MembershipRemoteDataSourceImpl(
        client: getIt<http.Client>(),
      ),
    );
  }

  if (!getIt.isRegistered<MembershipLocalDataSource>()) {
    getIt.registerLazySingleton<MembershipLocalDataSource>(
      () => MembershipLocalDataSourceImpl(),
    );
  }

  // =============================================================================
  // REPOSITORY
  // =============================================================================
  
  if (!getIt.isRegistered<MembershipRepository>()) {
    getIt.registerLazySingleton<MembershipRepository>(
      () => MembershipRepositoryImpl(
        remoteDataSource: getIt<MembershipRemoteDataSource>(),
        localDataSource: getIt<MembershipLocalDataSource>(),
      ),
    );
  }

  // =============================================================================
  // USE CASES
  // =============================================================================
  
  if (!getIt.isRegistered<GetMembershipDetails>()) {
    getIt.registerLazySingleton<GetMembershipDetails>(
      () => GetMembershipDetails(getIt<MembershipRepository>()),
    );
  }

  if (!getIt.isRegistered<DownloadMembershipCard>()) {
    getIt.registerLazySingleton<DownloadMembershipCard>(
      () => DownloadMembershipCard(getIt<MembershipRepository>()),
    );
  }

  if (!getIt.isRegistered<RefreshMembershipData>()) {
    getIt.registerLazySingleton<RefreshMembershipData>(
      () => RefreshMembershipData(getIt<MembershipRepository>()),
    );
  }

  // =============================================================================
  // BLOC
  // =============================================================================
  
  if (!getIt.isRegistered<MembershipBloc>()) {
    getIt.registerFactory<MembershipBloc>(
      () => MembershipBloc(
        getMembershipDetails: getIt<GetMembershipDetails>(),
        downloadMembershipCard: getIt<DownloadMembershipCard>(),
        refreshMembershipData: getIt<RefreshMembershipData>(),
        repository: getIt<MembershipRepository>(),
      ),
    );
  }
  
  // Log successful registration
  print('✅ Membership dependencies registered successfully');
}