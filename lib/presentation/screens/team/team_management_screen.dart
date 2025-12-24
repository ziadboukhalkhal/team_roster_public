import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:team_roster/presentation/screens/settings/about_screen.dart';
import '../../../domain/providers/auth_provider.dart';
import '../../../domain/providers/team_provider.dart';
import '../../../data/models/user_model.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/common/team_switcher.dart';
import '../auth/login_screen.dart';
import 'create_team_screen.dart';
import 'join_team_screen.dart';

class TeamManagementScreen extends StatefulWidget {
  final bool showAsTab;
  
  const TeamManagementScreen({super.key, this.showAsTab = false});

  @override
  State<TeamManagementScreen> createState() => _TeamManagementScreenState();
}

class _TeamManagementScreenState extends State<TeamManagementScreen> {
  @override
  void initState() {
    super.initState();
    _loadTeamData();
  }

  Future<void> _loadTeamData() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final teamProvider = Provider.of<TeamProvider>(context, listen: false);

    final user = authProvider.currentUser;
    if (user != null) {
      await teamProvider.loadUserTeams(user.uid);
      
      if (user.activeTeamId != null) {
        await teamProvider.loadTeam(user.activeTeamId!);
      }
    }
  }

  void _copyJoinCode(String joinCode) {
    Clipboard.setData(ClipboardData(text: joinCode));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Join code copied to clipboard!')),
    );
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

  void _showAddTeamOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.add_circle, color: Colors.blue),
              title: const Text('Create New Team'),
              onTap: () {
                Navigator.pop(context);
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const CreateTeamScreen(),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.group_add, color: Colors.green),
              title: const Text('Join Existing Team'),
              onTap: () {
                Navigator.pop(context);
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const JoinTeamScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showMemberOptions(UserModel member) async {
  final authProvider = Provider.of<AuthProvider>(context, listen: false);
  final teamProvider = Provider.of<TeamProvider>(context, listen: false);
  final currentUser = authProvider.currentUser;
  final team = teamProvider.currentTeam;

  if (currentUser == null || team == null) return;

  // Only coaches can manage members
  if (!team.isCoach(currentUser.uid)) return;

  // Can't manage yourself
  if (member.uid == currentUser.uid) return;

  final isCoach = team.isCoach(member.uid);

  final action = await showModalBottomSheet<String>(
    context: context,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.info),
            title: Text(member.name),
            subtitle: Text(member.email),
          ),
          const Divider(),
          if (isCoach)
            ListTile(
              leading: const Icon(Icons.arrow_downward, color: Colors.orange),
              title: const Text('Demote to Player'),
              onTap: () => Navigator.pop(context, 'demote'),
            )
          else
            ListTile(
              leading: const Icon(Icons.arrow_upward, color: Colors.green),
              title: const Text('Promote to Coach'),
              onTap: () => Navigator.pop(context, 'promote'),
            ),
          ListTile(
            leading: const Icon(Icons.remove_circle, color: Colors.red),
            title: const Text('Remove from Team'),
            onTap: () => Navigator.pop(context, 'remove'),
          ),
        ],
      ),
    ),
  );

  // Handle the action after modal is closed
  if (action == null || !mounted) return;

  if (action == 'promote') {
    final success = await teamProvider.promoteToCoach(member.uid);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success
              ? '${member.name} promoted to coach'
              : teamProvider.errorMessage ?? 'Failed to promote'),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    }
  } else if (action == 'demote') {
    final success = await teamProvider.demoteToPlayer(member.uid);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success
              ? '${member.name} demoted to player'
              : teamProvider.errorMessage ?? 'Failed to demote'),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    }
  } else if (action == 'remove') {
    // Show confirmation dialog
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Member'),
        content: Text('Remove ${member.name} from the team?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove',
                style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final success = await teamProvider.removeMember(member.uid);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success
                ? '${member.name} removed from team'
                : teamProvider.errorMessage ?? 'Failed to remove member'),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
      }
    }
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Team Management'),
        automaticallyImplyLeading: !widget.showAsTab,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showAddTeamOptions,
            tooltip: 'Add Team',
          ),
          IconButton(
      icon: const Icon(Icons.info_outline), 
      onPressed: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => const AboutScreen(),
          ),
        );
      },
      tooltip: 'About',
    ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _handleLogout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Consumer2<AuthProvider, TeamProvider>(
        builder: (context, authProvider, teamProvider, child) {
          final team = teamProvider.currentTeam;
          final currentUser = authProvider.currentUser;

          if (teamProvider.isLoading) {
            return const LoadingWidget(message: 'Loading team data...');
          }

          if (team == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.groups_outlined, size: 80, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text(
                    'No team selected',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: _showAddTeamOptions,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Team'),
                  ),
                ],
              ),
            );
          }

          final isCoach = currentUser != null && team.isCoach(currentUser.uid);

          return RefreshIndicator(
            onRefresh: _loadTeamData,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Team Switcher
                const TeamSwitcher(),
                const SizedBox(height: 16),

                // Team Info Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        if (team.logoUrl != null)
                          CircleAvatar(
                            radius: 40,
                            backgroundImage: NetworkImage(team.logoUrl!),
                          )
                        else
                          const CircleAvatar(
                            radius: 40,
                            child: Icon(Icons.groups, size: 40),
                          ),
                        const SizedBox(height: 16),
                        Text(
                          team.name,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Join Code: ${team.joinCode}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                icon: const Icon(Icons.copy, size: 20),
                                onPressed: () => _copyJoinCode(team.joinCode),
                                tooltip: 'Copy',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Share this code with players to join',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Coaches Section
                Text(
                  'Coaches (${teamProvider.coaches.length})',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                ...teamProvider.coaches.map((coach) => Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundImage: coach.profileImageUrl != null
                              ? NetworkImage(coach.profileImageUrl!)
                              : null,
                          child: coach.profileImageUrl == null
                              ? Text(coach.name[0].toUpperCase())
                              : null,
                        ),
                        title: Text(coach.name),
                        subtitle: Text(coach.email),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.blue,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'Coach',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            if (isCoach && coach.uid != currentUser.uid)
                              IconButton(
                                icon: const Icon(Icons.more_vert),
                                onPressed: () => _showMemberOptions(coach),
                              ),
                          ],
                        ),
                      ),
                    )),
                const SizedBox(height: 16),

                // Players Section
                Text(
                  'Players (${teamProvider.players.length})',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                if (teamProvider.players.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text(
                        'No players yet. Share the join code!',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                else
                  ...teamProvider.players.map((player) => Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundImage: player.profileImageUrl != null
                                ? NetworkImage(player.profileImageUrl!)
                                : null,
                            child: player.profileImageUrl == null
                                ? Text(player.name[0].toUpperCase())
                                : null,
                          ),
                          title: Text(player.name),
                          subtitle: Text(player.email),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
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
                                  'Player',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              if (isCoach)
                                IconButton(
                                  icon: const Icon(Icons.more_vert),
                                  onPressed: () => _showMemberOptions(player),
                                ),
                            ],
                          ),
                        ),
                      )),
              ],
            ),
          );
        },
      ),
  );
  }
}