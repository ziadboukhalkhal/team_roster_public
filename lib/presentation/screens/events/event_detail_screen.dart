import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:team_roster/data/models/lineup_model.dart';
import '../../../domain/providers/auth_provider.dart';
import '../../../domain/providers/team_provider.dart';
import '../../../domain/providers/event_provider.dart';
import '../../../data/models/event_model.dart';
import '../../../data/models/user_model.dart';
import '../../../core/constants/app_constants.dart';
import '../../../domain/providers/lineup_provider.dart';
import '../lineups/lineup_view_screen.dart';
import '../lineups/lineup_builder_screen.dart';

class EventDetailScreen extends StatelessWidget {
  final EventModel event;

  const EventDetailScreen({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Event Details'),
        actions: [
          Consumer2<AuthProvider, TeamProvider>(
            builder: (context, authProvider, teamProvider, child) {
              final user = authProvider.currentUser;
              final team = teamProvider.currentTeam;

              // Only coaches can delete events
              if (user != null && team != null && team.isCoach(user.uid)) {
                return IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => _showDeleteDialog(context),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: Consumer<EventProvider>(
        builder: (context, eventProvider, child) {
          // Find the updated event from the provider
          final updatedEvent = eventProvider.events.firstWhere(
            (e) => e.id == event.id,
            orElse: () => event,
          );

          return EventDetailContent(event: updatedEvent);
        },
      ),
    );
  }

  Future<void> _showDeleteDialog(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Event'),
        content: const Text('Are you sure you want to delete this event?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      final eventProvider = Provider.of<EventProvider>(context, listen: false);
      final success = await eventProvider.deleteEvent(event.id, event.teamId);

      if (!context.mounted) return;

      if (success) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Event deleted'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(eventProvider.errorMessage ?? 'Failed to delete'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}



class EventDetailContent extends StatelessWidget {
  final EventModel event;

  const EventDetailContent({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('EEEE, MMMM d, y');
    final timeFormat = DateFormat('h:mm a');

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Event Type Badge
          Container(
  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
  decoration: BoxDecoration(
    color: _getEventTypeColor(event.type),
    borderRadius: BorderRadius.circular(20),
  ),
  child: Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(
        _getEventTypeIcon(event.type),
        color: Colors.white,
        size: 16,
      ),
      const SizedBox(width: 6),
      Text(
        event.type.toUpperCase(),
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    ],
  ),
),
          const SizedBox(height: 16),

          // Title
          Text(
            event.title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 24),

          // Date and Time
          _buildInfoRow(
            icon: Icons.calendar_today,
            label: 'Date',
            value: dateFormat.format(event.dateTime),
          ),
          const SizedBox(height: 12),
          _buildInfoRow(
            icon: Icons.access_time,
            label: 'Time',
            value: timeFormat.format(event.dateTime),
          ),
          const SizedBox(height: 12),
          _buildInfoRow(
            icon: Icons.location_on,
            label: 'Location',
            value: event.location,
          ),
          const SizedBox(height: 24),

          // Description
          if (event.description.isNotEmpty) ...[
            const Text(
              'Description',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              event.description,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 24),
          ],

          if (event.type == AppConstants.eventTypeMatch) ...[
  Consumer3<AuthProvider, TeamProvider, LineupProvider>(
    builder: (context, authProvider, teamProvider, lineupProvider, child) {
      final user = authProvider.currentUser;
      final team = teamProvider.currentTeam;

      // Check if lineup exists for this event
      final lineup = lineupProvider.lineups.firstWhere(
        (l) => l.eventId == event.id,
        orElse: () => LineupModel(
          id: '',
          teamId: '',
          eventId: '',
          eventTitle: '',
          players: [],
          formation: '',
          createdBy: '',
          createdAt: DateTime.now(),
          isPublished: false,
        ),
      );

      final hasLineup = lineup.id.isNotEmpty;
      final isCoach = user != null && team != null && team.isCoach(user.uid);

      return Card(
        color: Colors.blue.shade50,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.list_alt, color: Colors.blue),
                  const SizedBox(width: 8),
                  const Text(
                    'Match Lineup',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (!hasLineup) ...[
                const Text(
                  'No lineup created yet',
                  style: TextStyle(color: Colors.grey),
                ),
                if (isCoach) ...[
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const LineupBuilderScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Create Lineup'),
                  ),
                ],
              ] else ...[
                if (!lineup.isPublished && !isCoach)
                  const Text(
                    'Lineup not published yet',
                    style: TextStyle(color: Colors.grey),
                  )
                else ...[
                  Text(
                    'Formation: ${lineup.formation}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${lineup.starters.length} starters, ${lineup.substitutes.length} substitutes',
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => isCoach
                              ? LineupBuilderScreen(lineup: lineup)
                              : LineupViewScreen(lineup: lineup),
                        ),
                      );
                    },
                    child: Text(isCoach ? 'Edit Lineup' : 'View Lineup'),
                  ),
                ],
              ],
            ],
          ),
        ),
      );
    },
  ),
  const SizedBox(height: 24),
],

          // Availability Section
          const Text(
            'Your Availability',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Consumer<AuthProvider>(
            builder: (context, authProvider, child) {
              final userId = authProvider.currentUser?.uid;
              if (userId == null) return const SizedBox.shrink();

              final userStatus = event.getUserAvailability(userId);

              return Row(
                children: [
                  Expanded(
                    child: _buildAvailabilityButton(
                      context: context,
                      label: 'Yes',
                      icon: Icons.check_circle,
                      color: Colors.green,
                      isSelected: userStatus == AppConstants.availabilityYes,
                      onPressed: () => _updateAvailability(
                        context,
                        userId,
                        AppConstants.availabilityYes,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildAvailabilityButton(
                      context: context,
                      label: 'Maybe',
                      icon: Icons.help,
                      color: Colors.orange,
                      isSelected: userStatus == AppConstants.availabilityMaybe,
                      onPressed: () => _updateAvailability(
                        context,
                        userId,
                        AppConstants.availabilityMaybe,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildAvailabilityButton(
                      context: context,
                      label: 'No',
                      icon: Icons.cancel,
                      color: Colors.red,
                      isSelected: userStatus == AppConstants.availabilityNo,
                      onPressed: () => _updateAvailability(
                        context,
                        userId,
                        AppConstants.availabilityNo,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),

          // Team Availability Summary
          const Text(
            'Team Availability',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildAvailabilitySummary(
                  icon: Icons.check_circle,
                  color: Colors.green,
                  count: event.yesCount,
                  label: 'Available',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildAvailabilitySummary(
                  icon: Icons.help,
                  color: Colors.orange,
                  count: event.maybeCount,
                  label: 'Maybe',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildAvailabilitySummary(
                  icon: Icons.cancel,
                  color: Colors.red,
                  count: event.noCount,
                  label: 'Unavailable',
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Members List by Availability
          Consumer<TeamProvider>(
            builder: (context, teamProvider, child) {
              return _buildMembersList(context, teamProvider.teamMembers);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 16),
          ),
        ),
      ],
    );
  }

  Widget _buildAvailabilityButton({
    required BuildContext context,
    required String label,
    required IconData icon,
    required Color color,
    required bool isSelected,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected ? color : Colors.white,
        foregroundColor: isSelected ? Colors.white : color,
        side: BorderSide(color: color, width: 2),
        padding: const EdgeInsets.symmetric(vertical: 12),
      ),
      child: Column(
        children: [
          Icon(icon, size: 24),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildAvailabilitySummary({
    required IconData icon,
    required Color color,
    required int count,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            '$count',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMembersList(BuildContext context, List<UserModel> members) {
    final yesMembers = members
        .where((m) => event.getUserAvailability(m.uid) == AppConstants.availabilityYes)
        .toList();
    final maybeMembers = members
        .where((m) => event.getUserAvailability(m.uid) == AppConstants.availabilityMaybe)
        .toList();
    final noMembers = members
        .where((m) => event.getUserAvailability(m.uid) == AppConstants.availabilityNo)
        .toList();
    final noResponseMembers = members
        .where((m) => !event.hasUserResponded(m.uid))
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (yesMembers.isNotEmpty) ...[
          _buildMemberSection('Available', yesMembers, Colors.green),
          const SizedBox(height: 16),
        ],
        if (maybeMembers.isNotEmpty) ...[
          _buildMemberSection('Maybe', maybeMembers, Colors.orange),
          const SizedBox(height: 16),
        ],
        if (noMembers.isNotEmpty) ...[
          _buildMemberSection('Unavailable', noMembers, Colors.red),
          const SizedBox(height: 16),
        ],
        if (noResponseMembers.isNotEmpty) ...[
          _buildMemberSection('No Response', noResponseMembers, Colors.grey),
        ],
      ],
    );
  }

  Widget _buildMemberSection(String title, List<UserModel> members, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$title (${members.length})',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 8),
        ...members.map((member) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundImage: member.profileImageUrl != null
                        ? NetworkImage(member.profileImageUrl!)
                        : null,
                    child: member.profileImageUrl == null
                        ? Text(member.name[0].toUpperCase())
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Text(member.name),
                ],
              ),
            )),
      ],
    );
  }

  Future<void> _updateAvailability(
    BuildContext context,
    String userId,
    String status,
  ) async {
    final eventProvider = Provider.of<EventProvider>(context, listen: false);

    final success = await eventProvider.updateAvailability(
      eventId: event.id,
      userId: userId,
      status: status,
    );

    if (!context.mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Availability updated'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 1),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(eventProvider.errorMessage ?? 'Failed to update'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
  Color _getEventTypeColor(String type) {
  switch (type) {
    case 'match':
      return Colors.red;
    case 'training':
      return Colors.green;
    case 'other':
      return Colors.blue;
    default:
      return Colors.grey;
  }
}

IconData _getEventTypeIcon(String type) {
  switch (type) {
    case 'match':
      return Icons.sports_soccer;
    case 'training':
      return Icons.fitness_center;
    case 'other':
      return Icons.event;
    default:
      return Icons.calendar_today;
  }
}
}