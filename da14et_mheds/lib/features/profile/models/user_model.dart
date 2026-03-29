class UserModel {
  const UserModel({
    this.id,
    required this.name,
    required this.age,
    required this.sleepHoursDefault,
    required this.workStudyType,
    required this.createdAt,
  });

  final int? id;
  final String name;
  final int age;
  final double sleepHoursDefault;
  final String workStudyType;
  final String createdAt;

  UserModel copyWith({
    int? id,
    String? name,
    int? age,
    double? sleepHoursDefault,
    String? workStudyType,
    String? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      age: age ?? this.age,
      sleepHoursDefault: sleepHoursDefault ?? this.sleepHoursDefault,
      workStudyType: workStudyType ?? this.workStudyType,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'id': id,
      'name': name,
      'age': age,
      'sleep_hours_default': sleepHoursDefault,
      'work_study_type': workStudyType,
      'created_at': createdAt,
    };
  }

  factory UserModel.fromMap(Map<String, Object?> map) {
    return UserModel(
      id: map['id'] as int?,
      name: map['name'] as String? ?? '',
      age: map['age'] as int? ?? 0,
      sleepHoursDefault: (map['sleep_hours_default'] as num?)?.toDouble() ?? 0,
      workStudyType: map['work_study_type'] as String? ?? 'other',
      createdAt: map['created_at'] as String? ?? '',
    );
  }
}
