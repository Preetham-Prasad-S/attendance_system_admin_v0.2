import 'package:fpdart/fpdart.dart';

import '../../../../core/error/app_failure.dart';
import '../../domain/entity/institute_entity.dart';
import '../../domain/repository/institute_repository.dart';
import '../datasource/institute_remote_data_source.dart';

class InstituteRepositoryImpl implements InstituteRepository {
  const InstituteRepositoryImpl({required this.remoteDataSource});

  final InstituteRemoteDataSource remoteDataSource;

  @override
  Future<Either<AppFailure, List<InstituteEntity>>> getInstitutes() async {
    try {
      final result = await remoteDataSource.getInstitutes();

      return Right(result.map(InstituteEntity.fromModel).toList());
    } catch (error) {
      return Left(AppAuthFailure(message: error.toString()));
    }
  }

  @override
  Future<Either<AppFailure, InstituteEntity?>> getInstituteByKey(
    String instituteId,
  ) async {
    try {
      final result = await remoteDataSource.getInstituteByKey(instituteId);

      if (result == null) return const Right(null);

      return Right(InstituteEntity.fromModel(result));
    } catch (error) {
      return Left(AppAuthFailure(message: error.toString()));
    }
  }
}
