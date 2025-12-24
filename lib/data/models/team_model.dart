import 'package:cloud_firestore/cloud_firestore.dart';

class TeamMember {
  final String userId;
  final String role; // 'coach' or 'player'

  TeamMember({
    required this.userId,
    required this.role,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'role': role,
    };
  }

  factory TeamMember.fromMap(Map<String, dynamic> map) {
    return TeamMember(
      userId: map['userId'] ?? '',
      role: map['role'] ?? 'player',
    );
  }
}

class TeamModel {
  final String id;
  final String name;
  final String? logoUrl;
  final String joinCode; // 6-digit code to join team
  final List<TeamMember> members; // CHANGED: Now stores members with roles
  final String createdBy; // User ID who created the team
  final DateTime createdAt;

  TeamModel({
    required this.id,
    required this.name,
    this.logoUrl,
    required this.joinCode,
    required this.members,
    required this.createdBy,
    required this.createdAt,
  });

  // Get coach IDs
  List<String> get coachIds => members
      .where((m) => m.role == 'coach')
      .map((m) => m.userId)
      .toList();

  // Get player IDs
  List<String> get playerIds => members
      .where((m) => m.role == 'player')
      .map((m) => m.userId)
      .toList();

  // Get all member IDs
  List<String> get allMemberIds => members.map((m) => m.userId).toList();

  // Check if user is a coach
  bool isCoach(String userId) {
    return members.any((m) => m.userId == userId && m.role == 'coach');
  }

  // Check if user is a player
  bool isPlayer(String userId) {
    return members.any((m) => m.userId == userId && m.role == 'player');
  }

  // Check if user is a member
  bool isMember(String userId) {
    return members.any((m) => m.userId == userId);
  }

  // Get user's role
  String? getUserRole(String userId) {
    final member = members.firstWhere(
      (m) => m.userId == userId,
      orElse: () => TeamMember(userId: '', role: 'player'),
    );
    return member.userId.isEmpty ? null : member.role;
  }

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'logoUrl': logoUrl,
      'joinCode': joinCode,
      'members': members.map((m) => m.toMap()).toList(),
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Create from Firestore Document
  factory TeamModel.fromMap(Map<String, dynamic> map, String documentId) {
    return TeamModel(
      id: documentId,
      name: map['name'] ?? '',
      logoUrl: map['logoUrl'],
      joinCode: map['joinCode'] ?? '',
      members: (map['members'] as List<dynamic>?)
              ?.map((m) => TeamMember.fromMap(m as Map<String, dynamic>))
              .toList() ??
          [],
      createdBy: map['createdBy'] ?? '',
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }

  // Create from Firestore DocumentSnapshot
  factory TeamModel.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return TeamModel.fromMap(data, doc.id);
  }

  // CopyWith method
  TeamModel copyWith({
    String? id,
    String? name,
    String? logoUrl,
    String? joinCode,
    List<TeamMember>? members,
    String? createdBy,
    DateTime? createdAt,
  }) {
    return TeamModel(
      id: id ?? this.id,
      name: name ?? this.name,
      logoUrl: logoUrl ?? this.logoUrl,
      joinCode: joinCode ?? this.joinCode,
      members: members ?? this.members,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}