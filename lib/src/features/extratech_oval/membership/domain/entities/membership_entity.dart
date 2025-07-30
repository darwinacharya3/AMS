// domain/entities/membership_entity.dart
class MembershipEntity {
  final String? id;
  final String? name;
  final String? email;
  final String? phone;
  final String? address;
  final String? photoUrl;
  final String? qrCode;
  final String? qrCodeNo;
  final int status;
  final bool isActive;
  final String membershipCardStatus;
  final String? startDate;
  final String? expiryDate;
  final bool isLifetime;
  final int? cardTypeId;
  final String? cardType;
  final String? memcardPath;
  final String? qrcodePath;
  final String? uuid;
  final String? createdAt;

  const MembershipEntity({
    this.id,
    this.name,
    this.email,
    this.phone,
    this.address,
    this.photoUrl,
    this.qrCode,
    this.qrCodeNo,
    required this.status,
    required this.isActive,
    required this.membershipCardStatus,
    this.startDate,
    this.expiryDate,
    required this.isLifetime,
    this.cardTypeId,
    this.cardType,
    this.memcardPath,
    this.qrcodePath,
    this.uuid,
    this.createdAt,
  });

  bool get isApproved => status == 1 || status == 4;
  bool get hasActiveCard => membershipCardStatus.toUpperCase() == "YES" && isApproved;
}