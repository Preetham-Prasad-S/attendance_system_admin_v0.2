import '../models/institute_model.dart';

abstract interface class InstituteRemoteDataSource {
  Future<List<InstituteModel>> getInstitutes();

  Future<InstituteModel?> getInstituteByKey(String instituteId);
}
