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
