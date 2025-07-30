// domain/repositories/membership_repository.dart
import 'package:dartz/dartz.dart';
import '../entities/membership_entity.dart';
import '../entities/membership_type_entity.dart';
import'package:ems/src/core/errors/failures.dart';

abstract class MembershipRepository {
  Future<Either<Failure, MembershipEntity>> getMembershipDetails();
  Future<Either<Failure, List<MembershipTypeEntity>>> getMembershipTypes();
  Future<Either<Failure, String>> getSignatureImageUrl();
  Future<Either<Failure, String>> downloadMembershipCard(MembershipEntity membership);
  Future<Either<Failure, MembershipEntity>> refreshMembershipData();
}