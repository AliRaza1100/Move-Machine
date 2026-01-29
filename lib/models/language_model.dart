class LanguageModel {
  final String code;
  final DateTime createdAt;
  final String flag;
  final bool isActive;
  final bool isDefault;
  final String name;
  final DateTime updatedAt;

  LanguageModel({
    required this.code,
    required this.createdAt,
    required this.flag,
    required this.isActive,
    required this.isDefault,
    required this.name,
    required this.updatedAt,
  });

  // fromMap method to create an instance from a map
  factory LanguageModel.fromMap(Map<String, dynamic> map) {
    return LanguageModel(
      code: map['code'] ?? '',
      createdAt: DateTime.parse(map['createdAt']),
      flag: map['flag'] ?? '',
      isActive: map['isActive'] ?? false,
      isDefault: map['isDefault'] ?? false,
      name: map['name'] ?? '',
      updatedAt: DateTime.parse(map['updatedAt']),
    );
  }

  // toMap method to convert an instance into a map
  Map<String, dynamic> toMap() {
    return {
      'code': code,
      'createdAt': createdAt.toIso8601String(),
      'flag': flag,
      'isActive': isActive,
      'isDefault': isDefault,
      'name': name,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
