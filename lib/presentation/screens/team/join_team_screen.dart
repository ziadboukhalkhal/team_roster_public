import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:team_roster/presentation/screens/home/home_screen.dart';
import '../../../domain/providers/auth_provider.dart';
import '../../../domain/providers/team_provider.dart';
import '../../../core/utils/validators.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/custom_text_field.dart';
import 'team_management_screen.dart';

class JoinTeamScreen extends StatefulWidget {
  const JoinTeamScreen({super.key});

  @override
  State<JoinTeamScreen> createState() => _JoinTeamScreenState();
}

class _JoinTeamScreenState extends State<JoinTeamScreen> {
  final _formKey = GlobalKey<FormState>();
  final _joinCodeController = TextEditingController();

  @override
  void dispose() {
    _joinCodeController.dispose();
    super.dispose();
  }

  Future<void> _handleJoinTeam() async {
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

  final success = await teamProvider.joinTeam(
    joinCode: _joinCodeController.text.trim(),
    userId: userId,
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
        content: Text(teamProvider.errorMessage ?? 'Failed to join team'),
        backgroundColor: Colors.red,
      ),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Join Team'),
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
                  Icons.group_add,
                  size: 80,
                  color: Colors.green,
                ),
                const SizedBox(height: 24),
                Text(
                  'Join a Team',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Enter the 6-digit code from your coach',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey[600]),
                ),
                const SizedBox(height: 32),

                // Join Code
                CustomTextField(
                  label: 'Join Code',
                  hint: 'Enter 6-digit code',
                  controller: _joinCodeController,
                  validator: Validators.validateJoinCode,
                  keyboardType: TextInputType.number,
                  prefixIcon: const Icon(Icons.pin),
                ),
                const SizedBox(height: 8),
                Text(
                  'Ask your coach for the team join code',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 32),

                // Join Button
                Consumer<TeamProvider>(
                  builder: (context, teamProvider, child) {
                    return CustomButton(
                      text: 'Join Team',
                      onPressed: _handleJoinTeam,
                      isLoading: teamProvider.isLoading,
                      backgroundColor: Colors.green,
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