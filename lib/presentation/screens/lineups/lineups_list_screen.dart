import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../domain/providers/auth_provider.dart';
import '../../../domain/providers/team_provider.dart';
import '../../../domain/providers/lineup_provider.dart';
import '../../../data/models/lineup_model.dart';
import '../../widgets/common/loading_widget.dart';
import 'lineup_builder_screen.dart';
import 'lineup_view_screen.dart';

class LineupsListScreen extends StatefulWidget {
  const LineupsListScreen({super.key});

  @override
  State<LineupsListScreen> createState() => _LineupsListScreenState();
}

class _LineupsListScreenState extends State<LineupsListScreen> {
  @override
  void initState() {
    super.initState();
    _loadLineups();
  }

  Future<void> _loadLineups() async {
    final teamProvider = Provider.of<TeamProvider>(context, listen: false);
    final lineupProvider = Provider.of<LineupProvider>(context, listen: false);

    final teamId = teamProvider.currentTeam?.id;
    if (teamId != null) {
      await lineupProvider.loadTeamLineups(teamId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lineups'),
        actions: [
          Consumer2<AuthProvider, TeamProvider>(
            builder: (context, authProvider, teamProvider, child) {
              final user = authProvider.currentUser;
              final team = teamProvider.currentTeam;

              // Only coaches can create lineups
              if (user != null && team != null && team.isCoach(user.uid)) {
                return IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const LineupBuilderScreen(),
                      ),
                    );
                  },
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: Consumer3<AuthProvider, TeamProvider, LineupProvider>(
        builder: (context, authProvider, teamProvider, lineupProvider, child) {
          if (lineupProvider.isLoading) {
            return const LoadingWidget(message: 'Loading lineups...');
          }

          final user = authProvider.currentUser;
          final team = teamProvider.currentTeam;

          if (user == null || team == null) {
            return const Center(child: Text('No team selected'));
          }

          final isCoach = team.isCoach(user.uid);

          // Coaches see all lineups, players see only published ones
          final lineups = isCoach
              ? lineupProvider.lineups
              : lineupProvider.publishedLineups;

          if (lineups.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.list_alt,
                    size: 80,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    isCoach ? 'No lineups created yet' : 'No published lineups',
                    style: const TextStyle(
                      fontSize: 18,
                      color: Colors.grey,
                    ),
                  ),
                  if (isCoach) ...[
                    const SizedBox(height: 24),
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
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _loadLineups,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: lineups.length,
              itemBuilder: (context, index) {
                return LineupCard(
                  lineup: lineups[index],
                  isCoach: isCoach,
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class LineupCard extends StatelessWidget {
  final LineupModel lineup;
  final bool isCoach;

  const LineupCard({
    super.key,
    required this.lineup,
    required this.isCoach,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => isCoach
                  ? LineupBuilderScreen(lineup: lineup)
                  : LineupViewScreen(lineup: lineup),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      lineup.eventTitle,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (!lineup.isPublished && isCoach)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.orange,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'DRAFT',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  else if (lineup.isPublished)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'PUBLISHED',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.sports_soccer, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    'Formation: ${lineup.formation}',
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(width: 16),
                  const Icon(Icons.people, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    '${lineup.starters.length} starters, ${lineup.substitutes.length} subs',
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}