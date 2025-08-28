class Event {
  final String id;
  final String title;
  final DateTime date;
  final String? location;
  final int? capacity;
  final String? description;
  final String? clubId;
  final bool isApproved;
  final DateTime createdAt;
  final List<String> attendees;
  final List<Map<String, dynamic>> ratings;
  final List<Map<String, dynamic>> reviews;
  final List<String> images;
  final List<String> documents;

  Event({
    required this.id,
    required this.title,
    required this.date,
    this.location,
    this.capacity,
    this.description,
    this.clubId,
    this.isApproved = false,
    required this.createdAt,
    this.attendees = const [],
    this.ratings = const [],
    this.reviews = const [],
    this.images = const [],
    this.documents = const [],
  });

  factory Event.fromMap(Map<String, dynamic> map) {
    return Event(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      date: DateTime.parse(map['date'] ?? DateTime.now().toIso8601String()),
      location: map['location'],
      capacity: map['capacity'],
      description: map['description'],
      clubId: map['club_id'],
      isApproved: map['is_approved'] ?? false,
      createdAt: DateTime.parse(map['created_at'] ?? DateTime.now().toIso8601String()),
      attendees: List<String>.from(map['attendees'] ?? []),
      ratings: List<Map<String, dynamic>>.from(map['ratings'] ?? []),
      reviews: List<Map<String, dynamic>>.from(map['reviews'] ?? []),
      images: List<String>.from(map['images'] ?? []),
      documents: List<String>.from(map['documents'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'date': date.toIso8601String(),
      'location': location,
      'capacity': capacity,
      'description': description,
      'club_id': clubId,
      'is_approved': isApproved,
      'created_at': createdAt.toIso8601String(),
      'attendees': attendees,
      'ratings': ratings,
      'reviews': reviews,
      'images': images,
      'documents': documents,
    };
  }

  Event copyWith({
    String? id,
    String? title,
    DateTime? date,
    String? location,
    int? capacity,
    String? description,
    String? clubId,
    bool? isApproved,
    DateTime? createdAt,
    List<String>? attendees,
    List<Map<String, dynamic>>? ratings,
    List<Map<String, dynamic>>? reviews,
    List<String>? images,
    List<String>? documents,
  }) {
    return Event(
      id: id ?? this.id,
      title: title ?? this.title,
      date: date ?? this.date,
      location: location ?? this.location,
      capacity: capacity ?? this.capacity,
      description: description ?? this.description,
      clubId: clubId ?? this.clubId,
      isApproved: isApproved ?? this.isApproved,
      createdAt: createdAt ?? this.createdAt,
      attendees: attendees ?? this.attendees,
      ratings: ratings ?? this.ratings,
      reviews: reviews ?? this.reviews,
      images: images ?? this.images,
      documents: documents ?? this.documents,
    );
  }
}
