import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/call_provider.dart';
import 'call_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _usernameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final callProvider = Provider.of<CallProvider>(context, listen: false);
    callProvider.initialize();

    // Listen for incoming calls
    callProvider.addListener(_onCallStateChanged);
  }

  @override
  void dispose() {
    _usernameController.dispose();
    final callProvider = Provider.of<CallProvider>(context, listen: false);
    callProvider.removeListener(_onCallStateChanged);
    super.dispose();
  }

  void _onCallStateChanged() {
    final callProvider = Provider.of<CallProvider>(context, listen: false);

    // Navigate to call screen when call state changes
    if (callProvider.currentCall != null && !callProvider.isOutgoingCall) {
      _showIncomingCallDialog(callProvider);
    }
  }

  void _showIncomingCallDialog(CallProvider callProvider) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Incoming Call'),
        content: Text(
          '${callProvider.currentCall!.callerUsername} is calling you...',
        ),
        actions: [
          TextButton(
            onPressed: () {
              callProvider.rejectCall();
              Navigator.of(context).pop();
            },
            child: const Text('Reject'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const CallScreen()),
              );
              callProvider.answerCall();
            },
            child: const Text('Answer'),
          ),
        ],
      ),
    );
  }

  Future<void> _makeCall() async {
    if (_usernameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a username')),
      );
      return;
    }

    final callProvider = Provider.of<CallProvider>(context, listen: false);

    await callProvider.initiateCall(_usernameController.text.trim());

    if (mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const CallScreen()),
      );
    }
  }

  Future<void> _logout() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await authProvider.logout();

    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('SwarSetu'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome, ${user?.name ?? "User"}!',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Username: ${user?.username ?? "N/A"}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Language: ${user?.preferredLanguage?.toUpperCase() ?? "EN"}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'Make a Call',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _usernameController,
              decoration: const InputDecoration(
                labelText: 'Enter username to call',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person_search),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _makeCall,
              icon: const Icon(Icons.call),
              label: const Text('Call'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 16),
            const Text(
              'How it works:',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            const ListTile(
              leading: Icon(Icons.mic),
              title: Text('Speak in your language'),
              dense: true,
            ),
            const ListTile(
              leading: Icon(Icons.translate),
              title: Text('Real-time translation'),
              dense: true,
            ),
            const ListTile(
              leading: Icon(Icons.hearing),
              title: Text('Hear in their language'),
              dense: true,
            ),
          ],
        ),
      ),
    );
  }
}
