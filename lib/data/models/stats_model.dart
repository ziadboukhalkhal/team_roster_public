import 'package:cloud_firestore/cloud_firestore.dart';

class StatsModel {
  final String id;
  final String teamId;
  final String userId; // Player's ID
  final int goals;
  final int assists;
  final int matchesPlayed;
  final int yellowCards;
  final int redCards;
  final DateTime updatedAt;

  StatsModel({
    required this.id,
    required this.teamId,
    required this.userId,
    required this.goals,
    required this.assists,
    required this.matchesPlayed,
    required this.yellowCards,
    required this.redCards,
    required this.updatedAt,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'teamId': teamId,
      'userId': userId,
      'goals': goals,
      'assists': assists,
      'matchesPlayed': matchesPlayed,
      'yellowCards': yellowCards,
      'redCards': redCards,
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  // Create from Firestore Document
  factory StatsModel.fromMap(Map<String, dynamic> map, String documentId) {
    return StatsModel(
      id: documentId,
      teamId: map['teamId'] ?? '',
      userId: map['userId'] ?? '',
      goals: map['goals'] ?? 0,
      assists: map['assists'] ?? 0,
      matchesPlayed: map['matchesPlayed'] ?? 0,
      yellowCards: map['yellowCards'] ?? 0,
      redCards: map['redCards'] ?? 0,
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
    );
  }

  // Create from Firestore DocumentSnapshot
  factory StatsModel.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return StatsModel.fromMap(data, doc.id);
  }

  // Calculate goals per match
  double get goalsPerMatch {
    if (matchesPlayed == 0) return 0.0;
    return goals / matchesPlayed;
  }

  // Calculate assists per match
  double get assistsPerMatch {
    if (matchesPlayed == 0) return 0.0;
    return assists / matchesPlayed;
  }

  // Total goal contributions
  int get goalContributions => goals + assists;

  // CopyWith method
  StatsModel copyWith({
    String? id,
    String? teamId,
    String? userId,
    int? goals,
    int? assists,
    int? matchesPlayed,
    int? yellowCards,
    int? redCards,
    DateTime? updatedAt,
  }) {
    return StatsModel(
      id: id ?? this.id,
      teamId: teamId ?? this.teamId,
      userId: userId ?? this.userId,
      goals: goals ?? this.goals,
      assists: assists ?? this.assists,
      matchesPlayed: matchesPlayed ?? this.matchesPlayed,
      yellowCards: yellowCards ?? this.yellowCards,
      redCards: redCards ?? this.redCards,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}