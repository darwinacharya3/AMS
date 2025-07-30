// lib/src/features/extratech_oval/login/data/models/user_model.dart

import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    super.userId,
    required super.email,
    super.firstName,
    super.lastName,
    super.displayName,
    super.photoUrl,
    required super.token,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: json['user_id']?.toString(),
      email: json['email'] ?? '',
      firstName: json['first_name']?.toString(),
      lastName: json['last_name']?.toString(),
      displayName: json['name']?.toString(),
      photoUrl: json['photo_url']?.toString(),
      token: json['token'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'email': email,
      'first_name': firstName,
      'last_name': lastName,
      'name': displayName,
      'photo_url': photoUrl,
      'token': token,
    };
  }

  factory UserModel.fromEntity(UserEntity entity) {
    return UserModel(
      userId: entity.userId,
      email: entity.email,
      firstName: entity.firstName,
      lastName: entity.lastName,
      displayName: entity.displayName,
      photoUrl: entity.photoUrl,
      token: entity.token,
    );
  }

  UserEntity toEntity() {
    return UserEntity(
      userId: userId,
      email: email,
      firstName: firstName,
      lastName: lastName,
      displayName: displayName,
      photoUrl: photoUrl,
      token: token,
    );
  }

  @override
  UserModel copyWith({
    String? userId,
    String? email,
    String? firstName,
    String? lastName,
    String? displayName,
    String? photoUrl,
    String? token,
  }) {
    return UserModel(
      userId: userId ?? this.userId,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      token: token ?? this.token,
    );
  }
}