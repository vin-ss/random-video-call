import 'dart:developer';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:random_vid_caller/services/matching_services.dart';
import 'package:random_vid_caller/utils/fade_route.dart';
import 'package:random_vid_caller/views/waiting_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final MatchingServices matchingServices = MatchingServices();
  bool isLoading = false;
  @override
  void initState() {
    super.initState();
    _cleanUpOnStart();
  }

  Future<void> _cleanUpOnStart() async {
    await matchingServices.cleanUp();
  }

  Future<void> _startMatching() async {
    setState(() {
      isLoading = true;
    });
    try {
      final permisionGranted = await _permisionGranted();
      if (!permisionGranted) {
        _showPermissionDialog();
        setState(() {
          isLoading = false;
        });
        return;
      }
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        log('User not found');
        _showError('User not found');
        setState(() {
          isLoading = false;
        });
        return;
      }
      final username = matchingServices.generateUsername(currentUser.uid);
      log(username);
      if (mounted) {
        Navigator.push(
          context,
          FadeRoute(
            page: WaitingScreen(id: currentUser.uid, username: username),
          ),
        );
      }
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<bool> _permisionGranted() async {
    final cameraStatus = await Permission.camera.request();
    final micStatus = await Permission.microphone.request();
    return cameraStatus.isGranted && micStatus.isGranted;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
    );
  }

  void _showPermissionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Permission Required'),
        content: const Text(
          'Please grant camera and microphone permissions to use this app.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1a1a2e), Color(0xFF16213e), Color(0xff0f3460)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Random Video Calling',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    IconButton(
                      onPressed: _showInfoDialog,
                      icon: const Icon(
                        Icons.info_outline,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: .all(30),
                      child: Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.blue.withOpacity(0.3),
                            width: 4,
                          ),
                        ),
                        child: Icon(
                          Icons.videocam_rounded,
                          color: Colors.blue,
                          size: 80,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 16),
                Text(
                  "Connect with random people",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 21,
                  ),
                ),
                SizedBox(height: 16),
                Text(
                  'Meet new people from around the world\nthrough video calls',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
                SizedBox(height: 60),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _startMatching,
                    child: isLoading
                        ? const SpinKitCircle(color: Colors.white, size: 20)
                        : const Text(
                            'Start Matching',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 60),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showInfoDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Info'),
        content: const Text(
          'This app is a random video calling app. It allows you to connect with random people from around the world through video calls.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
