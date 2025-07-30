// presentation/bloc/membershipcard_state.dart
import 'package:ems/src/features/extratech_oval/membership/domain/entities/membership_entity.dart';
import 'package:ems/src/features/extratech_oval/membership/domain/entities/membership_type_entity.dart';

abstract class MembershipState {
  const MembershipState();
}

class MembershipInitial extends MembershipState {
  const MembershipInitial();
}

class MembershipLoading extends MembershipState {
  const MembershipLoading();
}

class MembershipLoaded extends MembershipState {
  final MembershipEntity membership;
  final List<MembershipTypeEntity> membershipTypes;
  final String? signatureUrl;

  const MembershipLoaded({
    required this.membership,
    this.membershipTypes = const [],
    this.signatureUrl,
  });
}

class MembershipError extends MembershipState {
  final String message;

  const MembershipError(this.message);
}

class MembershipDownloading extends MembershipState {
  final double progress;

  const MembershipDownloading(this.progress);
}

class MembershipDownloadSuccess extends MembershipState {
  final String message;

  const MembershipDownloadSuccess(this.message);
}

class MembershipDownloadError extends MembershipState {
  final String message;

  const MembershipDownloadError(this.message);
}