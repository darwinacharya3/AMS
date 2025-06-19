import 'package:ems/services/secure_storage_service.dart';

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
}

class UserService {
  // Get user info from secure storage only (no API calls)
  static Future<UserModel?> getCurrentUser() async {
    try {
      // Get user data from secure storage
      final firstName = await SecureStorageService.getUserFirstName() ?? '';
      final lastName = await SecureStorageService.getUserLastName() ?? '';
      final email = await SecureStorageService.getUserEmail() ?? '';
      final userId = await SecureStorageService.getUserId() ?? 'local-id';
      
      // Construct display name from first name and last name
      final displayName = [firstName, lastName]
          .where((part) => part.isNotEmpty)
          .join(' ');
      
      // If we have a name, return the user model
      if (displayName.isNotEmpty) {
        return UserModel(
          id: userId,
          name: displayName,
          email: email,
          profileImage: null,
          role: 'user',
        );
      }
      
      // If no name is found, use email username part or return null
      if (email.isNotEmpty) {
        final username = email.split('@')[0];
        return UserModel(
          id: userId,
          name: username,
          email: email,
          profileImage: null,
          role: 'user',
        );
      }
      
      // No user data available
      return null;
    } catch (e) {
      print('Error retrieving user info from storage: $e');
      return null;
    }
  }
}