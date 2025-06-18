import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:ems/services/secure_storage_service.dart';

class GeneralMembershipService {
  static const String baseUrl = 'https://extratech.extratechweb.com/api';

  /// Get membership data for general users
  static Future<Map<String, dynamic>> getMembershipData() async {
    try {
      String? token = await SecureStorageService.getToken();

      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/auth/general/me'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      // debugPrint('General Membership API Response Status: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        // Debug available keys
        // debugPrint('General Membership Data Keys: ${data.keys.toList()}');
        
        // // Debug QR code data if present
        // if (data.containsKey('qr_code')) {
        //   final qrCode = data['qr_code'].toString();
        //   debugPrint('QR code found (first 50 chars): ${qrCode.substring(0, qrCode.length > 50 ? 50 : qrCode.length)}...');
        // } else {
        //   debugPrint('No QR code found in response');
        // }
        
        return data;
      } else {
        throw Exception('Failed to get general membership data: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error getting general membership data: $e');
      throw Exception('Error getting general membership data: $e');
    }
  }
}