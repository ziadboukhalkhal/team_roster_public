import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../domain/providers/auth_provider.dart';
import '../../../domain/providers/team_provider.dart';
import '../../../domain/providers/event_provider.dart';
import '../../../domain/providers/lineup_provider.dart';
import '../../../data/models/lineup_model.dart';
import '../../../data/models/event_model.dart';
import '../../../data/models/user_model.dart';
import '../../../core/constants/app_constants.dart';
import '../../widgets/common/custom_button.dart';

class LineupBuilderScreen extends StatefulWidget {
  final LineupModel? lineup; // If editing existing lineup

  const LineupBuilderScreen({super.key, this.lineup});

  @override
  State<LineupBuilderScreen> createState() => _LineupBuilderScreenState();
}

class _LineupBuilderScreenState extends State<LineupBuilderScreen> {
  String? _selectedEventId;
  String _selectedFormation = '4-4-2';
  List<LineupPlayer> _selectedPlayers = [];


  @override
  void initState() {
    super.initState();
    if (widget.lineup != null) {
      _selectedEventId = widget.lineup!.eventId;
      _selectedFormation = widget.lineup!.formation;
      _selectedPlayers = List.from(widget.lineup!.players);
    }
  }

  void _togglePlayer(UserModel user, bool isStarter) {
    setState(() {
      final existingIndex = _selectedPlayers.indexWhere((p) => p.userId == user.uid);

      if (existingIndex >= 0) {
        // Remove player
        _selectedPlayers.removeAt(existingIndex);
      } else {
        // Add player
        _selectedPlayers.add(LineupPlayer(
          userId: user.uid,
          position: AppConstants.positions.first,
          jerseyNumber: _selectedPlayers.length + 1,
          isStarter: isStarter,
        ));
      }
    });
  }

  void _updatePlayerPosition(String userId, String position) {
    setState(() {
      final index = _selectedPlayers.indexWhere((p) => p.userId == userId);
      if (index >= 0) {
        _selectedPlayers[index] = _selectedPlayers[index].copyWith(position: position);
      }
    });
  }

  void _updateJerseyNumber(String userId, int number) {
    setState(() {
      final index = _selectedPlayers.indexWhere((p) => p.userId == userId);
      if (index >= 0) {
        _selectedPlayers[index] = _selectedPlayers[index].copyWith(jerseyNumber: number);
      }
    });
  }

  void _moveToStarters(String userId) {
    setState(() {
      final index = _selectedPlayers.indexWhere((p) => p.userId == userId);
      if (index >= 0) {
        _selectedPlayers[index] = _selectedPlayers[index].copyWith(isStarter: true);
      }
    });
  }

  void _moveToSubstitutes(String userId) {
    setState(() {
      final index = _selectedPlayers.indexWhere((p) => p.userId == userId);
      if (index >= 0) {
        _selectedPlayers[index] = _selectedPlayers[index].copyWith(isStarter: false);
      }
    });
  }

  Future<void> _saveLineup({required bool publish}) async {
    if (_selectedEventId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an event')),
      );
      return;
    }

    if (_selectedPlayers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one player')),
      );
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final teamProvider = Provider.of<TeamProvider>(context, listen: false);
    final eventProvider = Provider.of<EventProvider>(context, listen: false);
    final lineupProvider = Provider.of<LineupProvider>(context, listen: false);

    final user = authProvider.currentUser;
    final team = teamProvider.currentTeam;

    if (user == null || team == null) return;

    final event = eventProvider.events.firstWhere((e) => e.id == _selectedEventId);

    bool success;

    if (widget.lineup == null) {
      // Create new lineup
      success = await lineupProvider.createLineup(
        teamId: team.id,
        eventId: _selectedEventId!,
        eventTitle: event.title,
        players: _selectedPlayers,
        formation: _selectedFormation,
        createdBy: user.uid,
      );

      if (success && publish) {
        await lineupProvider.publishLineup(lineupProvider.currentLineup!.id, team.id);
      }
    } else {
      // Update existing lineup
      success = await lineupProvider.updateLineup(
        lineupId: widget.lineup!.id,
        teamId: team.id,
        players: _selectedPlayers,
        formation: _selectedFormation,
        isPublished: publish,
      );
    }

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(publish ? 'Lineup published!' : 'Lineup saved as draft'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(lineupProvider.errorMessage ?? 'Failed to save lineup'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.lineup == null ? 'Create Lineup' : 'Edit Lineup'),
        actions: [
          if (widget.lineup != null)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () => _deleteLineup(),
            ),
        ],
      ),
      body: Consumer3<EventProvider, TeamProvider, LineupProvider>(
        builder: (context, eventProvider, teamProvider, lineupProvider, child) {
          final matchEvents = eventProvider.upcomingEvents
              .where((e) => e.type == AppConstants.eventTypeMatch)
              .toList();

          final teamMembers = teamProvider.teamMembers;
          final starters = _selectedPlayers.where((p) => p.isStarter).toList();
          final substitutes = _selectedPlayers.where((p) => !p.isStarter).toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Event Selection
                const Text(
                  'Select Match',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _selectedEventId,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'Choose a match event',
                  ),
                  items: matchEvents.map((event) {
                    return DropdownMenuItem(
                      value: event.id,
                      child: Text(event.title),
                    );
                  }).toList(),
                  onChanged: widget.lineup == null
                      ? (value) {
                          setState(() {
                            _selectedEventId = value;
                          });
                        }
                      : null, // Can't change event for existing lineup
                ),
                const SizedBox(height: 16),

                // Formation Selection
                const Text(
                  'Formation',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  initialValue: _selectedFormation,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'e.g., 4-4-2, 4-3-3, 3-5-2',
                    labelText: 'Formation',
                    prefixIcon: Icon(Icons.grid_on),
                    helperText: 'Enter formation (e.g., 4-4-2)',
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Formation is required';
                    }
                    // Check if it matches pattern like 4-4-2, 3-5-2, etc.
                    final regex = RegExp(r'^\d+-\d+(-\d+)*$');
                    if (!regex.hasMatch(value.trim())) {
                      return 'Format should be like 4-4-2 or 3-5-2';
                    }
                    return null;
                  },
                  onChanged: (value) {
                    setState(() {
                      _selectedFormation = value.trim().isEmpty ? '4-4-2' : value.trim();
                    });
                  },
                ),
                const SizedBox(height: 24),

                // Starters Section
                const Text(
                  'Starters',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                if (starters.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text(
                        'No starters selected. Tap on players below to add.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  )
                else
                  ...starters.map((lineupPlayer) {
                    final user = teamMembers.firstWhere((m) => m.uid == lineupPlayer.userId);
                    return _buildPlayerCard(
                      user: user,
                      lineupPlayer: lineupPlayer,
                      isStarter: true,
                    );
                  }),
                const SizedBox(height: 16),

                // Substitutes Section
                const Text(
                  'Substitutes',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                if (substitutes.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text(
                        'No substitutes selected.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  )
                else
                  ...substitutes.map((lineupPlayer) {
                    final user = teamMembers.firstWhere((m) => m.uid == lineupPlayer.userId);
                    return _buildPlayerCard(
                      user: user,
                      lineupPlayer: lineupPlayer,
                      isStarter: false,
                    );
                  }),
                const SizedBox(height: 24),

                // Available Players
const Text(
  'Available Players',
  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
),
const SizedBox(height: 8),
...teamMembers.map((user) {
  final isSelected = _selectedPlayers.any((p) => p.userId == user.uid);
  if (isSelected) return const SizedBox.shrink();

  return Card(
    child: ListTile(
      leading: CircleAvatar(
        backgroundImage: user.profileImageUrl != null
            ? NetworkImage(user.profileImageUrl!)
            : null,
        child: user.profileImageUrl == null
            ? Text(user.name[0].toUpperCase())
            : null,
      ),
      title: Text(user.name),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: () => _togglePlayer(user, true),
            icon: const Icon(Icons.add_circle, color: Colors.blue),
            tooltip: 'Add as Starter',
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: () => _togglePlayer(user, false),
            icon: const Icon(Icons.add_circle_outline, color: Colors.green),
            tooltip: 'Add as Sub',
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    ),
  );
}),
                const SizedBox(height: 24),

                // Save Buttons
                CustomButton(
                  text: 'Publish Lineup',
                  onPressed: () => _saveLineup(publish: true),
                  isLoading: lineupProvider.isLoading,
                ),
                const SizedBox(height: 12),
                CustomButton(
                  text: 'Save as Draft',
                  onPressed: () => _saveLineup(publish: false),
                  isLoading: lineupProvider.isLoading,
                  backgroundColor: Colors.grey,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPlayerCard({
    required UserModel user,
    required LineupPlayer lineupPlayer,
    required bool isStarter,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundImage: user.profileImageUrl != null
                      ? NetworkImage(user.profileImageUrl!)
                      : null,
                  child: user.profileImageUrl == null
                      ? Text(user.name[0].toUpperCase())
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${lineupPlayer.position} • #${lineupPlayer.jerseyNumber}',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.red),
                  onPressed: () => _togglePlayer(user, isStarter),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<String>(
                    value: lineupPlayer.position,
                    decoration: const InputDecoration(
                      labelText: 'Position',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    items: AppConstants.positions.map((pos) {
                      return DropdownMenuItem(value: pos, child: Text(pos));
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        _updatePlayerPosition(user.uid, value);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    initialValue: lineupPlayer.jerseyNumber.toString(),
                    decoration: const InputDecoration(
                      labelText: '#',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      final number = int.tryParse(value);
                      if (number != null) {
                        _updateJerseyNumber(user.uid, number);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    if (isStarter) {
                      _moveToSubstitutes(user.uid);
                    } else {
                      _moveToStarters(user.uid);
                    }
                  },
                  child: Icon(
                    isStarter ? Icons.arrow_downward : Icons.arrow_upward,
                    size: 20,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteLineup() async {
    if (widget.lineup == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Lineup'),
        content: const Text('Are you sure you want to delete this lineup?'),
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

    if (confirm == true && mounted) {
      final teamProvider = Provider.of<TeamProvider>(context, listen: false);
      final lineupProvider = Provider.of<LineupProvider>(context, listen: false);

      final success = await lineupProvider.deleteLineup(
        widget.lineup!.id,
        teamProvider.currentTeam!.id,
      );

      if (!mounted) return;

      if (success) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Lineup deleted'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(lineupProvider.errorMessage ?? 'Failed to delete'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}