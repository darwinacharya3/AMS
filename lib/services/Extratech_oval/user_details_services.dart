import 'package:ems/src/core/services/secure_storage_service.dart';
// import 'package:flutter/foundation.dart';

class UserModel {
  final String id;
  final String name;
  final String email;
  final String? profileImage;
  final String role;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.profileImage,
    required this.role,
  });
  
  // Create a UserModel from a Map (useful for API responses)
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id']?.toString() ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      profileImage: map['profileImage'] ?? map['photo_url'],
      role: map['role'] ?? 'user',
    );
  }
  
  // Create a copy of this UserModel with some fields replaced
  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? profileImage,
    String? role,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      profileImage: profileImage ?? this.profileImage,
      role: role ?? this.role,
    );
  }
}

class UserService {
  // Process login response and save user details to secure storage
  static Future<UserModel> processLoginResponse(Map<String, dynamic> loginResponse) async {
    try {
      // Extract token
      final token = loginResponse['token'] ?? '';
      if (token.isNotEmpty) {
        await SecureStorageService.saveToken(token);
      }
      
      // Extract user data from membershipCard
      String firstName = '';
      String lastName = '';
      String email = '';
      String userId = '';
      String? profileImageUrl;
      
      if (loginResponse['membershipCard'] != null && 
          loginResponse['membershipCard'] is Map<String, dynamic>) {
        final membershipCard = loginResponse['membershipCard'] as Map<String, dynamic>;
        
        // Extract and save user ID
        if (membershipCard['user_id'] != null) {
          userId = membershipCard['user_id'].toString();
          await SecureStorageService.saveUserId(userId);
        }
        
        // Extract and save email
        if (membershipCard['email'] != null) {
          email = membershipCard['email'].toString();
          await SecureStorageService.saveUserEmail(email);
        }
        
        // Extract and save first name
        if (membershipCard['first_name'] != null) {
          firstName = membershipCard['first_name'].toString();
          await SecureStorageService.saveUserFirstName(firstName);
        }
        
        // Extract and save last name
        if (membershipCard['last_name'] != null) {
          lastName = membershipCard['last_name'].toString();
          await SecureStorageService.saveUserLastName(lastName);
        }
        
        // Extract and save display name or construct it
        String displayName = '';
        if (membershipCard['name'] != null) {
          displayName = membershipCard['name'].toString();
          await SecureStorageService.saveDisplayName(displayName);
        } else if (firstName.isNotEmpty || lastName.isNotEmpty) {
          displayName = [firstName, lastName].where((s) => s.isNotEmpty).join(' ');
          if (displayName.isNotEmpty) {
            await SecureStorageService.saveDisplayName(displayName);
          }
        }
        
        // Extract and save profile image URL
        if (membershipCard['photo_url'] != null) {
          profileImageUrl = membershipCard['photo_url'].toString();
          await SecureStorageService.saveProfileImageUrl(profileImageUrl);
        }
      }
      
      // Update last login time
      final now = DateTime.now().toIso8601String();
      await SecureStorageService.saveLastLoginTime(now);
      
      // Return constructed user model
      return UserModel(
        id: userId,
        name: [firstName, lastName].where((s) => s.isNotEmpty).join(' '),
        email: email,
        profileImage: profileImageUrl,
        role: 'user', // Default role since API might not provide it
      );
    } catch (e) {
      print('Error processing login response: $e');
      throw Exception('Failed to process user data');
    }
  }
  
  // Get user info from secure storage only (no API calls)
static Future<UserModel?> getCurrentUser() async {
  try {
    // Get user data from secure storage
    final userId = await SecureStorageService.getUserId() ?? '';
    final firstName = await SecureStorageService.getUserFirstName() ?? '';
    final lastName = await SecureStorageService.getUserLastName() ?? '';
    final email = await SecureStorageService.getUserEmail() ?? '';
    final profileImageUrl = await SecureStorageService.getProfileImageUrl();
    
    // // Debug print values being loaded
    // debugPrint('===== LOADING USER DATA =====');
    // debugPrint('userId: "$userId"');
    // debugPrint('firstName: "$firstName"');
    // debugPrint('lastName: "$lastName"');
    // debugPrint('email: "$email"');
    // debugPrint('profileImageUrl: "$profileImageUrl"');
    
    // If no user ID and no email, user is not logged in
    if (userId.isEmpty && email.isEmpty) {
      return null;
    }
    
    // CRITICAL FIX: Construct name with correct priority
    String displayName = '';
    
    // First priority: Check stored first name and last name (most reliable)
    if (firstName.isNotEmpty || lastName.isNotEmpty) {
      displayName = [firstName, lastName]
          .where((part) => part.isNotEmpty)
          .join(' ');
      // debugPrint('Using firstName+lastName: "$displayName"');
    }
    // Second priority: Check explicitly saved display name
    else if (displayName.isEmpty) {
      final storedDisplayName = await SecureStorageService.getDisplayName();
      if (storedDisplayName != null && storedDisplayName.isNotEmpty) {
        displayName = storedDisplayName;
        // debugPrint('Using stored displayName: "$displayName"');
      }
    }
    // Last resort: Use email username
    if (displayName.isEmpty && email.isNotEmpty) {
      final username = email.split('@')[0];
      displayName = username;
      // debugPrint('Using email username: "$displayName"');
    }
    
    // If still no display name, use generic name
    if (displayName.isEmpty) {
      displayName = 'User';
      // debugPrint('Using default: "User"');
    }
    
    // debugPrint('Final displayName: "$displayName"');
    // debugPrint('===== END LOADING USER DATA =====');
    
    return UserModel(
      id: userId,
      name: displayName,
      email: email,
      profileImage: profileImageUrl,
      role: 'user', // Default role
    );
  } catch (e) {
    // debugPrint('Error retrieving user info from storage: $e');
    return null;
  }
}
  
  // Check if user is logged in
  static Future<bool> isLoggedIn() async {
    try {
      final token = await SecureStorageService.getToken();
      return token != null && token.isNotEmpty;
    } catch (e) {
      return false;
    }
  }
  
  // Clear all user data on logout
  static Future<void> logout() async {
    try {
      await SecureStorageService.clearCredentials();
    } catch (e) {
      print('Error during logout: $e');
    }
  }
  
  // Update user profile in secure storage (for when profile is updated)
  static Future<void> updateUserProfile({
    String? firstName,
    String? lastName,
    String? email,
    String? profileImageUrl,
  }) async {
    try {
      if (firstName != null) {
        await SecureStorageService.saveUserFirstName(firstName);
      }
      
      if (lastName != null) {
        await SecureStorageService.saveUserLastName(lastName);
      }
      
      if (firstName != null || lastName != null) {
        final currentFirstName = await SecureStorageService.getUserFirstName() ?? '';
        final currentLastName = await SecureStorageService.getUserLastName() ?? '';
        final displayName = [currentFirstName, currentLastName]
            .where((part) => part.isNotEmpty)
            .join(' ');
            
        if (displayName.isNotEmpty) {
          await SecureStorageService.saveDisplayName(displayName);
        }
      }
      
      if (email != null) {
        await SecureStorageService.saveUserEmail(email);
      }
      
      if (profileImageUrl != null) {
        await SecureStorageService.saveProfileImageUrl(profileImageUrl);
      }
      
      // Update the last profile update timestamp
      final now = DateTime.now().toIso8601String();
      await SecureStorageService.saveLastProfileUpdateTime(now);
    } catch (e) {
      print('Error updating user profile: $e');
      throw Exception('Failed to update profile');
    }
  }
}