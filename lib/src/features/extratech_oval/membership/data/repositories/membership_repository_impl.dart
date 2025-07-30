// lib/src/features/extratech_oval/membership/data/repositories/membership_repository_impl.dart
import 'package:dartz/dartz.dart';
import '../../domain/entities/membership_entity.dart';
import '../../domain/entities/membership_type_entity.dart';
import '../../domain/repositories/membership_repository.dart';
import 'package:ems/src/core/errors/failures.dart';
import '../datasources/membership_remote_datasource.dart';
import '../datasources/membership_local_datasource.dart';

class MembershipRepositoryImpl implements MembershipRepository {
  final MembershipRemoteDataSource remoteDataSource;
  final MembershipLocalDataSource localDataSource;

  MembershipRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, MembershipEntity>> getMembershipDetails() async {
    print('🏛️ Repository: Getting membership details...');
    
    try {
      // Always try remote first for fresh data
      print('📡 Attempting to fetch fresh data from remote...');
      final remoteMembership = await remoteDataSource.getMembershipDetails();
      
      // Cache the fresh data
      await localDataSource.cacheMembershipDetails(remoteMembership);
      print('✅ Fresh membership data fetched and cached');
      
      return Right(remoteMembership);
    } catch (e) {
      print('❌ Remote fetch failed: $e');
      
      // If remote fails, try to return cached data as fallback
      try {
        print('💾 Trying to get cached data as fallback...');
        final cachedMembership = await localDataSource.getCachedMembershipDetails();
        
        if (cachedMembership != null) {
          print('✅ Using cached membership data');
          return Right(cachedMembership);
        } else {
          print('❌ No cached data available');
        }
      } catch (cacheError) {
        print('❌ Cache access failed: $cacheError');
      }
      
      // Return appropriate failure based on error type
      return Left(_mapExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, List<MembershipTypeEntity>>> getMembershipTypes() async {
    print('🏛️ Repository: Getting membership types...');
    
    try {
      // Try cached data first for membership types (they change less frequently)
      final cachedTypes = await localDataSource.getCachedMembershipTypes();
      if (cachedTypes != null && cachedTypes.isNotEmpty) {
        print('✅ Using cached membership types');
        
        // Fetch fresh data in background
        _fetchMembershipTypesInBackground();
        
        return Right(cachedTypes);
      }

      // No cached data, fetch from remote
      final remoteTypes = await remoteDataSource.getMembershipTypes();
      await localDataSource.cacheMembershipTypes(remoteTypes);
      
      return Right(remoteTypes.cast<MembershipTypeEntity>());
    } catch (e) {
      print('❌ Error getting membership types: $e');
      
      // Try to return cached data as fallback
      try {
        final cachedTypes = await localDataSource.getCachedMembershipTypes();
        if (cachedTypes != null) {
          return Right(cachedTypes);
        }
      } catch (cacheError) {
        print('❌ Cache fallback failed: $cacheError');
      }
      
      // Return empty list instead of failure for membership types
      // as they're not critical for the core functionality
      return const Right([]);
    }
  }

  @override
  Future<Either<Failure, String>> getSignatureImageUrl() async {
    print('🏛️ Repository: Getting signature image URL...');
    
    try {
      // Try cached signature first
      final cachedUrl = await localDataSource.getCachedSignatureUrl();
      if (cachedUrl != null && cachedUrl.isNotEmpty) {
        print('✅ Using cached signature URL');
        
        // Fetch fresh signature in background
        _fetchSignatureInBackground();
        
        return Right(cachedUrl);
      }

      // No cached data, fetch from remote
      final remoteUrl = await remoteDataSource.getSignatureImageUrl();
      await localDataSource.cacheSignatureUrl(remoteUrl);
      
      return Right(remoteUrl);
    } catch (e) {
      print('❌ Error getting signature URL: $e');
      
      // Try cached data as fallback
      try {
        final cachedUrl = await localDataSource.getCachedSignatureUrl();
        if (cachedUrl != null) {
          return Right(cachedUrl);
        }
      } catch (cacheError) {
        print('❌ Signature cache fallback failed: $cacheError');
      }
      
      // Signature is optional, so return failure but don't crash the app
      return Left(_mapExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, String>> downloadMembershipCard(MembershipEntity membership) async {
    print('🏛️ Repository: Downloading membership card...');
    
    try {
      // Simulate download process (implement actual download logic here)
      await Future.delayed(const Duration(seconds: 2));
      
      if (!membership.hasActiveCard) {
        return const Left(ServerFailure('Cannot download: Membership card is not yet approved'));
      }
      
      // Implement actual download logic here
      // For now, return success message
      return const Right('Membership card downloaded successfully');
    } catch (e) {
      print('❌ Error downloading membership card: $e');
      return Left(_mapExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, MembershipEntity>> refreshMembershipData() async {
    print('🏛️ Repository: Refreshing membership data...');
    
    try {
      // Force fetch from remote
      final remoteMembership = await remoteDataSource.getMembershipDetails();
      
      // Update cache with fresh data
      await localDataSource.cacheMembershipDetails(remoteMembership);
      
      print('✅ Membership data refreshed successfully');
      return Right(remoteMembership);
    } catch (e) {
      print('❌ Error refreshing membership data: $e');
      return Left(_mapExceptionToFailure(e));
    }
  }

  // Helper method to map exceptions to appropriate failure types
  Failure _mapExceptionToFailure(dynamic exception) {
    final errorMessage = exception.toString();
    
    if (errorMessage.contains('No internet connection') || 
        errorMessage.contains('Network error') ||
        errorMessage.contains('SocketException')) {
      return const NetworkFailure();
    } else if (errorMessage.contains('Authentication') || 
               errorMessage.contains('401') ||
               errorMessage.contains('403')) {
      return const UnauthorizedFailure();
    } else if (errorMessage.contains('timeout') ||
               errorMessage.contains('Server error') ||
               errorMessage.contains('500')) {
      return ServerFailure('Server is temporarily unavailable. Please try again.');
    } else {
      return ServerFailure(errorMessage);
    }
  }

  // Helper method to fetch membership types in background
  void _fetchMembershipTypesInBackground() {
    Future.microtask(() async {
      try {
        final remoteTypes = await remoteDataSource.getMembershipTypes();
        await localDataSource.cacheMembershipTypes(remoteTypes);
        print('🔄 Background fetch: Membership types updated');
      } catch (e) {
        print('⚠️ Background fetch failed for membership types: $e');
      }
    });
  }

  // Helper method to fetch signature in background
  void _fetchSignatureInBackground() {
    Future.microtask(() async {
      try {
        final remoteUrl = await remoteDataSource.getSignatureImageUrl();
        await localDataSource.cacheSignatureUrl(remoteUrl);
        print('🔄 Background fetch: Signature URL updated');
      } catch (e) {
        print('⚠️ Background fetch failed for signature: $e');
      }
    });
  }
}













// // data/repositories/membership_repository_impl.dart
// import 'package:dartz/dartz.dart';
// import '../../domain/entities/membership_entity.dart';
// import '../../domain/entities/membership_type_entity.dart';
// import '../../domain/repositories/membership_repository.dart';
// import 'package:ems/src/core/errors/failures.dart';
// import '../datasources/membership_remote_datasource.dart';
// import '../datasources/membership_local_datasource.dart';
// import '../models/membership_model.dart';

// class MembershipRepositoryImpl implements MembershipRepository {
//   final MembershipRemoteDataSource remoteDataSource;
//   final MembershipLocalDataSource localDataSource;

//   MembershipRepositoryImpl({
//     required this.remoteDataSource,
//     required this.localDataSource,
//   });

//   @override
//   Future<Either<Failure, MembershipEntity>> getMembershipDetails() async {
//     try {
//       // Try to get cached data first
//       final cachedMembership = await localDataSource.getCachedMembershipDetails();
//       if (cachedMembership != null) {
//         // Return cached data and fetch fresh data in background
//         _fetchFreshDataInBackground();
//         return Right(cachedMembership);
//       }

//       // No cached data, fetch from remote
//       final remoteMembership = await remoteDataSource.getMembershipDetails();
//       await localDataSource.cacheMembershipDetails(remoteMembership);
//       return Right(remoteMembership);
//     } catch (e) {
//       // If remote fails, try to return cached data as fallback
//       final cachedMembership = await localDataSource.getCachedMembershipDetails();
//       if (cachedMembership != null) {
//         return Right(cachedMembership);
//       }
      
//       return Left(ServerFailure(e.toString()));
//     }
//   }

//   @override
//   Future<Either<Failure, List<MembershipTypeEntity>>> getMembershipTypes() async {
//     try {
//       final cachedTypes = await localDataSource.getCachedMembershipTypes();
//       if (cachedTypes != null) {
//         return Right(cachedTypes);
//       }

//       final remoteTypes = await remoteDataSource.getMembershipTypes();
//       await localDataSource.cacheMembershipTypes(remoteTypes);
//       return Right(remoteTypes);
//     } catch (e) {
//       return Left(ServerFailure(e.toString()));
//     }
//   }

//   @override
//   Future<Either<Failure, String>> getSignatureImageUrl() async {
//     try {
//       final cachedUrl = await localDataSource.getCachedSignatureUrl();
//       if (cachedUrl != null) {
//         return Right(cachedUrl);
//       }

//       final remoteUrl = await remoteDataSource.getSignatureImageUrl();
//       await localDataSource.cacheSignatureUrl(remoteUrl);
//       return Right(remoteUrl);
//     } catch (e) {
//       return Left(ServerFailure(e.toString()));
//     }
//   }

//   @override
//   Future<Either<Failure, String>> downloadMembershipCard(MembershipEntity membership) async {
//     try {
//       // Implementation for downloading membership card
//       // This would use your existing download logic
//       return Right('Download completed successfully');
//     } catch (e) {
//       return Left(ServerFailure(e.toString()));
//     }
//   }

//   @override
//   Future<Either<Failure, MembershipEntity>> refreshMembershipData() async {
//     try {
//       final remoteMembership = await remoteDataSource.getMembershipDetails();
//       await localDataSource.cacheMembershipDetails(remoteMembership as MembershipModel);
//       return Right(remoteMembership);
//     } catch (e) {
//       return Left(ServerFailure(e.toString()));
//     }
//   }

//   // Helper method to fetch fresh data in background
//   void _fetchFreshDataInBackground() {
//     Future.microtask(() async {
//       try {
//         final remoteMembership = await remoteDataSource.getMembershipDetails();
//         await localDataSource.cacheMembershipDetails(remoteMembership);
//       } catch (e) {
//         // Silent error - background refresh is non-critical
//       }
//     });
//   }
// }