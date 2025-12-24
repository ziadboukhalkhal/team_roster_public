import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../domain/providers/auth_provider.dart';
import '../../../domain/providers/team_provider.dart';
import '../../widgets/common/loading_widget.dart';
import 'login_screen.dart';
import '../home/home_screen.dart';  // CHANGED

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        // Show loading while checking auth state
        if (authProvider.currentUser == null && authProvider.isLoading) {
          return const Scaffold(
            body: LoadingWidget(message: 'Checking authentication...'),
          );
        }

        // Not authenticated - show login
        if (authProvider.currentUser == null) {
          return const LoginScreen();
        }

        // Authenticated - check team status
        final user = authProvider.currentUser!;
        
        // User has no teams - show team selection
        if (!user.hasTeams) {
          return const TeamSelectionScreen();
        }

        // User has teams - load teams and show home
        return FutureBuilder(
          future: _loadUserTeamsAndActiveTeam(context, user.uid, user.activeTeamId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: LoadingWidget(message: 'Loading teams...'),
              );
            }

            return const HomeScreen(); 
          },
        );
      },
    );
  }

  Future<void> _loadUserTeamsAndActiveTeam(
    BuildContext context,
    String userId,
    String? activeTeamId,
  ) async {
    final teamProvider = Provider.of<TeamProvider>(context, listen: false);
    
    // Load all user's teams
    await teamProvider.loadUserTeams(userId);
    
    // Load active team if it exists
    if (activeTeamId != null) {
      await teamProvider.loadTeam(activeTeamId);
    } else if (teamProvider.userTeams.isNotEmpty) {
      // If no active team but user has teams, load the first one
      await teamProvider.loadTeam(teamProvider.userTeams.first.id);
    }
  }
}