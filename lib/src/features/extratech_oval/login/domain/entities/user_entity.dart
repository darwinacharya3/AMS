// lib/src/features/extratech_oval/login/domain/entities/user_entity.dart

import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String? userId;
  final String email;
  final String? firstName;
  final String? lastName;
  final String? displayName;
  final String? photoUrl;
  final String token;

  const UserEntity({
    this.userId,
    required this.email,
    this.firstName,
    this.lastName,
    this.displayName,
    this.photoUrl,
    required this.token,
  });

  @override
  List<Object?> get props => [
    userId,
    email,
    firstName,
    lastName,
    displayName,
    photoUrl,
    token,
  ];

  UserEntity copyWith({
    String? userId,
    String? email,
    String? firstName,
    String? lastName,
    String? displayName,
    String? photoUrl,
    String? token,
  }) {
    return UserEntity(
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