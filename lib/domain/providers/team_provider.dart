import 'package:flutter/foundation.dart';
import '../../data/models/team_model.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/team_repository.dart';

class TeamProvider with ChangeNotifier {
  final TeamRepository _teamRepository = TeamRepository();

  TeamModel? _currentTeam; // Currently active team
  List<TeamModel> _userTeams = []; // All teams user belongs to
  List<UserModel> _teamMembers = [];
  bool _isLoading = false;
  String? _errorMessage;

  TeamModel? get currentTeam => _currentTeam;
  List<TeamModel> get userTeams => _userTeams;
  List<UserModel> get teamMembers => _teamMembers;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Get coaches from team members
  List<UserModel> get coaches {
    if (_currentTeam == null) return [];
    return _teamMembers
        .where((member) => _currentTeam!.coachIds.contains(member.uid))
        .toList();
  }

  // Get players from team members
  List<UserModel> get players {
    if (_currentTeam == null) return [];
    return _teamMembers
        .where((member) => _currentTeam!.playerIds.contains(member.uid))
        .toList();
  }

  // Check if current user is a coach in the active team
  bool isUserCoach(String userId) {
    return _currentTeam?.isCoach(userId) ?? false;
  }

  // Create team
  Future<bool> createTeam({
    required String name,
    required String userId,
    String? logoUrl,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentTeam = await _teamRepository.createTeam(
        name: name,
        createdBy: userId,
        logoUrl: logoUrl,
      );
      
      // Reload all user teams
      await loadUserTeams(userId);
      await loadTeamMembers();
      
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

  // Join team
  Future<bool> joinTeam({
    required String joinCode,
    required String userId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentTeam = await _teamRepository.joinTeam(
        joinCode: joinCode,
        userId: userId,
      );
      
      // Reload all user teams
      await loadUserTeams(userId);
      await loadTeamMembers();
      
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

  // Load all teams for a user
  Future<void> loadUserTeams(String userId) async {
    try {
      _userTeams = await _teamRepository.getUserTeams(userId);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Load a specific team (set as current)
  Future<void> loadTeam(String teamId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _currentTeam = await _teamRepository.getTeam(teamId);
      await loadTeamMembers();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Switch to a different team
  Future<bool> switchTeam({
    required String userId,
    required String teamId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _teamRepository.switchActiveTeam(userId: userId, teamId: teamId);
      await loadTeam(teamId);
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

  // Load team members
  Future<void> loadTeamMembers() async {
    if (_currentTeam == null) return;

    try {
      _teamMembers = await _teamRepository.getTeamMembers(_currentTeam!.id);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Promote to coach
  Future<bool> promoteToCoach(String userId) async {
    if (_currentTeam == null) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _teamRepository.promoteToCoach(
        teamId: _currentTeam!.id,
        userId: userId,
      );
      await loadTeam(_currentTeam!.id);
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

  // Demote to player
  Future<bool> demoteToPlayer(String userId) async {
    if (_currentTeam == null) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _teamRepository.demoteToPlayer(
        teamId: _currentTeam!.id,
        userId: userId,
      );
      await loadTeam(_currentTeam!.id);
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

  // Remove member
  Future<bool> removeMember(String userId) async {
    if (_currentTeam == null) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _teamRepository.removeMember(
        teamId: _currentTeam!.id,
        userId: userId,
      );
      await loadTeam(_currentTeam!.id);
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

  // Clear team data (for logout)
  void clearTeam() {
    _currentTeam = null;
    _userTeams = [];
    _teamMembers = [];
    notifyListeners();
  }
}