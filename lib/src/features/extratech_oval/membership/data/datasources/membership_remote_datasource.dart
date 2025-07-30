// lib/src/features/extratech_oval/membership/data/datasources/membership_remote_datasource.dart
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/membership_model.dart';
import '../models/membership_type_model.dart';
import 'package:ems/src/core/constants/api_endpoints.dart';
import 'package:ems/src/core/services/secure_storage_service.dart';

abstract class MembershipRemoteDataSource {
  Future<MembershipModel> getMembershipDetails();
  Future<List<MembershipTypeModel>> getMembershipTypes();
  Future<String> getSignatureImageUrl();
}

class MembershipRemoteDataSourceImpl implements MembershipRemoteDataSource {
  final http.Client client;
  static const Duration _timeout = Duration(seconds: 15);

  MembershipRemoteDataSourceImpl({required this.client});

  @override
  Future<MembershipModel> getMembershipDetails() async {
    try {
      print('🌐 Fetching membership details from API...');
      
      final token = await SecureStorageService.getToken();
      if (token == null || token.isEmpty) {
        throw Exception('Authentication token not found. Please login again.');
      }

      print('✅ Token found, making API request...');

      final response = await client
          .get(
            Uri.parse(ApiEndpoints.membershipDetail),
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(_timeout);

      print('📡 API Response Status: ${response.statusCode}');
      print('📡 API Response Body: ${response.body}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = json.decode(response.body);
        
        // Handle different response structures
        if (data is Map<String, dynamic>) {
          // Check if the response has a success field
          if (data.containsKey('success') && data['success'] == false) {
            throw Exception(data['message'] ?? 'API returned unsuccessful response');
          }
          
          // Try to parse the membership data
          if (data.containsKey('data')) {
            return MembershipModel.fromJson(data['data']);
          } else if (data.containsKey('membershipCard') || data.containsKey('membershipCardStatus')) {
            return MembershipModel.fromJson(data);
          } else {
            // If no membership card data, create a default pending membership
            return _createPendingMembership(data);
          }
        } else {
          throw Exception('Unexpected response format: Expected JSON object');
        }
      } else if (response.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      } else if (response.statusCode == 403) {
        throw Exception('Access denied. Please check your permissions.');
      } else if (response.statusCode == 404) {
        throw Exception('Membership details not found.');
      } else if (response.statusCode >= 500) {
        throw Exception('Server error. Please try again later.');
      } else {
        throw Exception('Failed to fetch membership details: HTTP ${response.statusCode}');
      }
    } on SocketException {
      throw Exception('No internet connection. Please check your network settings.');
    } on HttpException {
      throw Exception('Network error occurred. Please try again.');
    } on FormatException {
      throw Exception('Invalid response format from server.');
    } catch (e) {
      print('❌ Error fetching membership details: $e');
      if (e.toString().contains('Exception:')) {
        rethrow;
      } else {
        throw Exception('Failed to load membership details: ${e.toString()}');
      }
    }
  }

  /// Creates a default pending membership when no card data is available
  MembershipModel _createPendingMembership(Map<String, dynamic> data) {
    print('📝 Creating pending membership from available data...');
    
    // Extract user data if available
    final user = data['user'] as Map<String, dynamic>?;
    
    return MembershipModel(
      id: user?['id']?.toString(),
      name: user?['name']?.toString() ?? data['name']?.toString(),
      email: user?['email']?.toString() ?? data['email']?.toString(),
      phone: user?['phone']?.toString() ?? data['phone']?.toString(),
      address: user?['address']?.toString() ?? data['address']?.toString(),
      photoUrl: user?['photo_url']?.toString(),
      qrCode: null,
      qrCodeNo: null,
      status: 0, // Pending status
      isActive: false,
      membershipCardStatus: "NO", // No card yet
      startDate: null,
      expiryDate: null,
      isLifetime: false,
      cardTypeId: null,
      cardType: null,
      memcardPath: null,
      qrcodePath: null,
      uuid: null,
      createdAt: DateTime.now().toIso8601String(),
    );
  }

  @override
  Future<List<MembershipTypeModel>> getMembershipTypes() async {
    try {
      print('🌐 Fetching membership types...');
      
      // For now, return empty list as the membership types might be 
      // included in the main membership details response
      // You can implement a separate endpoint if available
      return [];
    } catch (e) {
      print('❌ Error fetching membership types: $e');
      return []; // Return empty list instead of throwing
    }
  }

  @override
  Future<String> getSignatureImageUrl() async {
    try {
      print('🌐 Fetching signature image URL...');
      
      final response = await client
          .get(Uri.parse(ApiEndpoints.settingsData))
          .timeout(_timeout);

      print('📡 Signature API Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        
        if (data.containsKey('settings')) {
          final List<dynamic> settings = data['settings'];
          
          for (final setting in settings) {
            if (setting['slug'] == 'membership-signature') {
              final signatureUrl = 'https://extratech.extratechweb.com/${setting['file_path']}';
              print('✅ Signature URL found: $signatureUrl');
              return signatureUrl;
            }
          }
        }
        
        print('⚠️ Signature setting not found in response');
        throw Exception('Signature image configuration not found');
      } else {
        throw Exception('Failed to fetch signature settings: HTTP ${response.statusCode}');
      }
    } on SocketException {
      throw Exception('No internet connection for signature fetch.');
    } catch (e) {
      print('❌ Error fetching signature: $e');
      if (e.toString().contains('Exception:')) {
        rethrow;
      } else {
        throw Exception('Failed to load signature: ${e.toString()}');
      }
    }
  }
}













// // data/datasources/membership_remote_datasource.dart
// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import '../models/membership_model.dart';
// import '../models/membership_type_model.dart';
// import 'package:ems/src/core/constants/api_endpoints.dart';
// import 'package:ems/src/core/services/secure_storage_service.dart';

// abstract class MembershipRemoteDataSource {
//   Future<MembershipModel> getMembershipDetails();
//   Future<List<MembershipTypeModel>> getMembershipTypes();
//   Future<String> getSignatureImageUrl();
// }

// class MembershipRemoteDataSourceImpl implements MembershipRemoteDataSource {
//   final http.Client client;

//   MembershipRemoteDataSourceImpl({required this.client});

//   @override
//   Future<MembershipModel> getMembershipDetails() async {
//     final token = await SecureStorageService.getToken();
//     if (token == null) {
//       throw Exception('Authentication token not found');
//     }

//     final response = await client.get(
//       Uri.parse(ApiEndpoints.membershipDetail),
//       headers: {
//         'Accept': 'application/json',
//         'Content-Type': 'application/json',
//         'Authorization': 'Bearer $token',
//       },
//     );

//     if (response.statusCode >= 200 && response.statusCode < 300) {
//       final data = json.decode(response.body);
//       return MembershipModel.fromJson(data);
//     } else {
//       throw Exception('Failed to fetch membership details: ${response.statusCode}');
//     }
//   }

//   @override
//   Future<List<MembershipTypeModel>> getMembershipTypes() async {
//     // This would be part of the membership details response
//     // or a separate endpoint if available
//     final membershipData = await getMembershipDetails();
//     // Extract membership types from the response if available
//     return []; // Return empty list for now
//   }

//   @override
//   Future<String> getSignatureImageUrl() async {
//     final response = await client.get(
//       Uri.parse(ApiEndpoints.settingsData),
//     );

//     if (response.statusCode == 200) {
//       final Map<String, dynamic> data = json.decode(response.body);
//       final List<dynamic> settings = data['settings'];
      
//       for (final setting in settings) {
//         if (setting['slug'] == 'membership-signature') {
//           return 'https://extratech.extratechweb.com/${setting['file_path']}';
//         }
//       }
//     }
    
//     throw Exception('Signature image not found');
//   }
// }