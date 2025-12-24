import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../domain/providers/auth_provider.dart';
import '../../../domain/providers/team_provider.dart';
import '../../../data/models/team_model.dart';

class TeamSwitcher extends StatelessWidget {
  const TeamSwitcher({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<AuthProvider, TeamProvider>(
      builder: (context, authProvider, teamProvider, child) {
        final currentUser = authProvider.currentUser;
        final currentTeam = teamProvider.currentTeam;
        final userTeams = teamProvider.userTeams;

        if (currentUser == null || userTeams.isEmpty) {
          return const SizedBox.shrink();
        }

        // If user only has one team, no need to show switcher
        if (userTeams.length == 1) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                const Icon(Icons.groups, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    currentTeam?.name ?? 'My Team',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        // Show dropdown if user has multiple teams
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.blue.shade200),
          ),
          child: Row(
            children: [
              const Icon(Icons.groups, size: 20, color: Colors.blue),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButton<String>(
                  value: currentTeam?.id,
                  isExpanded: true,
                  underline: const SizedBox.shrink(),
                  items: userTeams.map((TeamModel team) {
                    return DropdownMenuItem<String>(
                      value: team.id,
                      child: Row(
                        children: [
                          if (team.logoUrl != null)
                            CircleAvatar(
                              radius: 12,
                              backgroundImage: NetworkImage(team.logoUrl!),
                            )
                          else
                            const CircleAvatar(
                              radius: 12,
                              child: Icon(Icons.sports_soccer, size: 14),
                            ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              team.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: team.isCoach(currentUser.uid)
                                  ? Colors.blue
                                  : Colors.green,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              team.isCoach(currentUser.uid) ? 'Coach' : 'Player',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (String? newTeamId) async {
                    if (newTeamId != null && newTeamId != currentTeam?.id) {
                      final success = await teamProvider.switchTeam(
                        userId: currentUser.uid,
                        teamId: newTeamId,
                      );

                      if (!success && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              teamProvider.errorMessage ?? 'Failed to switch team',
                            ),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    }
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}