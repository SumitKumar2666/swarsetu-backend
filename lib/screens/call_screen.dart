import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/call_provider.dart';

class CallScreen extends StatefulWidget {
  const CallScreen({Key? key}) : super(key: key);

  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> {
  @override
  void initState() {
    super.initState();
    final callProvider = Provider.of<CallProvider>(context, listen: false);
    callProvider.addListener(_onCallStateChanged);
  }

  @override
  void dispose() {
    final callProvider = Provider.of<CallProvider>(context, listen: false);
    callProvider.removeListener(_onCallStateChanged);
    super.dispose();
  }

  void _onCallStateChanged() {
    final callProvider = Provider.of<CallProvider>(context, listen: false);

    // If call ended, go back
    if (!callProvider.isInCall && mounted) {
      Navigator.of(context).pop();
    }
  }

  void _endCall() {
    final callProvider = Provider.of<CallProvider>(context, listen: false);
    callProvider.endCall();
  }

  void _toggleMute() {
    final callProvider = Provider.of<CallProvider>(context, listen: false);
    callProvider.toggleMute();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CallProvider>(
      builder: (context, callProvider, child) {
        final call = callProvider.currentCall;
        final isOutgoing = callProvider.isOutgoingCall;

        return Scaffold(
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.blue.shade900,
                  Colors.blue.shade700,
                ],
              ),
            ),
            child: SafeArea(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Top section - Call info
                  Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      children: [
                        const SizedBox(height: 40),
                        CircleAvatar(
                          radius: 60,
                          backgroundColor: Colors.white.withOpacity(0.3),
                          child: const Icon(
                            Icons.person,
                            size: 60,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          isOutgoing
                              ? call?.calleeUsername ?? 'Unknown'
                              : call?.callerUsername ?? 'Unknown',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          callProvider.isInCall ? 'Connected' : 'Connecting...',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Middle section - Translation indicator
                  if (call != null)
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 24),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            isOutgoing
                                ? call.callerLanguage.toUpperCase()
                                : call.calleeLanguage.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Icon(
                            Icons.swap_horiz,
                            color: Colors.white,
                            size: 24,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            isOutgoing
                                ? call.calleeLanguage.toUpperCase()
                                : call.callerLanguage.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Bottom section - Call controls
                  Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // Mute button
                        FloatingActionButton(
                          onPressed: _toggleMute,
                          backgroundColor: callProvider.isMuted
                              ? Colors.red
                              : Colors.white.withOpacity(0.3),
                          child: Icon(
                            callProvider.isMuted ? Icons.mic_off : Icons.mic,
                            color: Colors.white,
                          ),
                        ),

                        // End call button
                        FloatingActionButton(
                          onPressed: _endCall,
                          backgroundColor: Colors.red,
                          child: const Icon(
                            Icons.call_end,
                            color: Colors.white,
                            size: 32,
                          ),
                        ),

                        // Speaker button (placeholder)
                        FloatingActionButton(
                          onPressed: () {
                            // Toggle speaker
                          },
                          backgroundColor: Colors.white.withOpacity(0.3),
                          child: const Icon(
                            Icons.volume_up,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
