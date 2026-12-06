import 'package:fpdart/fpdart.dart';

import '../../../../core/error/app_failure.dart';
import '../datasource/staff_remote_data_source.dart';
import '../../domain/entity/staff_entity.dart';
import '../../domain/repository/staff_repository.dart';

class StaffRepositoryImpl implements StaffRepository {
  const StaffRepositoryImpl({required this.remoteDataSource});

  final StaffRemoteDataSource remoteDataSource;

  @override
  Future<Either<AppFailure, List<StaffEntity>>> getStaff({
    String? instituteId,
  }) async {
    try {
      final result = await remoteDataSource.getStaff(instituteId: instituteId);
      return Right(
        result.map((model) => StaffEntity.fromModel(model)).toList(),
      );
    } catch (error) {
      return Left(AppAuthFailure(message: error.toString()));
    }
  }

  @override
  Future<Either<AppFailure, StaffEntity?>> getStaffById(String id) async {
    try {
      final result = await remoteDataSource.getStaffById(id);

      if (result == null) return const Right(null);

      return Right(StaffEntity.fromModel(result));
    } catch (error) {
      return Left(AppAuthFailure(message: error.toString()));
    }
  }

  @override
  Future<Either<AppFailure, StaffEntity?>> getStaffByIdentifier(
    String identifier,
  ) async {
    try {
      final result = await remoteDataSource.getStaffByIdentifier(identifier);

      if (result == null) return const Right(null);

      return Right(StaffEntity.fromModel(result));
    } catch (error) {
      return Left(AppAuthFailure(message: error.toString()));
    }
  }

  @override
  Future<Either<AppFailure, StaffEntity>> linkUserToStaff({
    required String staffId,
    required String userId,
  }) async {
    try {
      final result = await remoteDataSource.linkUserToStaff(
        staffId: staffId,
        userId: userId,
      );

      return Right(StaffEntity.fromModel(result));
    } catch (error) {
      return Left(AppAuthFailure(message: error.toString()));
    }
  }

  @override
  Future<Either<AppFailure, StaffEntity>> createStaff(StaffEntity staff) async {
    try {
      final result = await remoteDataSource.createStaff(staff.toModel());
      return Right(StaffEntity.fromModel(result));
    } catch (error) {
      return Left(AppAuthFailure(message: error.toString()));
    }
  }

  @override
  Future<Either<AppFailure, StaffEntity>> updateStaff(StaffEntity staff) async {
    try {
      final result = await remoteDataSource.updateStaff(staff.toModel());
      return Right(StaffEntity.fromModel(result));
    } catch (error) {
      return Left(AppAuthFailure(message: error.toString()));
    }
  }

  @override
  Future<Either<AppFailure, void>> deleteStaff(String id) async {
    try {
      await remoteDataSource.deleteStaff(id);
      return const Right(null);
    } catch (error) {
      return Left(AppAuthFailure(message: error.toString()));
    }
  }
}
