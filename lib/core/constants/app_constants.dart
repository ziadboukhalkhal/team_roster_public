class AppConstants {
  // App Info
  static const String appName = 'TeamRoster';
  static const String appVersion = '1.0.0';
  
  // Firebase Collections
  static const String usersCollection = 'users';
  static const String teamsCollection = 'teams';
  static const String eventsCollection = 'events';
  static const String lineupsCollection = 'lineups';
  static const String statsCollection = 'stats';
  static const String postsCollection = 'posts';
  
  // User Roles
  static const String roleCoach = 'coach';
  static const String rolePlayer = 'player';
  
  // Event Types
  static const String eventTypeMatch = 'match';
  static const String eventTypeTraining = 'training';
  static const String eventTypeOther = 'other';

  
  // Availability Status
  static const String availabilityYes = 'yes';
  static const String availabilityNo = 'no';
  static const String availabilityMaybe = 'maybe';
  
  // Lineup Positions
  static const List<String> positions = [
    'Goalkeeper',
    'Defender',
    'Midfielder',
    'Forward',
  ];
}