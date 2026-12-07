import '../../data/models/institute_model.dart';

class InstituteEntity {
  const InstituteEntity({
    required this.id,
    required this.name,
    required this.instituteId,
  });

  final String id;
  final String name;
  final String instituteId;

  /// A safe, always-visible label. Falls back to the institute id (then the
  /// database id) so an institute with a blank name never renders as an empty
  /// row the user cannot identify.
  String get displayName {
    if (name.trim().isNotEmpty) return name;
    if (instituteId.trim().isNotEmpty) return instituteId;
    return id;
  }

  factory InstituteEntity.fromModel(InstituteModel model) => InstituteEntity(
    id: model.id,
    name: model.name,
    instituteId: model.instituteId,
  );

  InstituteModel toModel() =>
      InstituteModel(id: id, name: name, instituteId: instituteId);

  @override
  String toString() =>
      'InstituteEntity{id: $id, name: $name, instituteId: $instituteId}';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is InstituteEntity &&
        other.id == id &&
        other.name == name &&
        other.instituteId == instituteId;
  }

  @override
  int get hashCode => id.hashCode ^ name.hashCode ^ instituteId.hashCode;
}
