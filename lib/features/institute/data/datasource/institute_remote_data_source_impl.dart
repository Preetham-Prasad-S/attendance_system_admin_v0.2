import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/error/app_exception.dart';
import '../models/institute_model.dart';
import 'institute_remote_data_source.dart';

class InstituteRemoteDataSourceImpl implements InstituteRemoteDataSource {
  const InstituteRemoteDataSourceImpl({required this.client});

  final SupabaseClient client;

  @override
  Future<List<InstituteModel>> getInstitutes() async {
    try {
      final response = await client.from('institute').select();

      if (response.isEmpty) {
        return [];
      }

      final institutes =
          (response as List)
              .map(
                (json) => InstituteModel.fromJson(json as Map<String, dynamic>),
              )
              .toList()
            ..sort(
              (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
            );

      return institutes;
    } catch (error) {
      throw AppAuthException(message: error.toString());
    }
  }

  @override
  Future<InstituteModel?> getInstituteByKey(String instituteId) async {
    try {
      final response = await client
          .from('institute')
          .select()
          .eq('institute_id', instituteId)
          .maybeSingle();

      if (response == null) return null;

      return InstituteModel.fromJson(response);
    } catch (error) {
      throw AppAuthException(message: error.toString());
    }
  }
}
