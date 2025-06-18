import 'dart:convert';
// import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AuthService {
  static const String _baseUrl = 'https://extratech.extratechweb.com/api';

  // Login method for general users
  static Future<Map<String, dynamic>> login(String email, String password) async {
    final url = Uri.parse('$_baseUrl/auth/general/login');
    
    try {
      // debugPrint('Attempting login for email: $email');
      
      final response = await http.post(
        url,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      // // Print the raw response for debugging
      // debugPrint('Login API Response Status: ${response.statusCode}');
      // debugPrint('Login API Response Body: ${response.body}');

      // Parse the JSON response
      final responseData = jsonDecode(response.body);
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return responseData;
      } else {
        // If server returns an error response
        final errorMessage = responseData['message'] ?? 'Login failed';
        throw Exception(errorMessage);
      }
    } catch (e) {
      // debugPrint('Login Error: $e');
      rethrow; // Rethrow to let the UI handle it
    }
  }
}


