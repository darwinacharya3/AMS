// presentation/bloc/membershipcard_event.dart
abstract class MembershipEvent {
  const MembershipEvent();
}

class LoadMembershipDetails extends MembershipEvent {
  const LoadMembershipDetails();
}

class RefreshMembershipData extends MembershipEvent {
  const RefreshMembershipData();
}

class DownloadMembershipCard extends MembershipEvent {
  const DownloadMembershipCard();
}

class LoadSignatureImage extends MembershipEvent {
  const LoadSignatureImage();
}