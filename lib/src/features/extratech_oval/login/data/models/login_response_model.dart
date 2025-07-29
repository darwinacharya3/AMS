// lib/src/features/extratech_oval/login/data/models/login_response_model.dart

import 'user_model.dart';

class LoginResponseModel {
  final String token;
  final UserModel? user;
  final Map<String, dynamic>? membershipCard;

  const LoginResponseModel({
    required this.token,
    this.user,
    this.membershipCard,
  });

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) {
    UserModel? user;
    
    // Create user from membershipCard if available
    if (json['membershipCard'] != null && json['membershipCard'] is Map<String, dynamic>) {
      final membershipCard = json['membershipCard'] as Map<String, dynamic>;
      user = UserModel(
        userId: membershipCard['user_id']?.toString(),
        email: membershipCard['email'] ?? '',
        firstName: membershipCard['first_name']?.toString(),
        lastName: membershipCard['last_name']?.toString(),
        displayName: membershipCard['name']?.toString(),
        photoUrl: membershipCard['photo_url']?.toString(),
        token: json['token'] ?? '',
      );
    }

    return LoginResponseModel(
      token: json['token'] ?? '',
      user: user,
      membershipCard: json['membershipCard'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'token': token,
      'user': user?.toJson(),
      'membershipCard': membershipCard,
    };
  }
}