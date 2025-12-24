import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String email;
  final String name;
  final String? profileImageUrl;
  final List<String> teamIds; // CHANGED: Now a list of teams
  final String? activeTeamId; // ADDED: Currently selected team
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this.email,
    required this.name,
    this.profileImageUrl,
    List<String>? teamIds,
    this.activeTeamId,
    required this.createdAt,
  }) : teamIds = teamIds ?? [];

  // Get role for a specific team
  String getRoleForTeam(String teamId) {
    // This will be determined by checking the team's coachIds/playerIds
    // We'll handle this in the repository
    return 'player'; // Default
  }

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'profileImageUrl': profileImageUrl,
      'teamIds': teamIds,
      'activeTeamId': activeTeamId,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Create from Firestore Document
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      name: map['name'] ?? '',
      profileImageUrl: map['profileImageUrl'],
      teamIds: List<String>.from(map['teamIds'] ?? []),
      activeTeamId: map['activeTeamId'],
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }

  // Create from Firestore DocumentSnapshot
  factory UserModel.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel.fromMap(data);
  }

  // Check if user has any teams
  bool get hasTeams => teamIds.isNotEmpty;

  // Check if user has an active team
  bool get hasActiveTeam => activeTeamId != null && teamIds.contains(activeTeamId);

  // CopyWith method for updates
  UserModel copyWith({
    String? uid,
    String? email,
    String? name,
    String? profileImageUrl,
    List<String>? teamIds,
    String? activeTeamId,
    DateTime? createdAt,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      name: name ?? this.name,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      teamIds: teamIds ?? this.teamIds,
      activeTeamId: activeTeamId ?? this.activeTeamId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}