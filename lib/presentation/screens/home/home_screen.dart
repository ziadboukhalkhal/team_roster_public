import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:team_roster/domain/providers/auth_provider.dart';
import 'package:team_roster/domain/providers/team_provider.dart';
import 'package:team_roster/presentation/screens/events/events_list_screen';
import 'package:team_roster/presentation/screens/profile/profile_screen.dart';
import '../team/team_management_screen.dart';
import '../lineups/lineups_list_screen.dart';
import '../stats/stats_screen.dart';
import '../feed/feed_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const TeamManagementScreen(showAsTab: true),
    const EventsListScreen(),
    const LineupsListScreen(),
    const StatsScreen(),
    const FeedScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: Consumer2<AuthProvider, TeamProvider>(
        builder: (context, authProvider, teamProvider, child) {
          final user = authProvider.currentUser;
          final team = teamProvider.currentTeam;
          final isCoach = user != null && team != null && team.isCoach(user.uid);

          return BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            type: BottomNavigationBarType.fixed,
            selectedItemColor: Theme.of(context).primaryColor,
            unselectedItemColor: Colors.grey,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.groups),
                label: 'Team',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.event),
                label: 'Events',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.list_alt),
                label: 'Lineups',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.bar_chart),
                label: 'Stats',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.announcement),
                label: 'Feed',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person),
                label: 'Profile',
              ),
            ],
          );
        },
      ),
    );
  }
}