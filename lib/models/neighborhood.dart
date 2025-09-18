class Neighborhood {
  final String id;
  final String name;
  final String code;
  final String creatorId;
  final DateTime createdAt;
  final List<String> memberIds;
  final String description;

  const Neighborhood({
    required this.id,
    required this.name,
    required this.code,
    required this.creatorId,
    required this.createdAt,
    this.memberIds = const [],
    this.description = '',
  });

  Neighborhood copyWith({
    String? id,
    String? name,
    String? code,
    String? creatorId,
    DateTime? createdAt,
    List<String>? memberIds,
    String? description,
  }) {
    return Neighborhood(
      id: id ?? this.id,
      name: name ?? this.name,
      code: code ?? this.code,
      creatorId: creatorId ?? this.creatorId,
      createdAt: createdAt ?? this.createdAt,
      memberIds: memberIds ?? this.memberIds,
      description: description ?? this.description,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'creatorId': creatorId,
      'createdAt': createdAt.toIso8601String(),
      'memberIds': memberIds,
      'description': description,
    };
  }

  factory Neighborhood.fromJson(Map<String, dynamic> json) {
    return Neighborhood(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      code: json['code'] ?? '',
      creatorId: json['creatorId'] ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      memberIds: List<String>.from(json['memberIds'] ?? []),
      description: json['description'] ?? '',
    );
  }
}