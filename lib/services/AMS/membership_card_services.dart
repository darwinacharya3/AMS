
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:ems/services/secure_storage_service.dart';

class MembershipCardService {
  static const String baseUrl = 'https://extratech.extratechweb.com/api';

  // Get raw response data
  static Future<Map<String, dynamic>> getRawMembershipData() async {
    try {
      String? token = await SecureStorageService.getToken();

      final response = await http.get(
        Uri.parse('$baseUrl/student/membership-detail'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        // DEBUG: Print the available keys to avoid truncation
        debugPrint('===== MEMBERSHIP API RESPONSE KEYS =====');
        debugPrint('Top-level keys: ${data.keys.toList()}');
        
        // Check if memcard_path exists in membershipCard
        if (data.containsKey('membershipCard') && data['membershipCard'] != null) {
          final membershipCard = data['membershipCard'];
          debugPrint('membershipCard keys: ${membershipCard.keys.toList()}');
          
          if (membershipCard.containsKey('memcard_path')) {
            debugPrint('✅ memcard_path found in membershipCard: ${membershipCard['memcard_path']}');
          } else {
            debugPrint('❌ memcard_path NOT found in membershipCard');
          }
        }
        
        // Check if it might be directly inside the data object
        if (data.containsKey('memcard_path')) {
          debugPrint('✅ memcard_path found at top level: ${data['memcard_path']}');
        } else {
          debugPrint('❌ memcard_path NOT found at top level');
        }
        
        // Check if it's inside membershipTypes
        if (data.containsKey('membershipTypes') && data['membershipTypes'] is List && (data['membershipTypes'] as List).isNotEmpty) {
          final firstType = (data['membershipTypes'] as List)[0];
          debugPrint('First membershipType keys: ${firstType.keys.toList()}');
          
          if (firstType.containsKey('memcard_path')) {
            debugPrint('✅ memcard_path found in membershipTypes: ${firstType['memcard_path']}');
          } else {
            debugPrint('❌ memcard_path NOT found in membershipTypes');
          }
        }
        
        // Check if it's inside the membershipCardStatus
        if (data.containsKey('membershipCardStatus') && data['membershipCardStatus'] is Map) {
          final status = data['membershipCardStatus'] as Map;
          debugPrint('membershipCardStatus keys: ${status.keys.toList()}');
          
          if (status.containsKey('memcard_path')) {
            debugPrint('✅ memcard_path found in membershipCardStatus: ${status['memcard_path']}');
          } else {
            debugPrint('❌ memcard_path NOT found in membershipCardStatus');
          }
        }
        
        // Print the raw QR code data to check its structure
        if (data.containsKey('qr_code')) {
          // Just print the first 100 chars to avoid truncation
          final qrCode = data['qr_code'].toString();
          debugPrint('QR code (first 100 chars): ${qrCode.substring(0, qrCode.length > 100 ? 100 : qrCode.length)}...');
        }
        
        // Print the entire response in smaller chunks to avoid truncation
        debugPrint('===== FULL RESPONSE IN CHUNKS =====');
        final fullJson = json.encode(data);
        const chunkSize = 500;
        for (var i = 0; i < fullJson.length; i += chunkSize) {
          final end = (i + chunkSize < fullJson.length) ? i + chunkSize : fullJson.length;
          debugPrint('CHUNK ${i ~/ chunkSize}: ${fullJson.substring(i, end)}');
        }
        
        debugPrint('====================================');
        
        return data;
      } else {
        throw Exception('Failed to get membership data: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error getting membership data: $e');
    }
  }

  static int min(int a, int b) => a < b ? a : b;
  
  static Future<Map<String, dynamic>?> getMembershipCard() async {
    try {
      String? token = await SecureStorageService.getToken();

      final response = await http.get(
        Uri.parse('$baseUrl/student/membership-detail'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        // Check if the user has a membership card
        if (data.containsKey('membershipCard') && data['membershipCard'] != null) {
          return data['membershipCard'];
        }
        return null; // No card found
      } else {
        throw Exception('Failed to check membership card: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error checking membership card: $e');
    }
  }

  static Future<List<Map<String, dynamic>>> getMembershipTypes() async {
    try {
      String? token = await SecureStorageService.getToken();

      // Use the correct endpoint from Postman
      final response = await http.get(
        Uri.parse('$baseUrl/student/membership-types'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data.containsKey('types')) {
          return List<Map<String, dynamic>>.from(data['types'].map((x) => x));
        } else if (data is List) {
          // In case the API directly returns an array
          return List<Map<String, dynamic>>.from(data.map((x) => x));
        }
        
        return [];
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }

  static Future<bool> submitMembershipApplication(Map<String, dynamic> formData) async {
    try {
      String? token = await SecureStorageService.getToken();

      // Create form data for multipart request (for file upload)
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/student/store/membership'),
      );

      // Add headers
      request.headers.addAll({
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      });

      // Add text fields
      request.fields['card_type_id'] = formData['card_type_id'];
      request.fields['amount'] = formData['amount'];

      // Add files
      if (formData['payment_slip'] != null && formData['payment_slip'] is File) {
        request.files.add(await http.MultipartFile.fromPath(
          'payment_slip',
          formData['payment_slip'].path,
        ));
      }

      // Send the request
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        throw Exception('Failed to submit application: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error submitting application: $e');
    }
  }
}

























// import 'dart:convert';
// import 'dart:io';
// // import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:ems/services/secure_storage_service.dart';

// class MembershipCardService {
//   static const String baseUrl = 'https://extratech.extratechweb.com/api';

//   // Get raw response data
//   static Future<Map<String, dynamic>> getRawMembershipData() async {
//     try {
//       String? token = await SecureStorageService.getToken();

//       final response = await http.get(
//         Uri.parse('$baseUrl/student/membership-detail'),
//         headers: {
//           'Authorization': 'Bearer $token',
//           'Accept': 'application/json',
//         },
//       );

//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         return data;
//       } else {
//         throw Exception('Failed to get membership data: ${response.statusCode}');
//       }
//     } catch (e) {
//       throw Exception('Error getting membership data: $e');
//     }
//   }

//   static int min(int a, int b) => a < b ? a : b;
  
//   static Future<Map<String, dynamic>?> getMembershipCard() async {
//     try {
//       String? token = await SecureStorageService.getToken();

//       final response = await http.get(
//         Uri.parse('$baseUrl/student/membership-detail'),
//         headers: {
//           'Authorization': 'Bearer $token',
//           'Accept': 'application/json',
//         },
//       );

//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
        
//         // Check if the user has a membership card
//         if (data.containsKey('membershipCard') && data['membershipCard'] != null) {
//           return data['membershipCard'];
//         }
//         return null; // No card found
//       } else {
//         throw Exception('Failed to check membership card: ${response.statusCode}');
//       }
//     } catch (e) {
//       throw Exception('Error checking membership card: $e');
//     }
//   }

//   static Future<List<Map<String, dynamic>>> getMembershipTypes() async {
//     try {
//       String? token = await SecureStorageService.getToken();

//       // Use the correct endpoint from Postman
//       final response = await http.get(
//         Uri.parse('$baseUrl/student/membership-types'),
//         headers: {
//           'Authorization': 'Bearer $token',
//           'Accept': 'application/json',
//         },
//       );
      
//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
        
//         if (data.containsKey('types')) {
//           return List<Map<String, dynamic>>.from(data['types'].map((x) => x));
//         } else if (data is List) {
//           // In case the API directly returns an array
//           return List<Map<String, dynamic>>.from(data.map((x) => x));
//         }
        
//         return [];
//       } else {
//         return [];
//       }
//     } catch (e) {
//       return [];
//     }
//   }

//   static Future<bool> submitMembershipApplication(Map<String, dynamic> formData) async {
//     try {
//       String? token = await SecureStorageService.getToken();

//       // Create form data for multipart request (for file upload)
//       var request = http.MultipartRequest(
//         'POST',
//         Uri.parse('$baseUrl/student/store/membership'),
//       );

//       // Add headers
//       request.headers.addAll({
//         'Authorization': 'Bearer $token',
//         'Accept': 'application/json',
//       });

//       // Add text fields
//       request.fields['card_type_id'] = formData['card_type_id'];
//       request.fields['amount'] = formData['amount'];

//       // Add files
//       if (formData['payment_slip'] != null && formData['payment_slip'] is File) {
//         request.files.add(await http.MultipartFile.fromPath(
//           'payment_slip',
//           formData['payment_slip'].path,
//         ));
//       }

//       // Send the request
//       var streamedResponse = await request.send();
//       var response = await http.Response.fromStream(streamedResponse);

//       if (response.statusCode == 200 || response.statusCode == 201) {
//         return true;
//       } else {
//         throw Exception('Failed to submit application: ${response.statusCode}');
//       }
//     } catch (e) {
//       throw Exception('Error submitting application: $e');
//     }
//   }
// }































