import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AuthService {
  static const String _baseUrl = 'https://extratech.extratechweb.com/api';

  // Login method for general users
  static Future<Map<String, dynamic>> login(String email, String password) async {
    final url = Uri.parse('$_baseUrl/auth/general/login');
    
    try {
      debugPrint('Attempting login for email: $email');
      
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

      // Print the raw response for debugging
      debugPrint('Login API Response Status: ${response.statusCode}');
      debugPrint('Login API Response Body: ${response.body}');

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
      debugPrint('Login Error: $e');
      rethrow; // Rethrow to let the UI handle it
    }
  }
}













// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;

// class AuthService {
//   static const String _baseUrl = 'https://extratech.extratechweb.com/api';

//   // Login method for general users
//   static Future<Map<String, dynamic>> login(String email, String password) async {
//     final url = Uri.parse('$_baseUrl/auth/general/login');
    
//     try {
//       debugPrint('Attempting login for email: $email');
      
//       final response = await http.post(
//         url,
//         headers: {
//           'Accept': 'application/json',
//           'Content-Type': 'application/json',
//         },
//         body: jsonEncode({
//           'email': email,
//           'password': password,
//         }),
//       );

//       // Print the raw response status for debugging
//       debugPrint('Login API Response Status: ${response.statusCode}');
      
//       // Print full response body without truncation
//       _printLongString('Login API Response Body: ${response.body}');

//       // Parse the JSON response
//       final responseData = jsonDecode(response.body);
      
//       // Print each key-value pair for better readability
//       debugPrint('===== PARSED RESPONSE DATA =====');
//       responseData.forEach((key, value) {
//         if (value is String && value.length > 100) {
//           debugPrint('$key: ${value.substring(0, 100)}... (truncated)');
//         } else {
//           debugPrint('$key: $value');
//         }
//       });
//       debugPrint('================================');
      
//       if (response.statusCode >= 200 && response.statusCode < 300) {
//         return responseData;
//       } else {
//         // If server returns an error response
//         final errorMessage = responseData['message'] ?? 'Login failed';
//         throw Exception(errorMessage);
//       }
//     } catch (e) {
//       debugPrint('Login Error: $e');
//       rethrow; // Rethrow to let the UI handle it
//     }
//   }
  
//   // Helper method to print long strings that might get truncated
//   static void _printLongString(String text) {
//     // Define a reasonable chunk size that won't get truncated
//     const int chunkSize = 800;
    
//     debugPrint('START OF COMPLETE RESPONSE');
//     debugPrint('========================');
    
//     // Split the text into chunks and print each chunk
//     int start = 0;
//     while (start < text.length) {
//       int end = start + chunkSize < text.length ? start + chunkSize : text.length;
//       String chunk = text.substring(start, end);
//       debugPrint(chunk);
//       start = end;
//     }
    
//     debugPrint('========================');
//     debugPrint('END OF COMPLETE RESPONSE');
//   }
  


// }











