import 'dart:convert';
import 'dart:typed_data'; // Added this import for Uint8List
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class SettingsService {
  static const String baseUrl = 'https://extratech.extratechweb.com';
  static const String settingsEndpoint = '/api/settings-data';

  /// Fetches all app settings from the API
  Future<Map<String, dynamic>> getSettings() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl$settingsEndpoint'));
      
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load settings: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching settings: $e');
      throw Exception('Network error: $e');
    }
  }
  
  /// Fetch a specific asset by slug from settings
  Future<Uint8List?> getAssetBySlug(String slug) async {
    try {
      final settingsData = await getSettings();
      
      if (settingsData['status'] == true && settingsData['settings'] is List) {
        final settings = settingsData['settings'] as List;
        
        // Find the specific setting by slug
        for (final setting in settings) {
          if (setting['slug'] == slug && setting['file_path'] != null) {
            // Construct the complete URL for the image
            final String imageUrl = '$baseUrl/${setting['file_path']}';
            
            // Fetch the actual image bytes
            final imageResponse = await http.get(Uri.parse(imageUrl));
            if (imageResponse.statusCode == 200) {
              return imageResponse.bodyBytes;
            }
          }
        }
      }
      return null;
    } catch (e) {
      debugPrint('Error fetching asset $slug: $e');
      return null;
    }
  }
}