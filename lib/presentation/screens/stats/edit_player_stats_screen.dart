import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../domain/providers/team_provider.dart';
import '../../../domain/providers/stats_provider.dart';
import '../../../data/models/stats_model.dart';
import '../../../data/models/user_model.dart';
import '../../widgets/common/custom_button.dart';

class EditPlayerStatsScreen extends StatefulWidget {
  final StatsModel stats;
  final UserModel user;

  const EditPlayerStatsScreen({
    super.key,
    required this.stats,
    required this.user,
  });

  @override
  State<EditPlayerStatsScreen> createState() => _EditPlayerStatsScreenState();
}

class _EditPlayerStatsScreenState extends State<EditPlayerStatsScreen> {
  late int _goals;
  late int _assists;
  late int _matchesPlayed;
  late int _yellowCards;
  late int _redCards;

  @override
  void initState() {
    super.initState();
    _goals = widget.stats.goals;
    _assists = widget.stats.assists;
    _matchesPlayed = widget.stats.matchesPlayed;
    _yellowCards = widget.stats.yellowCards;
    _redCards = widget.stats.redCards;
  }

  Future<void> _saveStats() async {
    final teamProvider = Provider.of<TeamProvider>(context, listen: false);
    final statsProvider = Provider.of<StatsProvider>(context, listen: false);

    final teamId = teamProvider.currentTeam?.id;
    if (teamId == null) return;

    final success = await statsProvider.updatePlayerStats(
      statsId: widget.stats.id,
      teamId: teamId,
      goals: _goals,
      assists: _assists,
      matchesPlayed: _matchesPlayed,
      yellowCards: _yellowCards,
      redCards: _redCards,
    );

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Stats updated successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(statsProvider.errorMessage ?? 'Failed to update stats'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _resetStats() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Stats'),
        content: Text('Reset all stats for ${widget.user.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final teamProvider = Provider.of<TeamProvider>(context, listen: false);
      final statsProvider = Provider.of<StatsProvider>(context, listen: false);

      final teamId = teamProvider.currentTeam?.id;
      if (teamId == null) return;

      final success = await statsProvider.resetPlayerStats(
        widget.stats.id,
        teamId,
      );

      if (!mounted) return;

      if (success) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Stats reset successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Stats'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _resetStats,
            tooltip: 'Reset Stats',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Player Info
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundImage: widget.user.profileImageUrl != null
                          ? NetworkImage(widget.user.profileImageUrl!)
                          : null,
                      child: widget.user.profileImageUrl == null
                          ? Text(
                              widget.user.name[0].toUpperCase(),
                              style: const TextStyle(fontSize: 24),
                            )
                          : null,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.user.name,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            widget.user.email,
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Stats Controls
            _buildStatControl(
              label: 'Goals',
              icon: Icons.sports_soccer,
              color: Colors.green,
              value: _goals,
              onChanged: (value) => setState(() => _goals = value),
            ),
            const SizedBox(height: 16),

            _buildStatControl(
              label: 'Assists',
              icon: Icons.assistant_photo,
              color: Colors.blue,
              value: _assists,
              onChanged: (value) => setState(() => _assists = value),
            ),
            const SizedBox(height: 16),

            _buildStatControl(
              label: 'Matches Played',
              icon: Icons.event,
              color: Colors.purple,
              value: _matchesPlayed,
              onChanged: (value) => setState(() => _matchesPlayed = value),
            ),
            const SizedBox(height: 16),

            _buildStatControl(
              label: 'Yellow Cards',
              icon: Icons.rectangle,
              color: Colors.yellow[700]!,
              value: _yellowCards,
              onChanged: (value) => setState(() => _yellowCards = value),
            ),
            const SizedBox(height: 16),

            _buildStatControl(
              label: 'Red Cards',
              icon: Icons.rectangle,
              color: Colors.red,
              value: _redCards,
              onChanged: (value) => setState(() => _redCards = value),
            ),
            const SizedBox(height: 32),

            // Save Button
            Consumer<StatsProvider>(
              builder: (context, statsProvider, child) {
                return CustomButton(
                  text: 'Save Stats',
                  onPressed: _saveStats,
                  isLoading: statsProvider.isLoading,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatControl({
    required String label,
    required IconData icon,
    required Color color,
    required int value,
    required ValueChanged<int> onChanged,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Decrement Button
                IconButton(
                  onPressed: value > 0
                      ? () => onChanged(value - 1)
                      : null,
                  icon: const Icon(Icons.remove_circle),
                  color: Colors.red,
                  iconSize: 40,
                ),
                const SizedBox(width: 24),

                // Value Display
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    shape: BoxShape.circle,
                    border: Border.all(color: color, width: 3),
                  ),
                  child: Center(
                    child: Text(
                      '$value',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 24),

                // Increment Button
                IconButton(
                  onPressed: () => onChanged(value + 1),
                  icon: const Icon(Icons.add_circle),
                  color: Colors.green,
                  iconSize: 40,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Quick Add Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton(
                  onPressed: () => onChanged(value + 5),
                  child: const Text('+5'),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () => onChanged(value + 10),
                  child: const Text('+10'),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: value >= 5 ? () => onChanged(value - 5) : null,
                  child: const Text('-5'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}