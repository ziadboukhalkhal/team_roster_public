import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../domain/providers/auth_provider.dart';
import '../../../domain/providers/team_provider.dart';
import '../../../domain/providers/stats_provider.dart';
import '../../../data/models/stats_model.dart';
import '../../../data/models/user_model.dart';
import '../../widgets/common/loading_widget.dart';
import 'edit_player_stats_screen.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  String _selectedTab = 'all'; // 'all', 'goals', 'assists'

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
  final teamProvider = Provider.of<TeamProvider>(context, listen: false);
  final statsProvider = Provider.of<StatsProvider>(context, listen: false);

  final teamId = teamProvider.currentTeam?.id;
  if (teamId != null) {
    // Get all team member IDs
    final memberIds = teamProvider.teamMembers.map((m) => m.uid).toList();
    
    // Load stats and create for members who don't have any
    await statsProvider.loadTeamStats(teamId, memberIds: memberIds);
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Player Stats'),
      ),
      body: Consumer3<AuthProvider, TeamProvider, StatsProvider>(
        builder: (context, authProvider, teamProvider, statsProvider, child) {
          if (statsProvider.isLoading) {
            return const LoadingWidget(message: 'Loading stats...');
          }

          final user = authProvider.currentUser;
          final team = teamProvider.currentTeam;
          final teamMembers = teamProvider.teamMembers;

          if (user == null || team == null) {
            return const Center(child: Text('No team selected'));
          }

          final isCoach = team.isCoach(user.uid);

          // Get stats to display based on selected tab
          List<StatsModel> displayStats;
          switch (_selectedTab) {
            case 'goals':
              displayStats = statsProvider.topScorers;
              break;
            case 'assists':
              displayStats = statsProvider.topAssists;
              break;
            default:
              displayStats = statsProvider.teamStats;
          }

          // Sort by total goal contributions for 'all' tab
          if (_selectedTab == 'all') {
            displayStats.sort((a, b) => b.goalContributions.compareTo(a.goalContributions));
          }

          return Column(
            children: [
              // Tab Selector
              Container(
                margin: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildTab('All Stats', 'all'),
                    ),
                    Expanded(
                      child: _buildTab('Top Scorers', 'goals'),
                    ),
                    Expanded(
                      child: _buildTab('Top Assists', 'assists'),
                    ),
                  ],
                ),
              ),

              // Stats List
              Expanded(
                child: displayStats.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.bar_chart,
                              size: 80,
                              color: Colors.grey,
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'No stats recorded yet',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey,
                              ),
                            ),
                            if (isCoach) ...[
                              const SizedBox(height: 24),
                              const Text(
                                'Add stats by tapping on a player',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ],
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadStats,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: displayStats.length,
                          itemBuilder: (context, index) {
                            final stats = displayStats[index];
                            final member = teamMembers.firstWhere(
                              (m) => m.uid == stats.userId,
                              orElse: () => UserModel(
                                uid: '',
                                email: '',
                                name: 'Unknown',
                                createdAt: DateTime.now(),
                              ),
                            );

                            return StatsCard(
                              stats: stats,
                              user: member,
                              rank: index + 1,
                              isCoach: isCoach,
                              highlightStat: _selectedTab,
                            );
                          },
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTab(String label, String value) {
    final isSelected = _selectedTab == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTab = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

class StatsCard extends StatelessWidget {
  final StatsModel stats;
  final UserModel user;
  final int rank;
  final bool isCoach;
  final String highlightStat;

  const StatsCard({
    super.key,
    required this.stats,
    required this.user,
    required this.rank,
    required this.isCoach,
    required this.highlightStat,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: isCoach
            ? () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => EditPlayerStatsScreen(
                      stats: stats,
                      user: user,
                    ),
                  ),
                );
              }
            : null,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Rank
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: _getRankColor(),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '$rank',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Player Info
              CircleAvatar(
                radius: 24,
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
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      '${stats.matchesPlayed} matches',
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              // Stats
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    children: [
                      _buildStatBadge(
                        icon: Icons.sports_soccer,
                        value: stats.goals,
                        color: Colors.green,
                        isHighlighted: highlightStat == 'goals',
                      ),
                      const SizedBox(width: 8),
                      _buildStatBadge(
                        icon: Icons.assistant_photo,
                        value: stats.assists,
                        color: Colors.blue,
                        isHighlighted: highlightStat == 'assists',
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  if (stats.yellowCards > 0 || stats.redCards > 0)
                    Row(
                      children: [
                        if (stats.yellowCards > 0)
                          _buildCardBadge(
                            count: stats.yellowCards,
                            color: Colors.yellow[700]!,
                          ),
                        if (stats.yellowCards > 0 && stats.redCards > 0)
                          const SizedBox(width: 4),
                        if (stats.redCards > 0)
                          _buildCardBadge(
                            count: stats.redCards,
                            color: Colors.red,
                          ),
                      ],
                    ),
                ],
              ),

              if (isCoach)
                const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  Color _getRankColor() {
    if (rank == 1) return Colors.amber;
    if (rank == 2) return Colors.grey[400]!;
    if (rank == 3) return Colors.brown[300]!;
    return Colors.blue;
  }

  Widget _buildStatBadge({
    required IconData icon,
    required int value,
    required Color color,
    bool isHighlighted = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isHighlighted ? color : color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: isHighlighted ? Border.all(color: color, width: 2) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: isHighlighted ? Colors.white : color,
          ),
          const SizedBox(width: 4),
          Text(
            '$value',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isHighlighted ? Colors.white : color,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardBadge({
    required int count,
    required Color color,
  }) {
    return Container(
      width: 16,
      height: 20,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(2),
      ),
      child: Center(
        child: Text(
          '$count',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}