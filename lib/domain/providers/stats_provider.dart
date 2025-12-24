import 'package:flutter/foundation.dart';
import '../../data/models/stats_model.dart';
import '../../data/repositories/stats_repository.dart';

class StatsProvider with ChangeNotifier {
  final StatsRepository _statsRepository = StatsRepository();

  List<StatsModel> _teamStats = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<StatsModel> get teamStats => _teamStats;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Get top scorers
  List<StatsModel> get topScorers {
    final sorted = List<StatsModel>.from(_teamStats);
    sorted.sort((a, b) => b.goals.compareTo(a.goals));
    return sorted.take(10).toList();
  }

  // Get top assist providers
  List<StatsModel> get topAssists {
    final sorted = List<StatsModel>.from(_teamStats);
    sorted.sort((a, b) => b.assists.compareTo(a.assists));
    return sorted.take(10).toList();
  }

  // Load all team stats (and create if missing)
Future<void> loadTeamStats(String teamId, {List<String>? memberIds}) async {
  _isLoading = true;
  notifyListeners();

  try {
    _teamStats = await _statsRepository.getTeamStats(teamId);

    // If memberIds provided, ensure all members have stats
    if (memberIds != null) {
      final existingUserIds = _teamStats.map((s) => s.userId).toSet();

      for (final userId in memberIds) {
        if (!existingUserIds.contains(userId)) {
          // Create stats for this member
          final newStats = await _statsRepository.getPlayerStats(
            teamId: teamId,
            userId: userId,
          );
          _teamStats.add(newStats);
        }
      }
    }

    _isLoading = false;
    notifyListeners();
  } catch (e) {
    _errorMessage = e.toString();
    _isLoading = false;
    notifyListeners();
  }
}

  // Get player stats
  Future<StatsModel?> getPlayerStats({
    required String teamId,
    required String userId,
  }) async {
    try {
      return await _statsRepository.getPlayerStats(
        teamId: teamId,
        userId: userId,
      );
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  // Update player stats
  Future<bool> updatePlayerStats({
    required String statsId,
    required String teamId,
    int? goals,
    int? assists,
    int? matchesPlayed,
    int? yellowCards,
    int? redCards,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _statsRepository.updatePlayerStats(
        statsId: statsId,
        goals: goals,
        assists: assists,
        matchesPlayed: matchesPlayed,
        yellowCards: yellowCards,
        redCards: redCards,
      );

      await loadTeamStats(teamId);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Increment stats (add to existing)
  Future<bool> incrementStats({
    required String statsId,
    required String teamId,
    int goals = 0,
    int assists = 0,
    int matchesPlayed = 0,
    int yellowCards = 0,
    int redCards = 0,
  }) async {
    _errorMessage = null;

    try {
      await _statsRepository.incrementStats(
        statsId: statsId,
        goals: goals,
        assists: assists,
        matchesPlayed: matchesPlayed,
        yellowCards: yellowCards,
        redCards: redCards,
      );

      await loadTeamStats(teamId);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Reset player stats
  Future<bool> resetPlayerStats(String statsId, String teamId) async {
    _errorMessage = null;

    try {
      await _statsRepository.resetPlayerStats(statsId);
      await loadTeamStats(teamId);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Clear stats (for logout)
  void clearStats() {
    _teamStats = [];
    notifyListeners();
  }
}