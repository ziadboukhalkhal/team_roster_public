import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:team_roster/presentation/screens/home/home_screen.dart';
import '../../../domain/providers/auth_provider.dart';
import '../../../domain/providers/team_provider.dart';
import '../../../core/utils/validators.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/custom_text_field.dart';
import 'team_management_screen.dart';

class CreateTeamScreen extends StatefulWidget {
  const CreateTeamScreen({super.key});

  @override
  State<CreateTeamScreen> createState() => _CreateTeamScreenState();
}

class _CreateTeamScreenState extends State<CreateTeamScreen> {
  final _formKey = GlobalKey<FormState>();
  final _teamNameController = TextEditingController();
  final _logoUrlController = TextEditingController();

  @override
  void dispose() {
    _teamNameController.dispose();
    _logoUrlController.dispose();
    super.dispose();
  }

  Future<void> _handleCreateTeam() async {
  if (!_formKey.currentState!.validate()) return;

  final authProvider = Provider.of<AuthProvider>(context, listen: false);
  final teamProvider = Provider.of<TeamProvider>(context, listen: false);

  final userId = authProvider.currentUser?.uid;
  if (userId == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('User not authenticated')),
    );
    return;
  }

  final success = await teamProvider.createTeam(
    name: _teamNameController.text.trim(),
    userId: userId,
    logoUrl: _logoUrlController.text.trim().isEmpty 
        ? null 
        : _logoUrlController.text.trim(),
  );

  if (!mounted) return;

  if (success) {
  // Reload user data to get updated teamIds
  await authProvider.getUserData(userId);
  
  if (!mounted) return;
  
  Navigator.of(context).pushReplacement(
    MaterialPageRoute(
      builder: (context) => const HomeScreen(),  // CHANGED
    ),
  );
} else {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(teamProvider.errorMessage ?? 'Failed to create team'),
        backgroundColor: Colors.red,
      ),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Team'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.groups,
                  size: 80,
                  color: Colors.blue,
                ),
                const SizedBox(height: 24),
                Text(
                  'Create Your Team',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Set up your team and get a join code',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey[600]),
                ),
                const SizedBox(height: 32),

                // Team Name
                CustomTextField(
                  label: 'Team Name',
                  hint: 'Enter team name',
                  controller: _teamNameController,
                  validator: Validators.validateTeamName,
                  prefixIcon: const Icon(Icons.sports_soccer),
                ),
                const SizedBox(height: 16),

                // Logo URL (Optional)
                CustomTextField(
                  label: 'Logo URL (Optional)',
                  hint: 'https://example.com/logo.png',
                  controller: _logoUrlController,
                  prefixIcon: const Icon(Icons.image),
                ),
                const SizedBox(height: 8),
                Text(
                  'You can add a team logo URL or leave it empty',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 32),

                // Create Button
                Consumer<TeamProvider>(
                  builder: (context, teamProvider, child) {
                    return CustomButton(
                      text: 'Create Team',
                      onPressed: _handleCreateTeam,
                      isLoading: teamProvider.isLoading,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}