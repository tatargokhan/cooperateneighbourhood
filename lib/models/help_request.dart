import 'user.dart';

enum HelpCategory {
  household('Eşya', '🔧'),
  course('Ders', '📚'),
  transportation('Yol Yardımı', '🚗'),
  package('Paket', '📦'),
  other('Diğer', '🔹');

  const HelpCategory(this.displayName, this.icon);
  final String displayName;
  final String icon;
}

class HelpRequest {
  final String id;
  final String title;
  final String description;
  final HelpCategory category;
  final User requester;
  final DateTime createdAt;
  final String location;
  final bool isActive;
  final int helpCount;
  final List<String> imageUrls;
  final User? helper;
  final DateTime? completedAt;

  const HelpRequest({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.requester,
    required this.createdAt,
    required this.location,
    this.isActive = true,
    this.helpCount = 0,
    this.imageUrls = const [],
    this.helper,
    this.completedAt,
  });

  HelpRequest copyWith({
    String? id,
    String? title,
    String? description,
    HelpCategory? category,
    User? requester,
    DateTime? createdAt,
    String? location,
    bool? isActive,
    int? helpCount,
    List<String>? imageUrls,
    User? helper,
    DateTime? completedAt,
  }) {
    return HelpRequest(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      requester: requester ?? this.requester,
      createdAt: createdAt ?? this.createdAt,
      location: location ?? this.location,
      isActive: isActive ?? this.isActive,
      helpCount: helpCount ?? this.helpCount,
      imageUrls: imageUrls ?? this.imageUrls,
      helper: helper ?? this.helper,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(createdAt);
    
    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} dakika önce';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} saat önce';
    } else {
      return '${difference.inDays} gün önce';
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category.name,
      'requester': requester.toJson(),
      'createdAt': createdAt.toIso8601String(),
      'location': location,
      'isActive': isActive,
      'helpCount': helpCount,
      'imageUrls': imageUrls,
      'helper': helper?.toJson(),
      'completedAt': completedAt?.toIso8601String(),
    };
  }

  factory HelpRequest.fromJson(Map<String, dynamic> json) {
    return HelpRequest(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      category: HelpCategory.values.firstWhere(
        (c) => c.name == json['category'],
        orElse: () => HelpCategory.other,
      ),
      requester: User.fromJson(json['requester'] ?? {}),
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      location: json['location'] ?? '',
      isActive: json['isActive'] ?? true,
      helpCount: json['helpCount'] ?? 0,
      imageUrls: List<String>.from(json['imageUrls'] ?? []),
      helper: json['helper'] != null ? User.fromJson(json['helper']) : null,
      completedAt: json['completedAt'] != null ? DateTime.tryParse(json['completedAt']) : null,
    );
  }
}