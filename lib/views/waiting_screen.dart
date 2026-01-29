import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:random_vid_caller/models/user_model.dart';
import 'package:random_vid_caller/services/matching_services.dart';
import 'package:random_vid_caller/utils/fade_route.dart';
import 'package:random_vid_caller/views/call_screen.dart';

class WaitingScreen extends StatefulWidget {
  final String id;
  final String username;

  const WaitingScreen({super.key, required this.id, required this.username});

  @override
  State<WaitingScreen> createState() => _WaitingScreenState();
}

class _WaitingScreenState extends State<WaitingScreen> {
  final MatchingServices _matchingServices = MatchingServices();
  StreamSubscription<UserModel?>? _matchSubscription;
  bool _isMatched = false;

  @override
  void initState() {
    super.initState();
    _initializeMatching();
  }

  Future<void> _initializeMatching() async {
    // 1. Try to find an existing match immediately
    final match = await _matchingServices.startMatching(
      widget.id,
      widget.username,
    );

    if (match != null) {
      _navigateToCallScreen(match);
    } else {
      // 2. If no immediate match, listen for incoming matches
      _startListeningForMatch();
    }
  }

  void _startListeningForMatch() {
    _matchSubscription = _matchingServices.listenForMatch(widget.id).listen((
      match,
    ) {
      if (match != null && !_isMatched) {
        _navigateToCallScreen(match);
      }
    });
  }

  void _navigateToCallScreen(UserModel match) {
    if (_isMatched) return;
    _isMatched = true;

    Navigator.pushReplacement(
      context,
      FadeRoute(
        page: CallScreen(
          callId: match.callId,
          userId: widget.id,
          otherUserId: match.id,
          otherUserName: match.username,
        ),
      ),
    );
  }

  void _cancelMatching() {
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _matchSubscription?.cancel();
    if (!_isMatched) {
      // Only cancel matching if we are exiting without a match
      // If we matched, we don't want to remove ourselves/cancel the flow here
      // (though the logic in matching service usually handles cleaning up waiting status)
      _matchingServices.cancelMatching(widget.id);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1a1a2e), Color(0xFF16213e), Color(0xff0f3460)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              const SpinKitRipple(
                color: Colors.blue,
                size: 100.0,
                borderWidth: 6.0,
              ),
              const SizedBox(height: 40),
              Text(
                'Searching for a partner...',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Please wait while we connect you',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 14,
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32.0,
                  vertical: 32.0,
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _cancelMatching,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent.withOpacity(0.8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
