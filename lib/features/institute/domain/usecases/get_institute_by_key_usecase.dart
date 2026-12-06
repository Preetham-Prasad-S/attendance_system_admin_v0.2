import 'package:fpdart/fpdart.dart';

import '../../../../core/error/app_failure.dart';
import '../../../../core/usecase/usecase.dart';
import '../entity/institute_entity.dart';
import '../repository/institute_repository.dart';

class GetInstituteByKeyUseCase extends Usecase<InstituteEntity?, String> {
  const GetInstituteByKeyUseCase({required this.repository});

  final InstituteRepository repository;

  @override
  Future<Either<AppFailure, InstituteEntity?>> call(String instituteId) =>
      repository.getInstituteByKey(instituteId);
}
