// domain/usecases/refresh_membership_data.dart
import 'package:dartz/dartz.dart';
import '../entities/membership_entity.dart';
import '../repositories/membership_repository.dart';
import'package:ems/src/core/errors/failures.dart';

class RefreshMembershipData {
  final MembershipRepository repository;

  RefreshMembershipData(this.repository);

  Future<Either<Failure, MembershipEntity>> call() async {
    return await repository.refreshMembershipData();
  }
}