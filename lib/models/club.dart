class Club {
  final String id;
  final String name;
  final String? description;
  final String? category;
  final String? universityId;
  final bool isApproved;
  final DateTime createdAt;
  final List<String> members;
  final List<String> admins;
  final List<Map<String, dynamic>> announcements;

  Club({
    required this.id,
    required this.name,
    this.description,
    this.category,
    this.universityId,
    this.isApproved = false,
    required this.createdAt,
    this.members = const [],
    this.admins = const [],
    this.announcements = const [],
  });

  factory Club.fromMap(Map<String, dynamic> map) {
    return Club(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      description: map['description'],
      category: map['category'],
      universityId: map['university_id'],
      isApproved: map['is_approved'] ?? false,
      createdAt: DateTime.parse(map['created_at'] ?? DateTime.now().toIso8601String()),
      members: List<String>.from(map['members'] ?? []),
      admins: List<String>.from(map['admins'] ?? []),
      announcements: List<Map<String, dynamic>>.from(map['announcements'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category,
      'university_id': universityId,
      'is_approved': isApproved,
      'created_at': createdAt.toIso8601String(),
      'members': members,
      'admins': admins,
      'announcements': announcements,
    };
  }

  Club copyWith({
    String? id,
    String? name,
    String? description,
    String? category,
    String? universityId,
    bool? isApproved,
    DateTime? createdAt,
    List<String>? members,
    List<String>? admins,
    List<Map<String, dynamic>>? announcements,
  }) {
    return Club(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      universityId: universityId ?? this.universityId,
      isApproved: isApproved ?? this.isApproved,
      createdAt: createdAt ?? this.createdAt,
      members: members ?? this.members,
      admins: admins ?? this.admins,
      announcements: announcements ?? this.announcements,
    );
  }
}
