import 'package:fpdart/fpdart.dart';

import '../../../../core/error/app_failure.dart';
import '../entity/institute_entity.dart';

abstract interface class InstituteRepository {
  Future<Either<AppFailure, List<InstituteEntity>>> getInstitutes();

  Future<Either<AppFailure, InstituteEntity?>> getInstituteByKey(
    String instituteId,
  );
}
