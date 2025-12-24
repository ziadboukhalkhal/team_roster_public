import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/lineup_model.dart';
import '../../core/constants/app_constants.dart';

class LineupRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Create lineup
  Future<LineupModel> createLineup({
    required String teamId,
    required String eventId,
    required String eventTitle,
    required List<LineupPlayer> players,
    required String formation,
    required String createdBy,
  }) async {
    try {
      final lineupDoc = _firestore.collection(AppConstants.lineupsCollection).doc();

      final lineup = LineupModel(
        id: lineupDoc.id,
        teamId: teamId,
        eventId: eventId,
        eventTitle: eventTitle,
        players: players,
        formation: formation,
        createdBy: createdBy,
        createdAt: DateTime.now(),
        isPublished: false, // Draft by default
      );

      await lineupDoc.set(lineup.toMap());
      return lineup;
    } catch (e) {
      throw 'Failed to create lineup: $e';
    }
  }

  // Get lineup by ID
  Future<LineupModel?> getLineup(String lineupId) async {
    try {
      final doc = await _firestore
          .collection(AppConstants.lineupsCollection)
          .doc(lineupId)
          .get();

      if (!doc.exists) return null;
      return LineupModel.fromDocument(doc);
    } catch (e) {
      throw 'Failed to get lineup: $e';
    }
  }

  // Get lineup by event ID
  Future<LineupModel?> getLineupByEvent(String eventId) async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.lineupsCollection)
          .where('eventId', isEqualTo: eventId)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) return null;
      return LineupModel.fromDocument(snapshot.docs.first);
    } catch (e) {
      throw 'Failed to get lineup: $e';
    }
  }

  // Get all lineups for a team
  Future<List<LineupModel>> getTeamLineups(String teamId) async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.lineupsCollection)
          .where('teamId', isEqualTo: teamId)
          .get();

      final lineups = snapshot.docs
          .map((doc) => LineupModel.fromDocument(doc))
          .toList();

      // Sort by creation date (newest first)
      lineups.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return lineups;
    } catch (e) {
      throw 'Failed to get lineups: $e';
    }
  }

  // Stream lineups for a team
  Stream<List<LineupModel>> streamTeamLineups(String teamId) {
    return _firestore
        .collection(AppConstants.lineupsCollection)
        .where('teamId', isEqualTo: teamId)
        .snapshots()
        .map((snapshot) {
      final lineups = snapshot.docs
          .map((doc) => LineupModel.fromDocument(doc))
          .toList();

      // Sort by creation date (newest first)
      lineups.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return lineups;
    });
  }

  // Update lineup
  Future<void> updateLineup({
    required String lineupId,
    List<LineupPlayer>? players,
    String? formation,
    bool? isPublished,
  }) async {
    try {
      final updates = <String, dynamic>{};

      if (players != null) {
        updates['players'] = players.map((p) => p.toMap()).toList();
      }
      if (formation != null) updates['formation'] = formation;
      if (isPublished != null) updates['isPublished'] = isPublished;

      await _firestore
          .collection(AppConstants.lineupsCollection)
          .doc(lineupId)
          .update(updates);
    } catch (e) {
      throw 'Failed to update lineup: $e';
    }
  }

  // Publish lineup (make visible to players)
  Future<void> publishLineup(String lineupId) async {
    try {
      await _firestore
          .collection(AppConstants.lineupsCollection)
          .doc(lineupId)
          .update({'isPublished': true});
    } catch (e) {
      throw 'Failed to publish lineup: $e';
    }
  }

  // Unpublish lineup (hide from players)
  Future<void> unpublishLineup(String lineupId) async {
    try {
      await _firestore
          .collection(AppConstants.lineupsCollection)
          .doc(lineupId)
          .update({'isPublished': false});
    } catch (e) {
      throw 'Failed to unpublish lineup: $e';
    }
  }

  // Delete lineup
  Future<void> deleteLineup(String lineupId) async {
    try {
      await _firestore
          .collection(AppConstants.lineupsCollection)
          .doc(lineupId)
          .delete();
    } catch (e) {
      throw 'Failed to delete lineup: $e';
    }
  }
}