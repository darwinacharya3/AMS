import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  static const _storage = FlutterSecureStorage();
  static const _emailKey = 'user_email';
  static const _passwordKey = 'user_password';
  static const _tokenKey = 'auth_token';
  static const _userIdKey = 'user_id'; 
  static const _uuidKey = 'attendance_uuid';
  
  // New keys for user name
  static const _firstNameKey = 'user_first_name';
  static const _lastNameKey = 'user_last_name';
  static const _displayNameKey = 'user_display_name';
  
  // Constants for timestamp tracking
  static const _lastProfileUpdateKey = 'last_profile_update';
  static const _lastDashboardLoadKey = 'last_dashboard_load';
  static const _lastLoginKey = 'last_login';

  // Email methods
  static Future<void> saveUserEmail(String email) async {
    await _storage.write(key: _emailKey, value: email);
    debugPrint('User email saved: $email');
  }

  static Future<String?> getUserEmail() async {
    try {
      final email = await _storage.read(key: _emailKey);
      return email;
    } catch (e) {
      return null;
    }
  }
  
  // Password methods
  static Future<void> saveUserPassword(String password) async {
    await _storage.write(key: _passwordKey, value: password);
  }

  static Future<String?> getUserPassword() async {
    try {
      final password = await _storage.read(key: _passwordKey);
      return password;
    } catch (e) {
      return null;
    }
  }
  
  static Future<void> removeUserPassword() async {
    try {
      await _storage.delete(key: _passwordKey);
    } catch (e) {
      // Handle error
    }
  }

  // User name methods - NEW
  static Future<void> saveUserFirstName(String firstName) async {
    await _storage.write(key: _firstNameKey, value: firstName);
  }

  static Future<String?> getUserFirstName() async {
    try {
      return await _storage.read(key: _firstNameKey);
    } catch (e) {
      return null;
    }
  }

  static Future<void> saveUserLastName(String lastName) async {
    await _storage.write(key: _lastNameKey, value: lastName);
  }

  static Future<String?> getUserLastName() async {
    try {
      return await _storage.read(key: _lastNameKey);
    } catch (e) {
      return null;
    }
  }

  static Future<void> saveDisplayName(String displayName) async {
    await _storage.write(key: _displayNameKey, value: displayName);
  }

  static Future<String?> getDisplayName() async {
    try {
      return await _storage.read(key: _displayNameKey);
    } catch (e) {
      return null;
    }
  }

  static const _profileImageUrlKey = 'profile_image_url';

// Profile image URL methods
static Future<void> saveProfileImageUrl(String url) async {
  await _storage.write(key: _profileImageUrlKey, value: url);
}

static Future<String?> getProfileImageUrl() async {
  try {
    return await _storage.read(key: _profileImageUrlKey);
  } catch (e) {
    return null;
  }
}

  // Combined user info method - NEW
  static Future<void> saveUserInfo({
    required String email,
    String? password,
    String? firstName,
    String? lastName,
    String? displayName,
  }) async {
    await saveUserEmail(email);
    if (password != null) await saveUserPassword(password);
    if (firstName != null) await saveUserFirstName(firstName);
    if (lastName != null) await saveUserLastName(lastName);
    
    // If displayName is provided, use it; otherwise construct from first/last name if available
    if (displayName != null) {
      await saveDisplayName(displayName);
    } else if (firstName != null || lastName != null) {
      final name = [firstName ?? '', lastName ?? ''].where((s) => s.isNotEmpty).join(' ');
      if (name.isNotEmpty) {
        await saveDisplayName(name);
      }
    }
    
    // Update last login time
    await saveLastLoginTime(DateTime.now().toIso8601String());
  }

  // Combined credential methods
  static Future<void> saveUserCredentials(String email, String password) async {
    await _storage.write(key: _emailKey, value: email);
    await _storage.write(key: _passwordKey, value: password);
    
    // Update last login time whenever credentials are saved
    await saveLastLoginTime(DateTime.now().toIso8601String());
  }

  // User ID methods
  static Future<void> saveUserId(String userId) async {
    await _storage.write(key: _userIdKey, value: userId);
  }

  static Future<String?> getUserId() async {
    try {
      final userId = await _storage.read(key: _userIdKey);
      return userId;
    } catch (e) {
      return null;
    }
  }

  // Token handling
  static Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  static Future<String?> getToken() async {
    try {
      final token = await _storage.read(key: _tokenKey);
      return token;
    } catch (e) {
      return null;
    }
  }

  // Credential clearing
  static Future<void> clearCredentials({bool keepEmail = false}) async {
    if (keepEmail) {
      // Save the email before clearing
      final email = await getUserEmail();
      final userId = await getUserId();
      final token = await getToken();
      final uuid = await getUuid();
      final displayName = await getDisplayName(); // Preserve display name too
      
      // Clear everything
      await _storage.deleteAll();
      
      // Restore the important values
      if (email != null) await saveUserEmail(email);
      if (userId != null) await saveUserId(userId);
      if (token != null) await saveToken(token);
      if (uuid != null) await saveUuid(uuid);
      if (displayName != null) await saveDisplayName(displayName);
      
    } else {
      // Clear everything
      await _storage.deleteAll();
    }
  }
  
  // UUID methods
  static Future<void> saveUuid(String uuid) async {
    await _storage.write(key: _uuidKey, value: uuid);
  }

  static Future<String?> getUuid() async {
    try {
      final uuid = await _storage.read(key: _uuidKey);
      return uuid;
    } catch (e) {
      return null;
    }
  }
  
  // Debug method to print all stored values
  static Future<void> debugPrintAllStoredValues() async {
    try {
      final keys = await _storage.readAll();
      // debugPrint('========== SECURE STORAGE DEBUG ==========');
      // debugPrint('Total items in secure storage: ${keys.length}');
      
      for (var entry in keys.entries) {
        String value = entry.value;
        // Mask password in debug output
        if (entry.key == _passwordKey) {
          value = '*****';
        }
        // Truncate long values like tokens
        else if (value.length > 20) {
          value = '${value.substring(0, 20)}...';
        }
        debugPrint('${entry.key}: $value');
      }
      
      // debugPrint('========== END SECURE STORAGE DEBUG ==========');
    } catch (e) {
      // debugPrint('Error in debugPrintAllStoredValues: $e');
    }
  }

  // Generic storage methods
  static Future<void> saveValue(String key, String value) async {
    await _storage.write(key: key, value: value);
  }

  static Future<String?> getValue(String key) async {
    return await _storage.read(key: key);
  }

  static Future<void> removeValue(String key) async {
    await _storage.delete(key: key);
  }
  
  // TIMESTAMP TRACKING METHODS
  
  /// Saves the timestamp of the last profile update
  static Future<void> saveLastProfileUpdateTime(String timestamp) async {
    await _storage.write(key: _lastProfileUpdateKey, value: timestamp);
  }
  
  /// Gets the timestamp of the last profile update
  static Future<String?> getLastProfileUpdateTime() async {
    try {
      final timestamp = await _storage.read(key: _lastProfileUpdateKey);
      return timestamp;
    } catch (e) {
      return null;
    }
  }
  
  /// Saves the timestamp of the last dashboard data load
  static Future<void> saveLastDashboardLoadTime(String timestamp) async {
    await _storage.write(key: _lastDashboardLoadKey, value: timestamp);
  }
  
  /// Gets the timestamp of the last dashboard data load
  static Future<String?> getLastDashboardLoadTime() async {
    try {
      final timestamp = await _storage.read(key: _lastDashboardLoadKey);
      return timestamp;
    } catch (e) {
      return null;
    }
  }
  
  /// Saves the timestamp of the last login
  static Future<void> saveLastLoginTime(String timestamp) async {
    await _storage.write(key: _lastLoginKey, value: timestamp);
  }
  
  /// Gets the timestamp of the last login
  static Future<String?> getLastLoginTime() async {
    try {
      final timestamp = await _storage.read(key: _lastLoginKey);
      return timestamp;
    } catch (e) {
      return null;
    }
  }
  
  /// Checks if profile has been updated since dashboard was last loaded
  static Future<bool> doesDashboardNeedRefresh() async {
    try {
      final lastUpdateTime = await getLastProfileUpdateTime();
      final lastLoadTime = await getLastDashboardLoadTime();
      
      // If either value is missing, refresh to be safe
      if (lastUpdateTime == null || lastLoadTime == null) {
        return true;
      }
      
      // Parse timestamps and compare
      final updateDateTime = DateTime.parse(lastUpdateTime);
      final loadDateTime = DateTime.parse(lastLoadTime);
      
      // If profile was updated after dashboard was loaded, refresh is needed
      return updateDateTime.isAfter(loadDateTime);
    } catch (e) {
      return true; // Refresh to be safe if there's an error
    }
  }
  
  /// Check if auth token might need refresh based on last login time
  /// Returns true if login was more than [hours] ago
  static Future<bool> isAuthenticationAged({int hours = 24}) async {
    try {
      final lastLoginTime = await getLastLoginTime();
      if (lastLoginTime == null) return true;
      
      final loginDateTime = DateTime.parse(lastLoginTime);
      final now = DateTime.now();
      
      // Check if login was more than specified hours ago
      return now.difference(loginDateTime).inHours > hours;
    } catch (e) {
      return true; // Assume authentication is aged if there's an error
    }
  }
}




















// import 'package:flutter/material.dart';
// import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// class SecureStorageService {
//   static const _storage = FlutterSecureStorage();
//   static const _emailKey = 'user_email';
//   static const _passwordKey = 'user_password';
//   static const _tokenKey = 'auth_token';
//   static const _userIdKey = 'user_id'; 
//   static const _uuidKey = 'attendance_uuid';
  
//   // Constants for timestamp tracking
//   static const _lastProfileUpdateKey = 'last_profile_update';
//   static const _lastDashboardLoadKey = 'last_dashboard_load';
//   static const _lastLoginKey = 'last_login';

//   // Email methods
//   static Future<void> saveUserEmail(String email) async {
//     await _storage.write(key: _emailKey, value: email);
//     debugPrint('User email saved: $email');
//   }

//   static Future<String?> getUserEmail() async {
//     try {
//       final email = await _storage.read(key: _emailKey);
//       // debugPrint('Retrieved email from storage: $email');
//       return email;
//     } catch (e) {
//       // debugPrint('Error retrieving email: $e');
//       return null;
//     }
//   }
  
//   // Password methods
//   static Future<void> saveUserPassword(String password) async {
//     await _storage.write(key: _passwordKey, value: password);
//     // debugPrint('User password saved (value not shown for security)');
//   }

//   static Future<String?> getUserPassword() async {
//     try {
//       final password = await _storage.read(key: _passwordKey);
//       return password;
//     } catch (e) {
//       // debugPrint('Error retrieving password: $e');
//       return null;
//     }
//   }
  
//   static Future<void> removeUserPassword() async {
//     try {
//       await _storage.delete(key: _passwordKey);
//       // debugPrint('User password removed from secure storage');
//     } catch (e) {
//       // debugPrint('Error removing password: $e');
//     }
//   }

//   // Combined credential methods
//   static Future<void> saveUserCredentials(String email, String password) async {
//     await _storage.write(key: _emailKey, value: email);
//     await _storage.write(key: _passwordKey, value: password);
//     // debugPrint('User credentials saved');
    
//     // Update last login time whenever credentials are saved
//     await saveLastLoginTime(DateTime.now().toIso8601String());
//   }

//   // User ID methods
//   static Future<void> saveUserId(String userId) async {
//     await _storage.write(key: _userIdKey, value: userId);
//     // debugPrint('User ID saved to secure storage: $userId');
//   }

//   static Future<String?> getUserId() async {
//     try {
//       final userId = await _storage.read(key: _userIdKey);
//       // debugPrint('Retrieved user ID from storage: $userId');
//       return userId;
//     } catch (e) {
//       // debugPrint('Error retrieving user ID: $e');
//       return null;
//     }
//   }

//   // Token handling
//   static Future<void> saveToken(String token) async {
//     await _storage.write(key: _tokenKey, value: token);
//     // debugPrint('Auth token saved');
//   }

//   static Future<String?> getToken() async {
//     try {
//       final token = await _storage.read(key: _tokenKey);
//       // debugPrint('Auth token retrieved: ${token != null ? 'exists' : 'null'}');
//       return token;
//     } catch (e) {
//       // debugPrint('Error retrieving token: $e');
//       return null;
//     }
//   }

//   // Credential clearing
//   static Future<void> clearCredentials({bool keepEmail = false}) async {
//     if (keepEmail) {
//       // Save the email before clearing
//       final email = await getUserEmail();
//       final userId = await getUserId();
//       final token = await getToken();
//       final uuid = await getUuid();
      
//       // Clear everything
//       await _storage.deleteAll();
      
//       // Restore the important values
//       if (email != null) await saveUserEmail(email);
//       if (userId != null) await saveUserId(userId);
//       if (token != null) await saveToken(token);
//       if (uuid != null) await saveUuid(uuid);
      
//       // debugPrint('Cleared credentials but kept email and session data');
//     } else {
//       // Clear everything
//       await _storage.deleteAll();
//       // debugPrint('All secure storage data cleared');
//     }
//   }
  
//   // UUID methods
//   static Future<void> saveUuid(String uuid) async {
//     await _storage.write(key: _uuidKey, value: uuid);
//     // debugPrint('UUID saved to secure storage: $uuid');
//   }

//   static Future<String?> getUuid() async {
//     try {
//       final uuid = await _storage.read(key: _uuidKey);
//       // debugPrint('Retrieved UUID from storage: $uuid');
//       return uuid;
//     } catch (e) {
//       // debugPrint('Error retrieving UUID: $e');
//       return null;
//     }
//   }
  
//   // Debug method to print all stored values
//   static Future<void> debugPrintAllStoredValues() async {
//     try {
//       final keys = await _storage.readAll();
//       // debugPrint('========== SECURE STORAGE DEBUG ==========');
//       // debugPrint('Total items in secure storage: ${keys.length}');
      
//       for (var entry in keys.entries) {
//         String value = entry.value;
//         // Mask password in debug output
//         if (entry.key == _passwordKey) {
//           value = '*****';
//         }
//         // Truncate long values like tokens
//         else if (value.length > 20) {
//           value = '${value.substring(0, 20)}...';
//         }
//         // debugPrint('${entry.key}: $value');
//       }
      
//       // // Specifically check for user ID and email
//       // final userId = await getUserId();
//       // debugPrint('User ID specifically: $userId');
      
//       // final email = await getUserEmail();
//       // debugPrint('Email specifically: $email');
      
//       // debugPrint('========== END SECURE STORAGE DEBUG ==========');
//     } catch (e) {
//       // debugPrint('Error in debugPrintAllStoredValues: $e');
//     }
//   }

//   // Generic storage methods
//   static Future<void> saveValue(String key, String value) async {
//     await _storage.write(key: key, value: value);
//   }

//   static Future<String?> getValue(String key) async {
//     return await _storage.read(key: key);
//   }

//   static Future<void> removeValue(String key) async {
//     await _storage.delete(key: key);
//   }
  
//   // TIMESTAMP TRACKING METHODS
  
//   /// Saves the timestamp of the last profile update
//   static Future<void> saveLastProfileUpdateTime(String timestamp) async {
//     await _storage.write(key: _lastProfileUpdateKey, value: timestamp);
//     // debugPrint('Profile update timestamp saved: $timestamp');
//   }
  
//   /// Gets the timestamp of the last profile update
//   static Future<String?> getLastProfileUpdateTime() async {
//     try {
//       final timestamp = await _storage.read(key: _lastProfileUpdateKey);
//       return timestamp;
//     } catch (e) {
//       // debugPrint('Error retrieving profile update timestamp: $e');
//       return null;
//     }
//   }
  
//   /// Saves the timestamp of the last dashboard data load
//   static Future<void> saveLastDashboardLoadTime(String timestamp) async {
//     await _storage.write(key: _lastDashboardLoadKey, value: timestamp);
//     // debugPrint('Dashboard load timestamp saved: $timestamp');
//   }
  
//   /// Gets the timestamp of the last dashboard data load
//   static Future<String?> getLastDashboardLoadTime() async {
//     try {
//       final timestamp = await _storage.read(key: _lastDashboardLoadKey);
//       return timestamp;
//     } catch (e) {
//       // debugPrint('Error retrieving dashboard load timestamp: $e');
//       return null;
//     }
//   }
  
//   /// Saves the timestamp of the last login
//   static Future<void> saveLastLoginTime(String timestamp) async {
//     await _storage.write(key: _lastLoginKey, value: timestamp);
//     // debugPrint('Login timestamp saved: $timestamp');
//   }
  
//   /// Gets the timestamp of the last login
//   static Future<String?> getLastLoginTime() async {
//     try {
//       final timestamp = await _storage.read(key: _lastLoginKey);
//       return timestamp;
//     } catch (e) {
//       // debugPrint('Error retrieving login timestamp: $e');
//       return null;
//     }
//   }
  
//   /// Checks if profile has been updated since dashboard was last loaded
//   static Future<bool> doesDashboardNeedRefresh() async {
//     try {
//       final lastUpdateTime = await getLastProfileUpdateTime();
//       final lastLoadTime = await getLastDashboardLoadTime();
      
//       // If either value is missing, refresh to be safe
//       if (lastUpdateTime == null || lastLoadTime == null) {
//         return true;
//       }
      
//       // Parse timestamps and compare
//       final updateDateTime = DateTime.parse(lastUpdateTime);
//       final loadDateTime = DateTime.parse(lastLoadTime);
      
//       // If profile was updated after dashboard was loaded, refresh is needed
//       return updateDateTime.isAfter(loadDateTime);
//     } catch (e) {
//       // debugPrint('Error checking if dashboard needs refresh: $e');
//       return true; // Refresh to be safe if there's an error
//     }
//   }
  
//   /// Check if auth token might need refresh based on last login time
//   /// Returns true if login was more than [hours] ago
//   static Future<bool> isAuthenticationAged({int hours = 24}) async {
//     try {
//       final lastLoginTime = await getLastLoginTime();
//       if (lastLoginTime == null) return true;
      
//       final loginDateTime = DateTime.parse(lastLoginTime);
//       final now = DateTime.now();
      
//       // Check if login was more than specified hours ago
//       return now.difference(loginDateTime).inHours > hours;
//     } catch (e) {
//       // debugPrint('Error checking auth age: $e');
//       return true; // Assume authentication is aged if there's an error
//     }
//   }
// }













// // import 'package:flutter/material.dart';
// // import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// // class SecureStorageService {
// //   static const _storage = FlutterSecureStorage();
// //   static const _emailKey = 'user_email';
// //   static const _passwordKey = 'user_password';
// //   static const _tokenKey = 'auth_token';
// //   static const _userIdKey = 'user_id'; 
// //   static const _uuidKey = 'attendance_uuid';

// //   static Future<void> saveUserEmail(String email) async {
// //     await _storage.write(key: _emailKey, value: email);
// //     debugPrint('User email saved: $email');
// //   }

// //   static Future<String?> getUserEmail() async {
// //     try {
// //       final email = await _storage.read(key: _emailKey);
// //       debugPrint('Retrieved email from storage: $email');
// //       return email;
// //     } catch (e) {
// //       debugPrint('Error retrieving email: $e');
// //       return null;
// //     }
// //   }
  
// //   static Future<void> saveUserPassword(String password) async {
// //     await _storage.write(key: _passwordKey, value: password);
// //     debugPrint('User password saved (value not shown for security)');
// //   }

// //   static Future<String?> getUserPassword() async {
// //     try {
// //       return await _storage.read(key: _passwordKey);
// //     } catch (e) {
// //       debugPrint('Error retrieving password: $e');
// //       return null;
// //     }
// //   }
  
// //   // New method to remove just the password
// //   static Future<void> removeUserPassword() async {
// //     try {
// //       await _storage.delete(key: _passwordKey);
// //       debugPrint('User password removed from secure storage');
// //     } catch (e) {
// //       debugPrint('Error removing password: $e');
// //     }
// //   }

// //   static Future<void> saveUserCredentials(String email, String password) async {
// //     await _storage.write(key: _emailKey, value: email);
// //     await _storage.write(key: _passwordKey, value: password);
// //     debugPrint('User credentials saved');
// //   }

// //   // User ID methods
// //   static Future<void> saveUserId(String userId) async {
// //     await _storage.write(key: _userIdKey, value: userId);
// //     debugPrint('User ID saved to secure storage: $userId');
// //   }

// //   static Future<String?> getUserId() async {
// //     try {
// //       final userId = await _storage.read(key: _userIdKey);
// //       debugPrint('Retrieved user ID from storage: $userId');
// //       return userId;
// //     } catch (e) {
// //       debugPrint('Error retrieving user ID: $e');
// //       return null;
// //     }
// //   }

// //   // Token handling
// //   static Future<void> saveToken(String token) async {
// //     await _storage.write(key: _tokenKey, value: token);
// //     debugPrint('Auth token saved');
// //   }

// //   static Future<String?> getToken() async {
// //     try {
// //       final token = await _storage.read(key: _tokenKey);
// //       debugPrint('Auth token retrieved: ${token != null ? 'exists' : 'null'}');
// //       return token;
// //     } catch (e) {
// //       debugPrint('Error retrieving token: $e');
// //       return null;
// //     }
// //   }

// //   // Modified to be more selective - options to clear specific items
// //   static Future<void> clearCredentials({bool keepEmail = false}) async {
// //     if (keepEmail) {
// //       // Save the email before clearing
// //       final email = await getUserEmail();
// //       final userId = await getUserId();
// //       final token = await getToken();
// //       final uuid = await getUuid();
      
// //       // Clear everything
// //       await _storage.deleteAll();
      
// //       // Restore the important values
// //       if (email != null) await saveUserEmail(email);
// //       if (userId != null) await saveUserId(userId);
// //       if (token != null) await saveToken(token);
// //       if (uuid != null) await saveUuid(uuid);
      
// //       debugPrint('Cleared credentials but kept email and session data');
// //     } else {
// //       // Clear everything
// //       await _storage.deleteAll();
// //       debugPrint('All secure storage data cleared');
// //     }
// //   }
  
// //   // UUID methods
// //   static Future<void> saveUuid(String uuid) async {
// //     await _storage.write(key: _uuidKey, value: uuid);
// //     debugPrint('UUID saved to secure storage: $uuid');
// //   }

// //   static Future<String?> getUuid() async {
// //     try {
// //       final uuid = await _storage.read(key: _uuidKey);
// //       debugPrint('Retrieved UUID from storage: $uuid');
// //       return uuid;
// //     } catch (e) {
// //       debugPrint('Error retrieving UUID: $e');
// //       return null;
// //     }
// //   }
  
// //   // Debug method to print all stored values
// //   static Future<void> debugPrintAllStoredValues() async {
// //     try {
// //       final keys = await _storage.readAll();
// //       debugPrint('========== SECURE STORAGE DEBUG ==========');
// //       debugPrint('Total items in secure storage: ${keys.length}');
      
// //       for (var entry in keys.entries) {
// //         String value = entry.value;
// //         // Truncate long values like tokens
// //         if (value.length > 20) {
// //           value = '${value.substring(0, 20)}...';
// //         }
// //         debugPrint('${entry.key}: $value');
// //       }
      
// //       // Specifically check for user ID and email
// //       final userId = await getUserId();
// //       debugPrint('User ID specifically: $userId');
      
// //       final email = await getUserEmail();
// //       debugPrint('Email specifically: $email');
      
// //       debugPrint('========== END SECURE STORAGE DEBUG ==========');
// //     } catch (e) {
// //       debugPrint('Error in debugPrintAllStoredValues: $e');
// //     }
// //   }

// //   // Add these methods to your existing SecureStorageService class

// // static Future<void> saveValue(String key, String value) async {
// //   final storage = FlutterSecureStorage();
// //   await storage.write(key: key, value: value);
// // }

// // static Future<String?> getValue(String key) async {
// //   final storage = FlutterSecureStorage();
// //   return await storage.read(key: key);
// // }

// // static Future<void> removeValue(String key) async {
// //   final storage = FlutterSecureStorage();
// //   await storage.delete(key: key);
// // }

// // }















// // import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// // class SecureStorageService {
// //   static const _storage = FlutterSecureStorage();
// //   static const _emailKey = 'user_email';
// //   static const _passwordKey = 'user_password';
// //   static const _tokenKey = 'auth_token'; // New key for token

// //   static Future<void> saveUserEmail(String email) async {
// //     await _storage.write(key: _emailKey, value: email);
// //   }

// //   static Future<String?> getUserEmail() async {
// //     return await _storage.read(key: _emailKey);
// //   }
  
// //   static Future<void> saveUserPassword(String password) async {
// //     await _storage.write(key: _passwordKey, value: password);
// //   }

// //   static Future<String?> getUserPassword() async {
// //     return await _storage.read(key: _passwordKey);
// //   }

// //   static Future<void> saveUserCredentials(String email, String password) async {
// //     await _storage.write(key: _emailKey, value: email);
// //     await _storage.write(key: _passwordKey, value: password);
// //   }

// //   // New methods for token handling
// //   static Future<void> saveToken(String token) async {
// //     await _storage.write(key: _tokenKey, value: token);
// //   }

// //   static Future<String?> getToken() async {
// //     return await _storage.read(key: _tokenKey);
// //   }

// //   static Future<void> clearCredentials() async {
// //     await _storage.deleteAll();
// //   }
// // }













// // import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// // class SecureStorageService {
// //   static const _storage = FlutterSecureStorage();
// //   static const _emailKey = 'user_email';
// //   static const _passwordKey = 'user_password'; // New key for password

// //   static Future<void> saveUserEmail(String email) async {
// //     await _storage.write(key: _emailKey, value: email);
// //   }

// //   static Future<String?> getUserEmail() async {
// //     return await _storage.read(key: _emailKey);
// //   }
  
// //   // New methods for password handling
// //   static Future<void> saveUserPassword(String password) async {
// //     await _storage.write(key: _passwordKey, value: password);
// //   }

// //   static Future<String?> getUserPassword() async {
// //     return await _storage.read(key: _passwordKey);
// //   }

// //   // Combined method to save both credentials at once
// //   static Future<void> saveUserCredentials(String email, String password) async {
// //     await _storage.write(key: _emailKey, value: email);
// //     await _storage.write(key: _passwordKey, value: password);
// //   }

// //   static Future<void> clearCredentials() async {
// //     await _storage.deleteAll();
// //   }
// // }
