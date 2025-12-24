import 'package:cloud_firestore/cloud_firestore.dart';

class LineupPlayer {
  final String userId;
  final String position; // 'Goalkeeper', 'Defender', 'Midfielder', 'Forward'
  final int jerseyNumber;
  final bool isStarter; // true = starter, false = substitute

  LineupPlayer({
    required this.userId,
    required this.position,
    required this.jerseyNumber,
    required this.isStarter,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'position': position,
      'jerseyNumber': jerseyNumber,
      'isStarter': isStarter,
    };
  }

  factory LineupPlayer.fromMap(Map<String, dynamic> map) {
    return LineupPlayer(
      userId: map['userId'] ?? '',
      position: map['position'] ?? '',
      jerseyNumber: map['jerseyNumber'] ?? 0,
      isStarter: map['isStarter'] ?? false,
    );
  }

  LineupPlayer copyWith({
    String? userId,
    String? position,
    int? jerseyNumber,
    bool? isStarter,
  }) {
    return LineupPlayer(
      userId: userId ?? this.userId,
      position: position ?? this.position,
      jerseyNumber: jerseyNumber ?? this.jerseyNumber,
      isStarter: isStarter ?? this.isStarter,
    );
  }
}

class LineupModel {
  final String id;
  final String teamId;
  final String eventId; // Link to the match event
  final String eventTitle; // Cached event title for display
  final List<LineupPlayer> players;
  final String formation; // e.g., "4-4-2", "4-3-3"
  final String createdBy; // Coach who created it
  final DateTime createdAt;
  final bool isPublished; // Only show to players when published

  LineupModel({
    required this.id,
    required this.teamId,
    required this.eventId,
    required this.eventTitle,
    required this.players,
    required this.formation,
    required this.createdBy,
    required this.createdAt,
    required this.isPublished,
  });

  // Get starters only
  List<LineupPlayer> get starters {
    return players.where((p) => p.isStarter).toList();
  }

  // Get substitutes only
  List<LineupPlayer> get substitutes {
    return players.where((p) => !p.isStarter).toList();
  }

  // Get players by position
  List<LineupPlayer> getPlayersByPosition(String position) {
    return players.where((p) => p.position == position).toList();
  }

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'teamId': teamId,
      'eventId': eventId,
      'eventTitle': eventTitle,
      'players': players.map((p) => p.toMap()).toList(),
      'formation': formation,
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
      'isPublished': isPublished,
    };
  }

  // Create from Firestore Document
  factory LineupModel.fromMap(Map<String, dynamic> map, String documentId) {
    return LineupModel(
      id: documentId,
      teamId: map['teamId'] ?? '',
      eventId: map['eventId'] ?? '',
      eventTitle: map['eventTitle'] ?? '',
      players: (map['players'] as List<dynamic>?)
              ?.map((p) => LineupPlayer.fromMap(p as Map<String, dynamic>))
              .toList() ??
          [],
      formation: map['formation'] ?? '4-4-2',
      createdBy: map['createdBy'] ?? '',
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      isPublished: map['isPublished'] ?? false,
    );
  }

  // Create from Firestore DocumentSnapshot
  factory LineupModel.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return LineupModel.fromMap(data, doc.id);
  }

  // CopyWith method
  LineupModel copyWith({
    String? id,
    String? teamId,
    String? eventId,
    String? eventTitle,
    List<LineupPlayer>? players,
    String? formation,
    String? createdBy,
    DateTime? createdAt,
    bool? isPublished,
  }) {
    return LineupModel(
      id: id ?? this.id,
      teamId: teamId ?? this.teamId,
      eventId: eventId ?? this.eventId,
      eventTitle: eventTitle ?? this.eventTitle,
      players: players ?? this.players,
      formation: formation ?? this.formation,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      isPublished: isPublished ?? this.isPublished,
    );
  }
}