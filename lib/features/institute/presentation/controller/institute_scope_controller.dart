import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/usecase/no_params.dart';
import '../../../auth/presentation/controller/admin_session_state.dart';
import '../../../staff/domain/entity/staff_entity.dart';
import '../../../staff/domain/usecases/get_staff_by_id_usecase.dart';
import '../../../staff/domain/usecases/get_staff_usecase.dart';
import '../../domain/entity/institute_entity.dart';
import '../../domain/usecases/get_institute_by_key_usecase.dart';
import '../../domain/usecases/get_institutes_usecase.dart';
import 'institute_scope_state.dart';

class InstituteScopeController extends AsyncNotifier<InstituteScopeState> {
  InstituteScopeController({
    required ProviderListenable<AdminSessionState> adminSessionProvider,
    required Provider<GetInstitutesUseCase> getInstitutesUseCaseProvider,
    required Provider<GetInstituteByKeyUseCase>
    getInstituteByKeyUseCaseProvider,
    required Provider<GetStaffByIdUseCase> getStaffByIdUseCaseProvider,
    required Provider<GetStaffUseCase> getStaffUseCaseProvider,
  }) : _adminSessionProvider = adminSessionProvider,
       _getInstitutesUseCaseProvider = getInstitutesUseCaseProvider,
       _getInstituteByKeyUseCaseProvider = getInstituteByKeyUseCaseProvider,
       _getStaffByIdUseCaseProvider = getStaffByIdUseCaseProvider,
       _getStaffUseCaseProvider = getStaffUseCaseProvider;

  final ProviderListenable<AdminSessionState> _adminSessionProvider;
  final Provider<GetInstitutesUseCase> _getInstitutesUseCaseProvider;
  final Provider<GetInstituteByKeyUseCase> _getInstituteByKeyUseCaseProvider;
  final Provider<GetStaffByIdUseCase> _getStaffByIdUseCaseProvider;
  final Provider<GetStaffUseCase> _getStaffUseCaseProvider;

  @override
  Future<InstituteScopeState> build() async {
    final session = ref.watch(_adminSessionProvider);

    if (session is! AdminSessionAuthorized) {
      return const InstituteScopeState();
    }

    final authorization = session.authorization;
    final isSuper = authorization.isSuperUser;

    final getInstitutes = ref.watch(_getInstitutesUseCaseProvider);
    final getInstituteByKey = ref.watch(_getInstituteByKeyUseCaseProvider);
    final getStaffById = ref.watch(_getStaffByIdUseCaseProvider);
    final getStaff = ref.watch(_getStaffUseCaseProvider);

    final (institutes, directoryAvailable) = isSuper
        ? await _loadInstitutes(getInstitutes, getStaff)
        : (const <InstituteEntity>[], true);
    final homeInstitute = await _resolveHomeInstitute(
      authorization.userStaffId,
      getStaffById,
      getInstituteByKey,
    );

    return InstituteScopeState(
      isSuper: isSuper,
      homeInstitute: homeInstitute,
      institutes: institutes,
      selectedInstitute: isSuper
          ? (institutes.isNotEmpty ? institutes.first : null)
          : homeInstitute,
      instituteDirectoryAvailable: directoryAvailable,
    );
  }

  void selectInstitute(InstituteEntity institute) {
    final current = state.valueOrNull;
    if (current == null || !current.isSuper) return;
    if (current.selectedInstitute == institute) return;

    state = AsyncData(current.copyWith(selectedInstitute: institute));
  }

  Future<(List<InstituteEntity>, bool)> _loadInstitutes(
    GetInstitutesUseCase getInstitutes,
    GetStaffUseCase getStaff,
  ) async {
    final result = await getInstitutes(const NoParams());

    final tableInstitutes = result.fold<List<InstituteEntity>>(
      (_) => const [],
      (value) => value,
    );

    // The institute directory may be hidden, incomplete, or filtered by
    // row-level security. Also collect distinct institute ids referenced by
    // staff so no institute is dropped from the switch list. Entries from the
    // `institute` table win because they carry real names.
    final staffInstitutes = await _institutesFromStaff(getStaff);

    final byKey = <String, InstituteEntity>{};
    for (final institute in staffInstitutes) {
      byKey[_instituteKey(institute)] = institute;
    }
    for (final institute in tableInstitutes) {
      byKey[_instituteKey(institute)] = institute;
    }

    final sorted = byKey.values.toList()
      ..sort(
        (a, b) =>
            a.displayName.toLowerCase().compareTo(b.displayName.toLowerCase()),
      );

    return (sorted, tableInstitutes.isNotEmpty);
  }

  String _instituteKey(InstituteEntity institute) =>
      institute.instituteId.isNotEmpty ? institute.instituteId : institute.id;

  Future<List<InstituteEntity>> _institutesFromStaff(
    GetStaffUseCase getStaff,
  ) async {
    final result = await getStaff(const GetStaffParams());

    final staff = result.fold<List<StaffEntity>>(
      (_) => const [],
      (value) => value,
    );
    final seen = <String>{};

    return [
      for (final member in staff)
        if (member.instituteId.isNotEmpty && seen.add(member.instituteId))
          _fallbackInstitute(member.instituteId),
    ];
  }

  Future<InstituteEntity?> _resolveHomeInstitute(
    String? staffId,
    GetStaffByIdUseCase getStaffById,
    GetInstituteByKeyUseCase getInstituteByKey,
  ) async {
    if (staffId == null || staffId.isEmpty) return null;

    final staffResult = await getStaffById(staffId);
    final staff = staffResult.fold<StaffEntity?>(
      (failure) => throw AppUnknownException(message: failure.toString()),
      (value) => value,
    );
    if (staff == null) return null;

    final instituteId = staff.instituteId;
    if (instituteId.isEmpty) return null;

    final instituteResult = await getInstituteByKey(instituteId);

    return instituteResult.fold<InstituteEntity?>(
      (_) => _fallbackInstitute(instituteId),
      (institute) => institute ?? _fallbackInstitute(instituteId),
    );
  }

  InstituteEntity _fallbackInstitute(String instituteId) => InstituteEntity(
    id: instituteId,
    name: instituteId,
    instituteId: instituteId,
  );
}
