import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/stats_model.dart';
import '../../core/constants/app_constants.dart';

class StatsRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get or create stats for a player
  Future<StatsModel> getPlayerStats({
    required String teamId,
    required String userId,
  }) async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.statsCollection)
          .where('teamId', isEqualTo: teamId)
          .where('userId', isEqualTo: userId)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) {
        // Create new stats if they don't exist
        return await _createPlayerStats(teamId: teamId, userId: userId);
      }

      return StatsModel.fromDocument(snapshot.docs.first);
    } catch (e) {
      throw 'Failed to get player stats: $e';
    }
  }

  // Create new stats entry
  Future<StatsModel> _createPlayerStats({
    required String teamId,
    required String userId,
  }) async {
    try {
      final statsDoc = _firestore.collection(AppConstants.statsCollection).doc();

      final stats = StatsModel(
        id: statsDoc.id,
        teamId: teamId,
        userId: userId,
        goals: 0,
        assists: 0,
        matchesPlayed: 0,
        yellowCards: 0,
        redCards: 0,
        updatedAt: DateTime.now(),
      );

      await statsDoc.set(stats.toMap());
      return stats;
    } catch (e) {
      throw 'Failed to create player stats: $e';
    }
  }

  // Get all stats for a team
  Future<List<StatsModel>> getTeamStats(String teamId) async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.statsCollection)
          .where('teamId', isEqualTo: teamId)
          .get();

      return snapshot.docs
          .map((doc) => StatsModel.fromDocument(doc))
          .toList();
    } catch (e) {
      throw 'Failed to get team stats: $e';
    }
  }

  // Update player stats
  Future<void> updatePlayerStats({
    required String statsId,
    int? goals,
    int? assists,
    int? matchesPlayed,
    int? yellowCards,
    int? redCards,
  }) async {
    try {
      final updates = <String, dynamic>{
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      };

      if (goals != null) updates['goals'] = goals;
      if (assists != null) updates['assists'] = assists;
      if (matchesPlayed != null) updates['matchesPlayed'] = matchesPlayed;
      if (yellowCards != null) updates['yellowCards'] = yellowCards;
      if (redCards != null) updates['redCards'] = redCards;

      await _firestore
          .collection(AppConstants.statsCollection)
          .doc(statsId)
          .update(updates);
    } catch (e) {
      throw 'Failed to update player stats: $e';
    }
  }

  // Increment stats (add to existing values)
  Future<void> incrementStats({
    required String statsId,
    int goals = 0,
    int assists = 0,
    int matchesPlayed = 0,
    int yellowCards = 0,
    int redCards = 0,
  }) async {
    try {
      await _firestore
          .collection(AppConstants.statsCollection)
          .doc(statsId)
          .update({
        'goals': FieldValue.increment(goals),
        'assists': FieldValue.increment(assists),
        'matchesPlayed': FieldValue.increment(matchesPlayed),
        'yellowCards': FieldValue.increment(yellowCards),
        'redCards': FieldValue.increment(redCards),
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw 'Failed to increment stats: $e';
    }
  }

  // Reset player stats
  Future<void> resetPlayerStats(String statsId) async {
    try {
      await _firestore
          .collection(AppConstants.statsCollection)
          .doc(statsId)
          .update({
        'goals': 0,
        'assists': 0,
        'matchesPlayed': 0,
        'yellowCards': 0,
        'redCards': 0,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw 'Failed to reset stats: $e';
    }
  }

  // Delete stats
  Future<void> deletePlayerStats(String statsId) async {
    try {
      await _firestore
          .collection(AppConstants.statsCollection)
          .doc(statsId)
          .delete();
    } catch (e) {
      throw 'Failed to delete stats: $e';
    }
  }

  // Stream team stats
  Stream<List<StatsModel>> streamTeamStats(String teamId) {
    return _firestore
        .collection(AppConstants.statsCollection)
        .where('teamId', isEqualTo: teamId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => StatsModel.fromDocument(doc))
          .toList();
    });
  }
}