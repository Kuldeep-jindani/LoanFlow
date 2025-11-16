import 'package:flutter/material.dart';
import 'package:loanflow/models/user_model.dart';
import 'package:loanflow/services/user_service.dart';
import 'package:loanflow/services/local_storage_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  UserModel? _user;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    setState(() => _isLoading = true);
    _user = await UserService.getCurrentUser();
    setState(() => _isLoading = false);
  }

  Future<void> _editProfile() async {
    if (_user == null) return;

    final nameController = TextEditingController(text: _user!.name);
    final emailController = TextEditingController(text: _user!.email);
    final phoneController = TextEditingController(text: _user!.phone);

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit Profile'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(labelText: 'Name'),
              ),
              SizedBox(height: 16),
              TextField(
                controller: emailController,
                decoration: InputDecoration(labelText: 'Email'),
                keyboardType: TextInputType.emailAddress,
              ),
              SizedBox(height: 16),
              TextField(
                controller: phoneController,
                decoration: InputDecoration(labelText: 'Phone'),
                keyboardType: TextInputType.phone,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Save'),
          ),
        ],
      ),
    );

    if (result == true) {
      final updatedUser = _user!.copyWith(
        name: nameController.text,
        email: emailController.text,
        phone: phoneController.text,
      );
      final success = await UserService.updateUser(updatedUser);
      if (success) {
        _loadUser();
      }
    }

    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
  }

  Future<void> _clearAllData() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Clear All Data'),
        content: Text('This will delete all leads, applicants, and templates. This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Clear', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await LocalStorageService.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('All data cleared')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Settings'),
      ),
      body: _isLoading
        ? Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
            child: Column(
              children: [
                if (_user != null) ...[
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              _user!.name[0].toUpperCase(),
                              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 16),
                        Text(_user!.name, style: Theme.of(context).textTheme.headlineMedium),
                        SizedBox(height: 4),
                        Text(_user!.email, style: Theme.of(context).textTheme.bodyMedium),
                        SizedBox(height: 4),
                        Text(_user!.phone, style: Theme.of(context).textTheme.bodyMedium),
                        SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _editProfile,
                          icon: Icon(Icons.edit),
                          label: Text('Edit Profile'),
                        ),
                      ],
                    ),
                  ),
                  Divider(),
                ],
                _SettingTile(
                  icon: Icons.info_outline,
                  title: 'About',
                  subtitle: 'Version 1.0.0',
                  onTap: () {
                    showAboutDialog(
                      context: context,
                      applicationName: 'LoanFlow',
                      applicationVersion: '1.0.0',
                      applicationIcon: Icon(Icons.account_balance, size: 48),
                      children: [
                        Text('A comprehensive CRM app for loan sales professionals to manage leads and track applications.'),
                      ],
                    );
                  },
                ),
                _SettingTile(
                  icon: Icons.delete_forever,
                  title: 'Clear All Data',
                  subtitle: 'Delete all stored data',
                  onTap: _clearAllData,
                  isDestructive: true,
                ),
              ],
            ),
          ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isDestructive;

  const _SettingTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: isDestructive ? Colors.red : Theme.of(context).colorScheme.primary),
      title: Text(
        title,
        style: isDestructive ? TextStyle(color: Colors.red) : null,
      ),
      subtitle: Text(subtitle),
      onTap: onTap,
    );
  }
}
