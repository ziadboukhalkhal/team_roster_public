import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/event_model.dart';
import '../../core/constants/app_constants.dart';

class EventRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Create event
  Future<EventModel> createEvent({
    required String teamId,
    required String title,
    required String description,
    required String type,
    required DateTime dateTime,
    required String location,
    required String createdBy,
  }) async {
    try {
      final eventDoc = _firestore.collection(AppConstants.eventsCollection).doc();

      final event = EventModel(
        id: eventDoc.id,
        teamId: teamId,
        title: title,
        description: description,
        type: type,
        dateTime: dateTime,
        location: location,
        createdBy: createdBy,
        availability: {}, // Empty initially
        createdAt: DateTime.now(),
      );

      await eventDoc.set(event.toMap());
      return event;
    } catch (e) {
      throw 'Failed to create event: $e';
    }
  }

  // Get all events for a team
  Future<List<EventModel>> getTeamEvents(String teamId) async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.eventsCollection)
          .where('teamId', isEqualTo: teamId)
          .orderBy('dateTime', descending: false)
          .get();

      return snapshot.docs
          .map((doc) => EventModel.fromDocument(doc))
          .toList();
    } catch (e) {
      throw 'Failed to get events: $e';
    }
  }

  // Stream events for a team
  Stream<List<EventModel>> streamTeamEvents(String teamId) {
    return _firestore
        .collection(AppConstants.eventsCollection)
        .where('teamId', isEqualTo: teamId)
        .orderBy('dateTime', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => EventModel.fromDocument(doc))
          .toList();
    });
  }

  // Get single event
  Future<EventModel?> getEvent(String eventId) async {
    try {
      final doc = await _firestore
          .collection(AppConstants.eventsCollection)
          .doc(eventId)
          .get();

      if (!doc.exists) return null;
      return EventModel.fromDocument(doc);
    } catch (e) {
      throw 'Failed to get event: $e';
    }
  }

  // Update availability
  Future<void> updateAvailability({
    required String eventId,
    required String userId,
    required String status, // 'yes', 'no', or 'maybe'
  }) async {
    try {
      await _firestore
          .collection(AppConstants.eventsCollection)
          .doc(eventId)
          .update({
        'availability.$userId': status,
      });
    } catch (e) {
      throw 'Failed to update availability: $e';
    }
  }

  // Remove availability (user hasn't decided)
  Future<void> removeAvailability({
    required String eventId,
    required String userId,
  }) async {
    try {
      await _firestore
          .collection(AppConstants.eventsCollection)
          .doc(eventId)
          .update({
        'availability.$userId': FieldValue.delete(),
      });
    } catch (e) {
      throw 'Failed to remove availability: $e';
    }
  }

  // Update event
  Future<void> updateEvent({
    required String eventId,
    String? title,
    String? description,
    String? type,
    DateTime? dateTime,
    String? location,
  }) async {
    try {
      final updates = <String, dynamic>{};

      if (title != null) updates['title'] = title;
      if (description != null) updates['description'] = description;
      if (type != null) updates['type'] = type;
      if (dateTime != null) updates['dateTime'] = Timestamp.fromDate(dateTime);
      if (location != null) updates['location'] = location;

      await _firestore
          .collection(AppConstants.eventsCollection)
          .doc(eventId)
          .update(updates);
    } catch (e) {
      throw 'Failed to update event: $e';
    }
  }

  // Delete event
  Future<void> deleteEvent(String eventId) async {
    try {
      await _firestore
          .collection(AppConstants.eventsCollection)
          .doc(eventId)
          .delete();
    } catch (e) {
      throw 'Failed to delete event: $e';
    }
  }

  // Get upcoming events only
  Future<List<EventModel>> getUpcomingEvents(String teamId) async {
    try {
      final now = DateTime.now();
      final snapshot = await _firestore
          .collection(AppConstants.eventsCollection)
          .where('teamId', isEqualTo: teamId)
          .where('dateTime', isGreaterThanOrEqualTo: Timestamp.fromDate(now))
          .orderBy('dateTime', descending: false)
          .get();

      return snapshot.docs
          .map((doc) => EventModel.fromDocument(doc))
          .toList();
    } catch (e) {
      throw 'Failed to get upcoming events: $e';
    }
  }

  // Get past events only
  Future<List<EventModel>> getPastEvents(String teamId) async {
    try {
      final now = DateTime.now();
      final snapshot = await _firestore
          .collection(AppConstants.eventsCollection)
          .where('teamId', isEqualTo: teamId)
          .where('dateTime', isLessThan: Timestamp.fromDate(now))
          .orderBy('dateTime', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => EventModel.fromDocument(doc))
          .toList();
    } catch (e) {
      throw 'Failed to get past events: $e';
    }
  }
}