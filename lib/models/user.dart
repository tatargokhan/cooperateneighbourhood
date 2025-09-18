class User {
  final String id;
  final String name;
  final String phone;
  final String location;
  final String avatarUrl;
  final int points;
  final int helpRequestsCount;
  final int helpProvidedCount;
  final int thanksCount;
  final String? neighborhoodId;
  final String? neighborhoodName;
  final bool isNeighborhoodCreator;

  const User({
    required this.id,
    required this.name,
    required this.phone,
    required this.location,
    required this.avatarUrl,
    this.points = 0,
    this.helpRequestsCount = 0,
    this.helpProvidedCount = 0,
    this.thanksCount = 0,
    this.neighborhoodId,
    this.neighborhoodName,
    this.isNeighborhoodCreator = false,
  });

  User copyWith({
    String? id,
    String? name,
    String? phone,
    String? location,
    String? avatarUrl,
    int? points,
    int? helpRequestsCount,
    int? helpProvidedCount,
    int? thanksCount,
    String? neighborhoodId,
    String? neighborhoodName,
    bool? isNeighborhoodCreator,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      location: location ?? this.location,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      points: points ?? this.points,
      helpRequestsCount: helpRequestsCount ?? this.helpRequestsCount,
      helpProvidedCount: helpProvidedCount ?? this.helpProvidedCount,
      thanksCount: thanksCount ?? this.thanksCount,
      neighborhoodId: neighborhoodId ?? this.neighborhoodId,
      neighborhoodName: neighborhoodName ?? this.neighborhoodName,
      isNeighborhoodCreator: isNeighborhoodCreator ?? this.isNeighborhoodCreator,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'location': location,
      'avatarUrl': avatarUrl,
      'points': points,
      'helpRequestsCount': helpRequestsCount,
      'helpProvidedCount': helpProvidedCount,
      'thanksCount': thanksCount,
      'neighborhoodId': neighborhoodId,
      'neighborhoodName': neighborhoodName,
      'isNeighborhoodCreator': isNeighborhoodCreator,
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      location: json['location'] ?? '',
      avatarUrl: json['avatarUrl'] ?? '',
      points: json['points'] ?? 0,
      helpRequestsCount: json['helpRequestsCount'] ?? 0,
      helpProvidedCount: json['helpProvidedCount'] ?? 0,
      thanksCount: json['thanksCount'] ?? 0,
      neighborhoodId: json['neighborhoodId'],
      neighborhoodName: json['neighborhoodName'],
      isNeighborhoodCreator: json['isNeighborhoodCreator'] ?? false,
    );
  }
}