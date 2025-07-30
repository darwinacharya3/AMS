import 'dart:convert';
import 'dart:io';
// import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:ems/models/edit_user_details.dart';
import 'package:ems/src/core/services/secure_storage_service.dart';

// Country state response model
class CountryStateResponse {
  final Map<String, String> countries;
  final Map<String, Map<String, String>> statesByCountry;
  
  CountryStateResponse({
    required this.countries,
    required this.statesByCountry,
  });
}

class ProfileService {
  // The base URL for the API
  static const String baseUrl = 'https://extratech.extratechweb.com/api';
  
  // Get the auth token from secure storage
  Future<String?> _getAuthToken() async {
    // For debugging, log when token is retrieved
    final token = await SecureStorageService.getToken();
    // debugPrint('Auth token retrieved: ${token != null ? "exists" : "null"}');
    return token;
  }

  // Get user profile using the real API endpoint
  Future<EditUserDetail> getUserProfile() async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      // Using the real API endpoint 
      final String profileUrl = '$baseUrl/get/student-profile';
      // debugPrint('Fetching profile from: $profileUrl');
      
      final response = await http.get(
        Uri.parse(profileUrl),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      // Log the response for debugging
      // debugPrint('API Response Status (getUserProfile): ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        
        // Log available keys in response for debugging
        // debugPrint('Response keys: ${responseData.keys.toList()}');
        
        // Check if 'user' key exists in response
        if (responseData.containsKey('user') && responseData['user'] != null) {
          final userData = responseData['user'] as Map<String, dynamic>;
          // debugPrint('Found user data: ${userData['name']} (ID: ${userData['student_id']})');
          
          // Create user detail from the user data
          return EditUserDetail.fromJson(userData);
        }
        
        // Alternative: Look for data directly in response
        if (responseData.containsKey('data') && responseData['data'] != null) {
          // debugPrint('Found data field in response');
          return EditUserDetail.fromJson(responseData['data'] as Map<String, dynamic>);
        }
        
        // Last resort: Response might have the user info at the top level
        if (responseData.containsKey('name') && responseData.containsKey('email')) {
          // debugPrint('User data appears to be at root level');
          return EditUserDetail.fromJson(responseData);
        }
        
        throw Exception('Could not locate user profile data in API response');
      } else {
        // debugPrint('API Error (getUserProfile): ${response.statusCode} - ${response.body}');
        throw Exception('Failed to get profile: Status ${response.statusCode}');
      }
    } catch (e) {
      // debugPrint('Exception in getUserProfile: $e');
      throw e; // Rethrow so UI can handle the error
    }
  }

  // Get country and state list - ONLY from the specified API endpoint
  Future<CountryStateResponse> getCountryStateList() async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      // Use only the specified API endpoint
      final String url = '$baseUrl/country-state-list';
      // debugPrint('Fetching country-state list from: $url');
      
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        
        // Parse countries and states
        Map<String, String> countries = {};
        Map<String, Map<String, String>> statesByCountry = {};
        
        // Parse countries from the response
        if (responseData.containsKey('countries') && responseData['countries'] is List) {
          final countriesList = responseData['countries'] as List;
          for (var countryData in countriesList) {
            if (countryData is Map && countryData.containsKey('id') && countryData.containsKey('name')) {
              // Create a mapping from country ID to name
              countries[countryData['id'].toString()] = countryData['name'].toString();
            }
          }
          // debugPrint('Parsed ${countries.length} countries from API response');
        }
        
        // Parse states from the response
        if (responseData.containsKey('states') && responseData['states'] is List) {
          final statesList = responseData['states'] as List;
          
          // First, organize states by country ID
          for (var stateData in statesList) {
            if (stateData is Map && 
                stateData.containsKey('id') && 
                stateData.containsKey('name') && 
                stateData.containsKey('country_id')) {
              
              final countryId = stateData['country_id'].toString();
              final stateId = stateData['id'].toString();
              final stateName = stateData['name'].toString();
              
              // Initialize the map for this country if it doesn't exist
              if (!statesByCountry.containsKey(countryId)) {
                statesByCountry[countryId] = {};
              }
              
              // Add this state to the country's state map
              statesByCountry[countryId]![stateId] = stateName;
            }
          }
          
          // debugPrint('Parsed states for ${statesByCountry.length} countries from API response');
        }
        
        // Alternative format: states might be organized by country ID
        if (responseData.containsKey('states') && responseData['states'] is Map) {
          final statesMap = responseData['states'] as Map<String, dynamic>;
          
          statesMap.forEach((countryId, statesData) {
            if (statesData is List) {
              // States as list under country
              Map<String, String> countryStates = {};
              
              for (var stateData in statesData) {
                if (stateData is Map && stateData.containsKey('id') && stateData.containsKey('name')) {
                  countryStates[stateData['id'].toString()] = stateData['name'].toString();
                }
              }
              
              if (countryStates.isNotEmpty) {
                statesByCountry[countryId.toString()] = countryStates;
              }
            } else if (statesData is Map) {
              // States as map under country
              Map<String, String> countryStates = {};
              
              statesData.forEach((stateId, stateName) {
                if (stateName is String) {
                  countryStates[stateId.toString()] = stateName;
                } else if (stateName is Map && stateName.containsKey('name')) {
                  countryStates[stateId.toString()] = stateName['name'].toString();
                }
              });
              
              if (countryStates.isNotEmpty) {
                statesByCountry[countryId.toString()] = countryStates;
              }
            }
          });
          
          // debugPrint('Parsed states map for ${statesByCountry.length} countries');
        }
        
        // Return the parsed data
        return CountryStateResponse(
          countries: countries,
          statesByCountry: statesByCountry,
        );
      } else {
        // debugPrint('API Error (getCountryStateList): ${response.statusCode} - ${response.body}');
        throw Exception('Failed to get country-state list: Status ${response.statusCode}');
      }
    } catch (e) {
      // debugPrint('Exception in getCountryStateList: $e');
      throw e; // Rethrow the error, no fallbacks
    }
  }

  // Update user profile
  Future<bool> updateUserProfile({
    required String name,
    required String email,
    required String status,
    required String userId,
    required String studentId,
    required String gender,
    required String mobileNo,
    required String dob,
    required String countryOfBirth,
    required String birthStateId,
    required String birthResidentialAddress,
    required String commencementDate,
    required String signature,
    required String isAusPermanentResident,
    required String countryOfLiving,
    required String residentialAddress,
    required String postCode,
    required String visaType,
    required String currentStateId,
    required String passportNumber,
    required String passportExpiryDate,
    required String eContactName,
    required String relation,
    required String eContactNo,
    required String highestEducation,
    File? profileImage,
  }) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final updateUrl = '$baseUrl/student-profile/update';
      // debugPrint('Trying endpoint: $updateUrl');
      
      var request = http.MultipartRequest('POST', Uri.parse(updateUrl));
      
      request.headers.addAll({
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      });
      
      // Add all form fields
      Map<String, String> fields = {
        'name': name,
        'email': email,
        'status': status,
        'user_id': userId,
        'student_id': studentId,
        'gender': gender,
        'mobile_no': mobileNo,
        'dob': dob,
        'country_of_birth': countryOfBirth,
        'birth_state_id': birthStateId,
        'birth_residential_address': birthResidentialAddress,
        'commencement_date': commencementDate,
        'signature': signature,
        'is_aus_permanent_resident': isAusPermanentResident,
        'country_of_living': countryOfLiving,
        'residential_address': residentialAddress,
        'post_code': postCode,
        'visa_type': visaType,
        'current_state_id': currentStateId,
        'passport_number': passportNumber,
        'passport_expiry_date': passportExpiryDate,
        'e_contact_name': eContactName,
        'relation': relation,
        'e_contact_no': eContactNo,
        'highest_education': highestEducation,
      };
      
      // Log request fields for debugging
      // debugPrint('Profile update request fields:');
      fields.forEach((key, value) {
        // debugPrint('  $key: $value');
      });
      
      request.fields.addAll(fields);
      
      // Add profile image if provided
      if (profileImage != null) {
        // debugPrint('Adding profile image: ${profileImage.path}');
        request.files.add(
          await http.MultipartFile.fromPath(
            'student_profile',
            profileImage.path,
            contentType: MediaType('application', 'octet-stream'),
          ),
        );
      }
      
      // Send request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      
      // Log response
      // debugPrint('Profile update response: ${response.statusCode}');
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        // debugPrint('Profile updated successfully!');
        return true;
      } else {
        // debugPrint('Failed to update profile: ${response.statusCode} - ${response.reasonPhrase}');
        return false;
      }
    } catch (e) {
      // debugPrint('Exception in updateUserProfile: $e');
      return false;
    }
  }
}