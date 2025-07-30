// lib/src/features/extratech_oval/membership/data/models/membership_type_model.dart
import 'package:ems/src/features/extratech_oval/membership/domain/entities/membership_type_entity.dart';

class MembershipTypeModel extends MembershipTypeEntity {
  const MembershipTypeModel({
    required super.id,
    required super.name,
    super.description,
    super.price,
    super.duration,
    super.isActive,
  });

  factory MembershipTypeModel.fromJson(Map<String, dynamic> json) {
    return MembershipTypeModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString(),
      price: json['price']?.toString(),
      duration: json['duration']?.toString(),
      isActive: json['is_active'] == 1 || json['is_active'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'duration': duration,
      'is_active': isActive,
    };
  }
}







// // data/models/membership_type_model.dart
// import 'package:ems/src/features/extratech_oval/membership/domain/entities/membership_type_entity.dart';

// class MembershipTypeModel extends MembershipTypeEntity {
//   const MembershipTypeModel({
//     required super.id,
//     required super.type,
//     super.description,
//   });

//   factory MembershipTypeModel.fromJson(Map<String, dynamic> json) {
//     return MembershipTypeModel(
//       id: json['id'] ?? 0,
//       type: json['type']?.toString() ?? '',
//       description: json['description']?.toString(),
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'id': id,
//       'type': type,
//       'description': description,
//     };
//   }
// }