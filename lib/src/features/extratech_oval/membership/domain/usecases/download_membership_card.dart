
// domain/usecases/download_membership_card.dart
import 'package:dartz/dartz.dart';
import '../entities/membership_entity.dart';
import '../repositories/membership_repository.dart';
import'package:ems/src/core/errors/failures.dart';

class DownloadMembershipCard {
  final MembershipRepository repository;

  DownloadMembershipCard(this.repository);

  Future<Either<Failure, String>> call(MembershipEntity membership) async {
    return await repository.downloadMembershipCard(membership);
  }
}