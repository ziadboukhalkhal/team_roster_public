import 'package:cloud_firestore/cloud_firestore.dart';

class EventModel {
  final String id;
  final String teamId;
  final String title;
  final String description;
  final String type; // 'match' or 'training'
  final DateTime dateTime;
  final String location;
  final String createdBy; // User ID of coach who created it
  final Map<String, String> availability; // userId: 'yes'/'no'/'maybe'
  final DateTime createdAt;

  EventModel({
    required this.id,
    required this.teamId,
    required this.title,
    required this.description,
    required this.type,
    required this.dateTime,
    required this.location,
    required this.createdBy,
    required this.availability,
    required this.createdAt,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'teamId': teamId,
      'title': title,
      'description': description,
      'type': type,
      'dateTime': Timestamp.fromDate(dateTime),
      'location': location,
      'createdBy': createdBy,
      'availability': availability,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Create from Firestore Document
  factory EventModel.fromMap(Map<String, dynamic> map, String documentId) {
    return EventModel(
      id: documentId,
      teamId: map['teamId'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      type: map['type'] ?? 'training',
      dateTime: (map['dateTime'] as Timestamp).toDate(),
      location: map['location'] ?? '',
      createdBy: map['createdBy'] ?? '',
      availability: Map<String, String>.from(map['availability'] ?? {}),
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }

  // Create from Firestore DocumentSnapshot
  factory EventModel.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return EventModel.fromMap(data, doc.id);
  }

  // Get count of each availability status
  int get yesCount => availability.values.where((v) => v == 'yes').length;
  int get noCount => availability.values.where((v) => v == 'no').length;
  int get maybeCount => availability.values.where((v) => v == 'maybe').length;

  // Get user's availability status
  String? getUserAvailability(String userId) {
    return availability[userId];
  }

  // Check if user has responded
  bool hasUserResponded(String userId) {
    return availability.containsKey(userId);
  }

  // Check if event is in the past
  bool get isPast => dateTime.isBefore(DateTime.now());

  // Check if event is today
  bool get isToday {
    final now = DateTime.now();
    return dateTime.year == now.year &&
        dateTime.month == now.month &&
        dateTime.day == now.day;
  }

  // Check if event is upcoming
  bool get isUpcoming => dateTime.isAfter(DateTime.now());

  // Get days until event
  int get daysUntil {
    final now = DateTime.now();
    final difference = dateTime.difference(now);
    return difference.inDays;
  }

  // CopyWith method
  EventModel copyWith({
    String? id,
    String? teamId,
    String? title,
    String? description,
    String? type,
    DateTime? dateTime,
    String? location,
    String? createdBy,
    Map<String, String>? availability,
    DateTime? createdAt,
  }) {
    return EventModel(
      id: id ?? this.id,
      teamId: teamId ?? this.teamId,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      dateTime: dateTime ?? this.dateTime,
      location: location ?? this.location,
      createdBy: createdBy ?? this.createdBy,
      availability: availability ?? this.availability,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}