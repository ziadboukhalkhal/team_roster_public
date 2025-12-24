import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../domain/providers/team_provider.dart';
import '../../../data/models/lineup_model.dart';
import '../../../data/models/user_model.dart';

class LineupViewScreen extends StatelessWidget {
  final LineupModel lineup;

  const LineupViewScreen({super.key, required this.lineup});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Match Lineup'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Event Title
            Text(
              lineup.eventTitle,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),

            // Formation
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Formation: ${lineup.formation}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 24),

            // Starting XI
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green, width: 2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.stars, color: Colors.green),
                      SizedBox(width: 8),
                      Text(
                        'STARTING XI',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Consumer<TeamProvider>(
                    builder: (context, teamProvider, child) {
                      return _buildPlayersList(
                        context,
                        lineup.starters,
                        teamProvider.teamMembers,
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Substitutes
            if (lineup.substitutes.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange, width: 2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.people, color: Colors.orange),
                        SizedBox(width: 8),
                        Text(
                          'SUBSTITUTES',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Consumer<TeamProvider>(
                      builder: (context, teamProvider, child) {
                        return _buildPlayersList(
                          context,
                          lineup.substitutes,
                          teamProvider.teamMembers,
                        );
                      },
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayersList(
    BuildContext context,
    List<LineupPlayer> lineupPlayers,
    List<UserModel> teamMembers,
  ) {
    // Group by position
    final goalkeepers = lineupPlayers.where((p) => p.position == 'Goalkeeper').toList();
    final defenders = lineupPlayers.where((p) => p.position == 'Defender').toList();
    final midfielders = lineupPlayers.where((p) => p.position == 'Midfielder').toList();
    final forwards = lineupPlayers.where((p) => p.position == 'Forward').toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (goalkeepers.isNotEmpty) ...[
          _buildPositionSection('Goalkeepers', goalkeepers, teamMembers),
          const SizedBox(height: 16),
        ],
        if (defenders.isNotEmpty) ...[
          _buildPositionSection('Defenders', defenders, teamMembers),
          const SizedBox(height: 16),
        ],
        if (midfielders.isNotEmpty) ...[
          _buildPositionSection('Midfielders', midfielders, teamMembers),
          const SizedBox(height: 16),
        ],
        if (forwards.isNotEmpty) ...[
          _buildPositionSection('Forwards', forwards, teamMembers),
        ],
      ],
    );
  }

  Widget _buildPositionSection(
    String title,
    List<LineupPlayer> players,
    List<UserModel> teamMembers,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 8),
        ...players.map((lineupPlayer) {
          final user = teamMembers.firstWhere(
            (m) => m.uid == lineupPlayer.userId,
            orElse: () => UserModel(
              uid: '',
              email: '',
              name: 'Unknown',
              createdAt: DateTime.now(),
            ),
          );

          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                // Jersey Number
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      '${lineupPlayer.jerseyNumber}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Player Info
                CircleAvatar(
                  radius: 20,
                  backgroundImage: user.profileImageUrl != null
                      ? NetworkImage(user.profileImageUrl!)
                      : null,
                  child: user.profileImageUrl == null
                      ? Text(user.name[0].toUpperCase())
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    user.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}