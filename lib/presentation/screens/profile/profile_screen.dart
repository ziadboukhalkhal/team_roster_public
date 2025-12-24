import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../domain/providers/auth_provider.dart';
import '../../../domain/providers/team_provider.dart';
import '../../../domain/providers/stats_provider.dart';
import '../../../domain/providers/event_provider.dart';
import '../../../domain/providers/feed_provider.dart';
import '../../widgets/common/loading_widget.dart';
import '../auth/login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
  final authProvider = Provider.of<AuthProvider>(context, listen: false);
  final teamProvider = Provider.of<TeamProvider>(context, listen: false);
  final statsProvider = Provider.of<StatsProvider>(context, listen: false);

  final user = authProvider.currentUser;
  if (user != null) {
    await teamProvider.loadUserTeams(user.uid);
    
    // Load stats for current team if available
    if (teamProvider.currentTeam != null) {
      try {
        final teamMembers = teamProvider.teamMembers;
        final memberIds = teamMembers.map((m) => m.uid).toList();
        
        // Load stats and auto-create if missing
        await statsProvider.loadTeamStats(
          teamProvider.currentTeam!.id,
          memberIds: memberIds,
        );
      } catch (e) {
      }
    }
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _handleLogout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Consumer3<AuthProvider, TeamProvider, StatsProvider>(
        builder: (context, authProvider, teamProvider, statsProvider, child) {
          final user = authProvider.currentUser;

          if (user == null) {
            return const Center(child: Text('Not logged in'));
          }

          // Get user's personal stats from current team
          final currentTeam = teamProvider.currentTeam;
          
          // Safely get user stats - might not exist yet
          final userStats = currentTeam != null && statsProvider.teamStats.isNotEmpty
              ? statsProvider.teamStats.firstWhere(
                  (s) => s.userId == user.uid,
                  orElse: () => null as dynamic,
                )
              : null;

          return RefreshIndicator(
            onRefresh: _loadProfileData,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Profile Header
                  _buildProfileHeader(user),
                  const SizedBox(height: 24),

                  // Account Summary
                  _buildSectionTitle('Account Summary'),
                  const SizedBox(height: 12),
                  _buildSummaryCard(
                    icon: Icons.groups,
                    title: 'Teams',
                    value: '${teamProvider.userTeams.length}',
                    color: Colors.blue,
                  ),
                  const SizedBox(height: 12),

                  // Stats Summary (if in a team AND has stats)
                  if (currentTeam != null) ...[
                    const SizedBox(height: 12),
                    _buildSectionTitle('Your Stats in ${currentTeam.name}'),
                    const SizedBox(height: 12),
                    
                    if (userStats != null) ...[
                      // Show stats if they exist
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              icon: Icons.sports_soccer,
                              label: 'Goals',
                              value: '${userStats.goals}',
                              color: Colors.green,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatCard(
                              icon: Icons.assistant_photo,
                              label: 'Assists',
                              value: '${userStats.assists}',
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              icon: Icons.event,
                              label: 'Matches',
                              value: '${userStats.matchesPlayed}',
                              color: Colors.purple,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatCard(
                              icon: Icons.star,
                              label: 'Contributions',
                              value: '${userStats.goalContributions}',
                              color: Colors.orange,
                            ),
                          ),
                        ],
                      ),
                    ] else ...[
                      // Show message if no stats yet
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.bar_chart,
                                size: 48,
                                color: Colors.grey,
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'No stats recorded yet',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Your stats will appear here once you play some matches',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                  ],

                  // Teams List
                  _buildSectionTitle('Your Teams'),
                  const SizedBox(height: 12),
                  if (teamProvider.userTeams.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Text(
                          'You are not part of any team yet',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    )
                  else
                    ...teamProvider.userTeams.map((team) {
                      final isCoach = team.isCoach(user.uid);
                      final isActive = team.id == currentTeam?.id;

                      return Card(
                        color: isActive ? Colors.blue[50] : null,
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundImage: team.logoUrl != null
                                ? NetworkImage(team.logoUrl!)
                                : null,
                            child: team.logoUrl == null
                                ? const Icon(Icons.groups)
                                : null,
                          ),
                          title: Text(team.name),
                          subtitle: Text(
                            '${team.members.length} members • ${isCoach ? 'Coach' : 'Player'}',
                          ),
                          trailing: isActive
                              ? const Chip(
                                  label: Text(
                                    'Active',
                                    style: TextStyle(fontSize: 10),
                                  ),
                                  backgroundColor: Colors.blue,
                                  labelStyle: TextStyle(color: Colors.white),
                                )
                              : null,
                        ),
                      );
                    }),
                  const SizedBox(height: 24),

                  // Danger Zone
                  _buildSectionTitle('Danger Zone'),
                  const SizedBox(height: 12),
                  Card(
                    color: Colors.red[50],
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.delete_forever, color: Colors.red),
                          title: const Text(
                            'Delete Account',
                            style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: const Text(
                            'Permanently delete your account and all data',
                            style: TextStyle(fontSize: 12),
                          ),
                          onTap: _showDeleteAccountDialog,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
  Widget _buildProfileHeader(user) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            CircleAvatar(
              radius: 50,
              backgroundColor: Colors.blue[100],
              backgroundImage: user.profileImageUrl != null
                  ? NetworkImage(user.profileImageUrl!)
                  : null,
              child: user.profileImageUrl == null
                  ? Text(
                      user.name[0].toUpperCase(),
                      style: const TextStyle(fontSize: 32, color: Colors.blue),
                    )
                  : null,
            ),
            const SizedBox(height: 16),
            Text(
              user.name,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              user.email,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Member since ${_formatDate(user.createdAt)}',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildSummaryCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.1),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontSize: 16),
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.month}/${date.year}';
  }

  Future<void> _showDeleteAccountDialog() async {
  String password = '';
  final formKey = GlobalKey<FormState>();

  final confirmed = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.warning, color: Colors.red),
          SizedBox(width: 8),
          Text('Delete Account?'),
        ],
      ),
      content: Form(
        key: formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'This action cannot be undone. This will permanently delete:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              const Text('• Your account'),
              const Text('• All your teams (if you\'re the only coach)'),
              const Text('• Your stats from all teams'),
              const Text('• Your posts and reactions'),
              const SizedBox(height: 16),
              const Text(
                'Enter your password to confirm:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                initialValue: '',
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Password is required';
                  }
                  return null;
                },
                onChanged: (value) {
                  password = value;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (formKey.currentState!.validate() && password.isNotEmpty) {
              Navigator.of(dialogContext).pop(true);
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),
          child: const Text('Delete Account'),
        ),
      ],
    ),
  );

  if (confirmed == true && password.isNotEmpty && mounted) {
    await _deleteAccount(password);
  }
}
Future<void> _deleteAccount(String password) async {
  final authProvider = Provider.of<AuthProvider>(context, listen: false);

  // Perform deletion
  final success = await authProvider.deleteAccount(password);

  if (!mounted) return;

  if (success) {
    // Clear all providers
    Provider.of<TeamProvider>(context, listen: false).clearTeam();
    Provider.of<StatsProvider>(context, listen: false).clearStats();
    Provider.of<EventProvider>(context, listen: false).clearEvents();
    Provider.of<FeedProvider>(context, listen: false).clearPosts();

    // Navigate to login screen
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    }
  } else {
    // Show error
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authProvider.errorMessage ?? 'Failed to delete account'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }
}


  Future<void> _handleLogout() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final teamProvider = Provider.of<TeamProvider>(context, listen: false);

    await authProvider.logout();
    teamProvider.clearTeam();

    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }
}