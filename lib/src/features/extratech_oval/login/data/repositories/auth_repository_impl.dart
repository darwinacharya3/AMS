// lib/src/features/extratech_oval/login/data/repositories/auth_repository_impl.dart

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/entities/login_credentials_entity.dart';
import '../../domain/failures/auth_failures.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/login_request_model.dart';
import 'package:ems/src/core/services/secure_storage_service.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;

  AuthRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<AuthFailure, UserEntity>> login(LoginCredentialsEntity credentials) async {
    try {
      // Create request model
      final requestModel = LoginRequestModel.fromEntity(credentials);
      
      // Call remote data source
      final response = await remoteDataSource.login(requestModel);
      
      // Extract token
      if (response.token.isEmpty) {
        return const Left(ServerFailure('Invalid response from server'));
      }

      // Save token
      await SecureStorageService.saveToken(response.token);
      
      // Process user data from membershipCard
      UserEntity user;
      if (response.user != null) {
        user = response.user!.toEntity();
        
        // Save user details to secure storage
        await _saveUserDetails(response.user!, credentials);
        
        debugPrint('User data saved successfully');
      } else {
        // Fallback user creation
        user = UserEntity(
          email: credentials.email,
          token: response.token,
        );
        await SecureStorageService.saveUserEmail(credentials.email);
      }

      // Handle "Remember Me"
      if (credentials.rememberMe) {
        await SecureStorageService.saveUserPassword(credentials.password);
      } else {
        await SecureStorageService.removeUserPassword();
      }

      // Print all stored values for debugging
      await SecureStorageService.debugPrintAllStoredValues();

      return Right(user);
    } on AuthFailure catch (e) {
      return Left(e);
    } catch (e) {
      debugPrint('Repository Error: $e');
      return Left(UnknownFailure('An unexpected error occurred: $e'));
    }
  }

  @override
  Future<Either<AuthFailure, Unit>> logout() async {
    try {
      await SecureStorageService.clearCredentials();
      return const Right(unit);
    } catch (e) {
      return Left(CacheFailure('Failed to clear credentials: $e'));
    }
  }

  @override
  Future<Either<AuthFailure, bool>> isAuthenticated() async {
    try {
      final token = await SecureStorageService.getToken();
      return Right(token != null);
    } catch (e) {
      return Left(CacheFailure('Failed to check authentication status: $e'));
    }
  }

  @override
  Future<Either<AuthFailure, LoginCredentialsEntity?>> getSavedCredentials() async {
    try {
      final email = await SecureStorageService.getUserEmail();
      final password = await SecureStorageService.getUserPassword();
      
      if (email != null && password != null) {
        return Right(LoginCredentialsEntity(
          email: email,
          password: password,
          rememberMe: true,
        ));
      }
      
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Failed to get saved credentials: $e'));
    }
  }

  @override
  Future<Either<AuthFailure, Unit>> saveCredentials(LoginCredentialsEntity credentials) async {
    try {
      await SecureStorageService.saveUserCredentials(
        credentials.email,
        credentials.password,
      );
      return const Right(unit);
    } catch (e) {
      return Left(CacheFailure('Failed to save credentials: $e'));
    }
  }

  @override
  Future<Either<AuthFailure, Unit>> clearCredentials() async {
    try {
      await SecureStorageService.clearCredentials();
      return const Right(unit);
    } catch (e) {
      return Left(CacheFailure('Failed to clear credentials: $e'));
    }
  }

  @override
  Future<Either<AuthFailure, Unit>> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    try {
      await remoteDataSource.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      );
      return const Right(unit);
    } on AuthFailure catch (e) {
      return Left(e);
    } catch (e) {
      return Left(UnknownFailure('An unexpected error occurred: $e'));
    }
  }

  // Private helper method to save user details
  Future<void> _saveUserDetails(dynamic userModel, LoginCredentialsEntity credentials) async {
    final userId = userModel.userId;
    final email = userModel.email ?? credentials.email;
    final firstName = userModel.firstName;
    final lastName = userModel.lastName;
    final displayName = userModel.displayName;
    final photoUrl = userModel.photoUrl;

    // Save user ID
    if (userId != null) {
      await SecureStorageService.saveUserId(userId.toString());
    }

    // Save email
    await SecureStorageService.saveUserEmail(email);

    // Save names with debug output
    if (firstName != null) {
      debugPrint('Saving first_name: "$firstName"');
      await SecureStorageService.saveUserFirstName(firstName.toString());
    }

    if (lastName != null) {
      debugPrint('Saving last_name: "$lastName"');
      await SecureStorageService.saveUserLastName(lastName.toString());
    }

    // Save display name
    if (displayName != null) {
      debugPrint('Saving display_name: "$displayName"');
      await SecureStorageService.saveDisplayName(displayName.toString());
    }

    // Save profile image URL
    if (photoUrl != null) {
      debugPrint('Saving profile_image_url: "$photoUrl"');
      await SecureStorageService.saveProfileImageUrl(photoUrl.toString());
    }
  }
}