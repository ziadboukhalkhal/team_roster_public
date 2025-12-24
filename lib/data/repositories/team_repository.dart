import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:math';
import '../models/team_model.dart';
import '../models/user_model.dart';
import '../../core/constants/app_constants.dart';

class TeamRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Generate a random 6-digit join code
  String _generateJoinCode() {
    final random = Random();
    return (100000 + random.nextInt(900000)).toString();
  }

  // Check if join code already exists
  Future<bool> _isJoinCodeUnique(String code) async {
    final result = await _firestore
        .collection(AppConstants.teamsCollection)
        .where('joinCode', isEqualTo: code)
        .limit(1)
        .get();
    return result.docs.isEmpty;
  }

  // Generate unique join code
  Future<String> _generateUniqueJoinCode() async {
    String code;
    bool isUnique = false;
    
    do {
      code = _generateJoinCode();
      isUnique = await _isJoinCodeUnique(code);
    } while (!isUnique);
    
    return code;
  }

  // Create a new team
  Future<TeamModel> createTeam({
    required String name,
    required String createdBy,
    String? logoUrl,
  }) async {
    try {
      final joinCode = await _generateUniqueJoinCode();
      
      final teamDoc = _firestore.collection(AppConstants.teamsCollection).doc();
      
      final team = TeamModel(
        id: teamDoc.id,
        name: name,
        logoUrl: logoUrl,
        joinCode: joinCode,
        members: [
          TeamMember(userId: createdBy, role: AppConstants.roleCoach),
        ], // Creator is the first coach
        createdBy: createdBy,
        createdAt: DateTime.now(),
      );

      await teamDoc.set(team.toMap());

      // Update user's teamIds and activeTeamId
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(createdBy)
          .update({
        'teamIds': FieldValue.arrayUnion([team.id]),
        'activeTeamId': team.id,
      });

      return team;
    } catch (e) {
      throw 'Failed to create team: $e';
    }
  }

  // Join a team using join code
  Future<TeamModel> joinTeam({
    required String joinCode,
    required String userId,
  }) async {
    try {
      // Find team by join code
      final teamQuery = await _firestore
          .collection(AppConstants.teamsCollection)
          .where('joinCode', isEqualTo: joinCode)
          .limit(1)
          .get();

      if (teamQuery.docs.isEmpty) {
        throw 'Invalid join code';
      }

      final teamDoc = teamQuery.docs.first;
      final team = TeamModel.fromDocument(teamDoc);

      // Check if user is already in the team
      if (team.isMember(userId)) {
        throw 'You are already a member of this team';
      }

      // Add user to team members as player
      final newMember = TeamMember(userId: userId, role: AppConstants.rolePlayer);
      final updatedMembers = [...team.members, newMember];

      await teamDoc.reference.update({
        'members': updatedMembers.map((m) => m.toMap()).toList(),
      });

      // Update user's teamIds and set as activeTeamId
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .update({
        'teamIds': FieldValue.arrayUnion([team.id]),
        'activeTeamId': team.id,
      });

      // Return updated team
      return team.copyWith(members: updatedMembers);
    } catch (e) {
      throw 'Failed to join team: $e';
    }
  }

  // Get team by ID
  Future<TeamModel?> getTeam(String teamId) async {
    try {
      final doc = await _firestore
          .collection(AppConstants.teamsCollection)
          .doc(teamId)
          .get();

      if (!doc.exists) return null;

      return TeamModel.fromDocument(doc);
    } catch (e) {
      throw 'Failed to get team: $e';
    }
  }

  // Get all teams for a user
  Future<List<TeamModel>> getUserTeams(String userId) async {
    try {
      final userDoc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .get();

      if (!userDoc.exists) return [];

      final userData = UserModel.fromDocument(userDoc);
      if (userData.teamIds.isEmpty) return [];

      final teamDocs = await _firestore
          .collection(AppConstants.teamsCollection)
          .where(FieldPath.documentId, whereIn: userData.teamIds)
          .get();

      return teamDocs.docs.map((doc) => TeamModel.fromDocument(doc)).toList();
    } catch (e) {
      throw 'Failed to get user teams: $e';
    }
  }

  // Stream team data
  Stream<TeamModel?> streamTeam(String teamId) {
    return _firestore
        .collection(AppConstants.teamsCollection)
        .doc(teamId)
        .snapshots()
        .map((doc) {
      if (!doc.exists) return null;
      return TeamModel.fromDocument(doc);
    });
  }

  // Get all team members
  Future<List<UserModel>> getTeamMembers(String teamId) async {
    try {
      final team = await getTeam(teamId);
      if (team == null) return [];

      final memberIds = team.allMemberIds;
      if (memberIds.isEmpty) return [];

      final userDocs = await _firestore
          .collection(AppConstants.usersCollection)
          .where(FieldPath.documentId, whereIn: memberIds)
          .get();

      return userDocs.docs.map((doc) => UserModel.fromDocument(doc)).toList();
    } catch (e) {
      throw 'Failed to get team members: $e';
    }
  }

  // Promote player to coach
  Future<void> promoteToCoach({
    required String teamId,
    required String userId,
  }) async {
    try {
      final teamDoc = _firestore.collection(AppConstants.teamsCollection).doc(teamId);

      await _firestore.runTransaction((transaction) async {
        final teamSnapshot = await transaction.get(teamDoc);
        final team = TeamModel.fromDocument(teamSnapshot);

        if (!team.isPlayer(userId)) {
          throw 'User is not a player in this team';
        }

        // Update member's role
        final updatedMembers = team.members.map((m) {
          if (m.userId == userId) {
            return TeamMember(userId: userId, role: AppConstants.roleCoach);
          }
          return m;
        }).toList();

        transaction.update(teamDoc, {
          'members': updatedMembers.map((m) => m.toMap()).toList(),
        });
      });
    } catch (e) {
      throw 'Failed to promote user: $e';
    }
  }

  // Demote coach to player
  Future<void> demoteToPlayer({
    required String teamId,
    required String userId,
  }) async {
    try {
      final teamDoc = _firestore.collection(AppConstants.teamsCollection).doc(teamId);

      await _firestore.runTransaction((transaction) async {
        final teamSnapshot = await transaction.get(teamDoc);
        final team = TeamModel.fromDocument(teamSnapshot);

        if (!team.isCoach(userId)) {
          throw 'User is not a coach in this team';
        }

        // Must have at least one coach
        if (team.coachIds.length <= 1) {
          throw 'Cannot demote the only coach';
        }

        // Update member's role
        final updatedMembers = team.members.map((m) {
          if (m.userId == userId) {
            return TeamMember(userId: userId, role: AppConstants.rolePlayer);
          }
          return m;
        }).toList();

        transaction.update(teamDoc, {
          'members': updatedMembers.map((m) => m.toMap()).toList(),
        });
      });
    } catch (e) {
      throw 'Failed to demote user: $e';
    }
  }

      // Remove member from team
Future<void> removeMember({
  required String teamId,
  required String userId,
}) async {
  try {
    final teamDoc = _firestore.collection(AppConstants.teamsCollection).doc(teamId);
    final userDoc = _firestore.collection(AppConstants.usersCollection).doc(userId);

    await _firestore.runTransaction((transaction) async {
      // STEP 1: READ ALL DATA FIRST
      final teamSnapshot = await transaction.get(teamDoc);
      final userSnapshot = await transaction.get(userDoc);
      
      if (!teamSnapshot.exists) {
        throw 'Team not found';
      }
      
      if (!userSnapshot.exists) {
        throw 'User not found';
      }

      final team = TeamModel.fromDocument(teamSnapshot);
      final user = UserModel.fromDocument(userSnapshot);

      // Cannot remove if user is the only coach
      if (team.isCoach(userId) && team.coachIds.length <= 1) {
        throw 'Cannot remove the only coach';
      }

      // STEP 2: DO ALL WRITES
      
      // Remove member from team
      final updatedMembers = team.members.where((m) => m.userId != userId).toList();
      transaction.update(teamDoc, {
        'members': updatedMembers.map((m) => m.toMap()).toList(),
      });

      // Remove teamId from user's teamIds
      final updatedTeamIds = user.teamIds.where((id) => id != teamId).toList();
      final Map<String, dynamic> userUpdates = {
        'teamIds': updatedTeamIds,
      };

      // If this was the active team, clear it or set to another team
      if (user.activeTeamId == teamId) {
        userUpdates['activeTeamId'] = updatedTeamIds.isNotEmpty ? updatedTeamIds.first : null;
      }

      transaction.update(userDoc, userUpdates);
    });

    // STEP 3: Clean up user data (outside transaction)
    
    // Delete player stats
    final statsQuery = await _firestore
        .collection(AppConstants.statsCollection)
        .where('teamId', isEqualTo: teamId)
        .where('userId', isEqualTo: userId)
        .limit(1)
        .get();

    if (statsQuery.docs.isNotEmpty) {
      await statsQuery.docs.first.reference.delete();
    }

    // Remove user reactions from all team posts
    final postsQuery = await _firestore
        .collection(AppConstants.postsCollection)
        .where('teamId', isEqualTo: teamId)
        .get();

    final batch = _firestore.batch();
    int reactionsRemoved = 0;

    for (final postDoc in postsQuery.docs) {
      final postData = postDoc.data();
      final reactions = Map<String, String>.from(postData['reactions'] ?? {});
      
      if (reactions.containsKey(userId)) {
        reactions.remove(userId);
        batch.update(postDoc.reference, {'reactions': reactions});
        reactionsRemoved++;
      }
    }

    if (reactionsRemoved > 0) {
      await batch.commit();
    }

    // Note: We're not deleting events, lineups created by this user
    // as they may still be relevant to the team's history
    
  } catch (e) {
    throw 'Failed to remove member: $e';
  }
}
  // Update team info
  Future<void> updateTeam({
    required String teamId,
    String? name,
    String? logoUrl,
  }) async {
    try {
      final updates = <String, dynamic>{};
      
      if (name != null) updates['name'] = name;
      if (logoUrl != null) updates['logoUrl'] = logoUrl;

      await _firestore
          .collection(AppConstants.teamsCollection)
          .doc(teamId)
          .update(updates);
    } catch (e) {
      throw 'Failed to update team: $e';
    }
  }

  // Switch active team
  Future<void> switchActiveTeam({
    required String userId,
    required String teamId,
  }) async {
    try {
      // Verify user is a member of this team
      final userDoc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .get();

      final user = UserModel.fromDocument(userDoc);

      if (!user.teamIds.contains(teamId)) {
        throw 'You are not a member of this team';
      }

      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .update({'activeTeamId': teamId});
    } catch (e) {
      throw 'Failed to switch team: $e';
    }
  }
}