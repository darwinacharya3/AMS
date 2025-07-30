// lib/src/features/extratech_oval/membership/data/models/membership_model.dart
import 'package:ems/src/features/extratech_oval/membership/domain/entities/membership_entity.dart';

class MembershipModel extends MembershipEntity {
  const MembershipModel({
    super.id,
    super.name,
    super.email,
    super.phone,
    super.address,
    super.photoUrl,
    super.qrCode,
    super.qrCodeNo,
    required super.status,
    required super.isActive,
    required super.membershipCardStatus,
    super.startDate,
    super.expiryDate,
    required super.isLifetime,
    super.cardTypeId,
    super.cardType,
    super.memcardPath,
    super.qrcodePath,
    super.uuid,
    super.createdAt,
  });

  factory MembershipModel.fromJson(Map<String, dynamic> json) {
    final membershipCard = json['membershipCard'] as Map<String, dynamic>? ?? {};
    
    return MembershipModel(
      id: membershipCard['id']?.toString(),
      name: membershipCard['name']?.toString(),
      email: membershipCard['email']?.toString(),
      phone: membershipCard['phone']?.toString(),
      address: membershipCard['address']?.toString(),
      photoUrl: membershipCard['photo_url']?.toString(),
      qrCode: json['qr_code']?.toString(),
      qrCodeNo: membershipCard['qr_code_no']?.toString(),
      status: membershipCard['status'] ?? 0,
      isActive: (membershipCard['is_active'] ?? 0) == 1,
      membershipCardStatus: json['membershipCardStatus']?.toString() ?? "NO",
      startDate: membershipCard['start_date']?.toString(),
      expiryDate: membershipCard['expiry_date']?.toString(),
      isLifetime: (membershipCard['is_lifetime'] ?? 0) == 1,
      cardTypeId: membershipCard['card_type_id'],
      cardType: membershipCard['card_type']?.toString(),
      memcardPath: membershipCard['memcard_path']?.toString(),
      qrcodePath: membershipCard['qrcode_path']?.toString(),
      uuid: membershipCard['uuid']?.toString(),
      createdAt: membershipCard['created_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'membershipCard': {
        'id': id,
        'name': name,
        'email': email,
        'phone': phone,
        'address': address,
        'photo_url': photoUrl,
        'qr_code_no': qrCodeNo,
        'status': status,
        'is_active': isActive ? 1 : 0,
        'start_date': startDate,
        'expiry_date': expiryDate,
        'is_lifetime': isLifetime ? 1 : 0,
        'card_type_id': cardTypeId,
        'card_type': cardType,
        'memcard_path': memcardPath,
        'qrcode_path': qrcodePath,
        'uuid': uuid,
        'created_at': createdAt,
      },
      'qr_code': qrCode,
      'membershipCardStatus': membershipCardStatus,
    };
  }
}