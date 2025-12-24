import 'package:flutter/foundation.dart';
import '../../data/models/lineup_model.dart';
import '../../data/repositories/lineup_repository.dart';

class LineupProvider with ChangeNotifier {
  final LineupRepository _lineupRepository = LineupRepository();

  List<LineupModel> _lineups = [];
  LineupModel? _currentLineup;
  bool _isLoading = false;
  String? _errorMessage;

  List<LineupModel> get lineups => _lineups;
  LineupModel? get currentLineup => _currentLineup;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Get published lineups only (for players)
  List<LineupModel> get publishedLineups {
    return _lineups.where((lineup) => lineup.isPublished).toList();
  }

  // Create lineup
  Future<bool> createLineup({
    required String teamId,
    required String eventId,
    required String eventTitle,
    required List<LineupPlayer> players,
    required String formation,
    required String createdBy,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentLineup = await _lineupRepository.createLineup(
        teamId: teamId,
        eventId: eventId,
        eventTitle: eventTitle,
        players: players,
        formation: formation,
        createdBy: createdBy,
      );

      await loadTeamLineups(teamId);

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

  // Load all lineups for a team
  Future<void> loadTeamLineups(String teamId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _lineups = await _lineupRepository.getTeamLineups(teamId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load lineup by event ID
  Future<void> loadLineupByEvent(String eventId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _currentLineup = await _lineupRepository.getLineupByEvent(eventId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load specific lineup
  Future<void> loadLineup(String lineupId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _currentLineup = await _lineupRepository.getLineup(lineupId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update lineup
  Future<bool> updateLineup({
    required String lineupId,
    required String teamId,
    List<LineupPlayer>? players,
    String? formation,
    bool? isPublished,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _lineupRepository.updateLineup(
        lineupId: lineupId,
        players: players,
        formation: formation,
        isPublished: isPublished,
      );

      await loadTeamLineups(teamId);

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

  // Publish lineup
  Future<bool> publishLineup(String lineupId, String teamId) async {
    _errorMessage = null;

    try {
      await _lineupRepository.publishLineup(lineupId);
      await loadTeamLineups(teamId);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Unpublish lineup
  Future<bool> unpublishLineup(String lineupId, String teamId) async {
    _errorMessage = null;

    try {
      await _lineupRepository.unpublishLineup(lineupId);
      await loadTeamLineups(teamId);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Delete lineup
  Future<bool> deleteLineup(String lineupId, String teamId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _lineupRepository.deleteLineup(lineupId);
      await loadTeamLineups(teamId);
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

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Clear lineups (for logout)
  void clearLineups() {
    _lineups = [];
    _currentLineup = null;
    notifyListeners();
  }
}