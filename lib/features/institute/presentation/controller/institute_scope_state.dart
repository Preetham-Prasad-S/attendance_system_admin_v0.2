import '../../domain/entity/institute_entity.dart';

class InstituteScopeState {
  const InstituteScopeState({
    this.isSuper = false,
    this.homeInstitute,
    this.institutes = const [],
    this.selectedInstitute,
  });

  /// Whether the signed-in admin may switch between institutes.
  final bool isSuper;

  /// The institute tied to the admin's own staff record, if any.
  final InstituteEntity? homeInstitute;

  /// Institutes available to a super user. Empty for regular admins.
  final List<InstituteEntity> institutes;

  /// The institute currently used to scope the staff directory.
  final InstituteEntity? selectedInstitute;

  String? get selectedInstituteId => selectedInstitute?.instituteId;

  String get selectedInstituteLabel =>
      selectedInstitute?.name ?? 'No institute assigned';

  bool get canViewStaff => isSuper || selectedInstitute != null;

  InstituteScopeState copyWith({
    bool? isSuper,
    InstituteEntity? homeInstitute,
    List<InstituteEntity>? institutes,
    InstituteEntity? selectedInstitute,
  }) {
    return InstituteScopeState(
      isSuper: isSuper ?? this.isSuper,
      homeInstitute: homeInstitute ?? this.homeInstitute,
      institutes: institutes ?? this.institutes,
      selectedInstitute: selectedInstitute ?? this.selectedInstitute,
    );
  }
}
