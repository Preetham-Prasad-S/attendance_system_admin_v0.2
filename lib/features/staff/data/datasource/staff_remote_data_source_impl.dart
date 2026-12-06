import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/error/app_exception.dart';
import '../models/staff_model.dart';
import 'staff_remote_data_source.dart';

class StaffRemoteDataSourceImpl implements StaffRemoteDataSource {
  const StaffRemoteDataSourceImpl({required this.client});

  final SupabaseClient client;

  @override
  Future<List<StaffModel>> getStaff({String? instituteId}) async {
    try {
      final query = client.from('staff').select();
      final response = instituteId == null
          ? await query
          : await query.eq('institute_id', instituteId);

      if (response.isEmpty) {
        return [];
      }

      return (response as List)
          .map((json) => StaffModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (error) {
      throw AppAuthException(message: error.toString());
    }
  }

  @override
  Future<StaffModel?> getStaffById(String id) async {
    try {
      final response = await client
          .from('staff')
          .select()
          .eq('id', id)
          .maybeSingle();

      if (response == null) return null;

      return StaffModel.fromJson(response);
    } catch (error) {
      throw AppAuthException(message: error.toString());
    }
  }

  @override
  Future<StaffModel?> getStaffByIdentifier(String identifier) async {
    try {
      final byEmail = await client
          .from('staff')
          .select()
          .ilike('email', identifier)
          .maybeSingle();

      if (byEmail != null) {
        return StaffModel.fromJson(byEmail);
      }

      final byStaffId = await client
          .from('staff')
          .select()
          .ilike('staff_id', identifier)
          .maybeSingle();

      if (byStaffId == null) return null;

      return StaffModel.fromJson(byStaffId);
    } catch (error) {
      throw AppAuthException(message: error.toString());
    }
  }

  @override
  Future<StaffModel> linkUserToStaff({
    required String staffId,
    required String userId,
  }) async {
    try {
      final response = await client
          .from('staff')
          .update({'user_id': userId})
          .eq('id', staffId)
          .select()
          .single();

      return StaffModel.fromJson(response);
    } catch (error) {
      throw AppAuthException(message: error.toString());
    }
  }

  @override
  Future<StaffModel> createStaff(StaffModel staff) async {
    try {
      final response = await client
          .from('staff')
          .insert(staff.toJson())
          .select();

      if (response.isNotEmpty) {
        return StaffModel.fromJson(response.first);
      }

      throw const AppAuthException(message: 'Failed to create staff');
    } catch (error) {
      throw AppAuthException(message: error.toString());
    }
  }

  @override
  Future<StaffModel> updateStaff(StaffModel staff) async {
    try {
      final response = await client
          .from('staff')
          .update(staff.toJson())
          .eq('id', staff.id)
          .select();

      if (response.isNotEmpty) {
        return StaffModel.fromJson(response.first);
      }

      throw const AppAuthException(message: 'Failed to update staff');
    } catch (error) {
      throw AppAuthException(message: error.toString());
    }
  }

  @override
  Future<void> deleteStaff(String id) async {
    try {
      final response = await client
          .from('staff')
          .delete()
          .eq('id', id)
          .select();

      if (response.isEmpty) {
        throw const AppAuthException(message: 'Failed to delete staff');
      }
    } catch (error) {
      throw AppAuthException(message: error.toString());
    }
  }
}
