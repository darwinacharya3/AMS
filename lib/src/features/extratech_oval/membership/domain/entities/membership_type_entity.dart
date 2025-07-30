// lib/src/features/extratech_oval/membership/domain/entities/membership_type_entity.dart
class MembershipTypeEntity {
  final String id;
  final String name;
  final String? description;
  final String? price;
  final String? duration;
  final bool isActive;

  const MembershipTypeEntity({
    required this.id,
    required this.name,
    this.description,
    this.price,
    this.duration,
    this.isActive = true,
  });
}













// // domain/entities/membership_type_entity.dart
// class MembershipTypeEntity {
//   final int id;
//   final String type;
//   final String? description;

//   const MembershipTypeEntity({
//     required this.id,
//     required this.type,
//     this.description,
//   });
// }