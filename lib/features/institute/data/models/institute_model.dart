class InstituteModel {
  const InstituteModel({
    required this.id,
    required this.name,
    required this.instituteId,
  });

  final String id;
  final String name;
  final String instituteId;

  factory InstituteModel.fromJson(Map<String, dynamic> json) {
    return InstituteModel(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      instituteId: json['institute_id'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'institute_id': instituteId,
  };

  @override
  String toString() =>
      'InstituteModel{id: $id, name: $name, instituteId: $instituteId}';
}
