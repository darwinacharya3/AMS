// lib/src/features/extratech_oval/login/data/datasources/auth_remote_datasource.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import '../models/login_request_model.dart';
import '../models/login_response_model.dart';
import '../../domain/failures/auth_failures.dart';
import 'package:ems/src/core/services/secure_storage_service.dart';

abstract class AuthRemoteDataSource {
  Future<LoginResponseModel> login(LoginRequestModel request);
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  });
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final http.Client client;
  static const String _baseUrl = 'https://extratech.extratechweb.com/api';

  AuthRemoteDataSourceImpl({required this.client});

  @override
  Future<LoginResponseModel> login(LoginRequestModel request) async {
    try {
      debugPrint('Attempting login for email: ${request.email}');
      
      final response = await client.post(
        Uri.parse('$_baseUrl/auth/general/login'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(request.toJson()),
      );

      debugPrint('Login API Response Status: ${response.statusCode}');
      debugPrint('Login API Response Body: ${response.body}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final responseData = jsonDecode(response.body);
        return LoginResponseModel.fromJson(responseData);
      } else {
        final responseData = jsonDecode(response.body);
        final errorMessage = responseData['message'] ?? 'Login failed';
        throw AuthenticationFailure(errorMessage);
      }
    } on AuthenticationFailure {
      rethrow;
    } catch (e) {
      debugPrint('Login Error: $e');
      throw ServerFailure('Network error occurred. Please try again.');
    }
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    try {
      final token = await SecureStorageService.getToken();
      
      if (token == null) {
        throw const AuthenticationFailure('Authentication token not found');
      }
      
      final response = await client.post(
        Uri.parse('$_baseUrl/auth/general/change-password'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'current_password': currentPassword,
          'new_password': newPassword,
          'new_password_confirmation': confirmPassword,
        }),
      );
      
      debugPrint('Change Password API Response Status: ${response.statusCode}');
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return;
      } else {
        final data = json.decode(response.body);
        final message = data['message'] ?? 'Failed to change password';
        throw ServerFailure(message);
      }
    } on AuthFailure {
      rethrow;
    } catch (e) {
      debugPrint('Change Password Error: $e');
      throw ServerFailure('Network error occurred. Please try again.');
    }
  }
}