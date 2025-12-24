import 'package:flutter/foundation.dart';
import '../../data/models/event_model.dart';
import '../../data/repositories/event_repository.dart';

class EventProvider with ChangeNotifier {
  final EventRepository _eventRepository = EventRepository();

  List<EventModel> _events = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<EventModel> get events => _events;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Get upcoming events only
  List<EventModel> get upcomingEvents {
    return _events.where((event) => event.isUpcoming).toList();
  }

  // Get past events only
  List<EventModel> get pastEvents {
    return _events.where((event) => event.isPast).toList();
  }

  // Get events happening today
  List<EventModel> get todayEvents {
    return _events.where((event) => event.isToday).toList();
  }

  // Create event
  Future<bool> createEvent({
    required String teamId,
    required String title,
    required String description,
    required String type,
    required DateTime dateTime,
    required String location,
    required String createdBy,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _eventRepository.createEvent(
        teamId: teamId,
        title: title,
        description: description,
        type: type,
        dateTime: dateTime,
        location: location,
        createdBy: createdBy,
      );

      // Reload events
      await loadTeamEvents(teamId);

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

  // Load all events for a team
  Future<void> loadTeamEvents(String teamId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _events = await _eventRepository.getTeamEvents(teamId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update availability
  Future<bool> updateAvailability({
    required String eventId,
    required String userId,
    required String status,
  }) async {
    _errorMessage = null;

    try {
      await _eventRepository.updateAvailability(
        eventId: eventId,
        userId: userId,
        status: status,
      );

      // Update local event
      final eventIndex = _events.indexWhere((e) => e.id == eventId);
      if (eventIndex != -1) {
        final updatedAvailability = Map<String, String>.from(_events[eventIndex].availability);
        updatedAvailability[userId] = status;
        _events[eventIndex] = _events[eventIndex].copyWith(availability: updatedAvailability);
        notifyListeners();
      }

      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Delete event
  Future<bool> deleteEvent(String eventId, String teamId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _eventRepository.deleteEvent(eventId);
      await loadTeamEvents(teamId);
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

  // Clear events (for logout)
  void clearEvents() {
    _events = [];
    notifyListeners();
  }
}