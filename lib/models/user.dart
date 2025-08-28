class User {
  final String id;
  final String email;
  final String? name;
  final String? universityId;
  final String role;
  final DateTime createdAt;
  final List<String> joinedClubs;
  final List<String> registeredEvents;
  final List<String> notifications;

  User({
    required this.id,
    required this.email,
    this.name,
    this.universityId,
    required this.role,
    required this.createdAt,
    this.joinedClubs = const [],
    this.registeredEvents = const [],
    this.notifications = const [],
  });

  factory User.fromMap(Map<String, dynamic> map) {
    print('📥 User.fromMap received data: $map');

    final rawName = map['name'];
    String? safeName;

    print('📝 Raw name value: "$rawName" (type: ${rawName.runtimeType})');

    // Handle different types of name values
    if (rawName != null) {
      String nameStr = rawName.toString().trim();
      if (nameStr.isNotEmpty) {
        safeName = nameStr;
      }
    }

    print('👤 Processed name: "$safeName"');

    // Safely convert arrays
    List<String> safeJoinedClubs = [];
    if (map['joined_clubs'] is List) {
      safeJoinedClubs = (map['joined_clubs'] as List)
          .map((e) => e.toString())
          .toList();
    }

    List<String> safeRegisteredEvents = [];
    if (map['registered_events'] is List) {
      safeRegisteredEvents = (map['registered_events'] as List)
          .map((e) => e.toString())
          .toList();
    }

    List<String> safeNotifications = [];
    if (map['notifications'] is List) {
      safeNotifications = (map['notifications'] as List)
          .map((e) => e.toString())
          .toList();
    }

    final user = User(
      id: map['id']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
      name: safeName,
      universityId: map['university_id']?.toString(),
      role: map['role']?.toString() ?? 'student',
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'].toString())
          : DateTime.now(),
      joinedClubs: safeJoinedClubs,
      registeredEvents: safeRegisteredEvents,
      notifications: safeNotifications,
    );

    print('✅ User object created: id=${user.id}, name="${user.name}", email=${user.email}');
    return user;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'university_id': universityId,
      'role': role,
      'created_at': createdAt.toIso8601String(),
      'joined_clubs': joinedClubs,
      'registered_events': registeredEvents,
      'notifications': notifications,
    };
  }

  User copyWith({
    String? id,
    String? email,
    String? name,
    String? universityId,
    String? role,
    DateTime? createdAt,
    List<String>? joinedClubs,
    List<String>? registeredEvents,
    List<String>? notifications,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      universityId: universityId ?? this.universityId,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      joinedClubs: joinedClubs ?? this.joinedClubs,
      registeredEvents: registeredEvents ?? this.registeredEvents,
      notifications: notifications ?? this.notifications,
    );
  }

  // Helper method to get display name
  String get displayName {
    if (name != null && name!.isNotEmpty) {
      return name!;
    }
    return 'User';
  }

  // Helper method to get first name initial
  String get initial {
    if (name != null && name!.isNotEmpty) {
      return name![0].toUpperCase();
    }
    return 'U';
  }
}
