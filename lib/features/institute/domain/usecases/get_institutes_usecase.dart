import 'package:fpdart/fpdart.dart';

import '../../../../core/error/app_failure.dart';
import '../../../../core/usecase/no_params.dart';
import '../../../../core/usecase/usecase.dart';
import '../entity/institute_entity.dart';
import '../repository/institute_repository.dart';

class GetInstitutesUseCase extends Usecase<List<InstituteEntity>, NoParams> {
  const GetInstitutesUseCase({required this.repository});

  final InstituteRepository repository;

  @override
  Future<Either<AppFailure, List<InstituteEntity>>> call(NoParams params) =>
      repository.getInstitutes();
}
