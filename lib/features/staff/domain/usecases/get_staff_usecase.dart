import 'package:fpdart/fpdart.dart';

import '../../../../core/error/app_failure.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entity/staff_entity.dart';
import '../repository/staff_repository.dart';

class GetStaffUseCase extends Usecase<List<StaffEntity>, GetStaffParams> {
  const GetStaffUseCase({required this.repository});

  final StaffRepository repository;

  @override
  Future<Either<AppFailure, List<StaffEntity>>> call(GetStaffParams params) =>
      repository.getStaff(instituteId: params.instituteId);
}

class GetStaffParams {
  const GetStaffParams({this.instituteId});

  /// When set, only staff belonging to this institute are returned.
  final String? instituteId;
}
