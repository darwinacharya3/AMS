// domain/usecases/get_membership_details.dart
import 'package:dartz/dartz.dart';
import '../entities/membership_entity.dart';
import '../repositories/membership_repository.dart';
import'package:ems/src/core/errors/failures.dart';


class GetMembershipDetails {
  final MembershipRepository repository;

  GetMembershipDetails(this.repository);

  Future<Either<Failure, MembershipEntity>> call() async {
    return await repository.getMembershipDetails();
  }
}
