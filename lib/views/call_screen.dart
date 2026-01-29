import 'package:flutter/material.dart';
import 'package:random_vid_caller/config/zego_config.dart';
import 'package:random_vid_caller/services/matching_services.dart';
import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';

class CallScreen extends StatefulWidget {
  final String callId;
  final String userId;
  final String otherUserId;
  final String otherUserName;

  const CallScreen({
    super.key,
    required this.callId,
    required this.userId,
    required this.otherUserId,
    required this.otherUserName,
  });

  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> {
  final MatchingServices _matchingServices = MatchingServices();
  @override
  void initState() {
    super.initState();
    _addActiveCall();
  }

  Future<void> _addActiveCall() async {
    await _matchingServices.addActiveCall(
      widget.callId,
      widget.userId,
      widget.otherUserId,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ZegoUIKitPrebuiltCall(
          appID: ZegoConfig.appId,
          appSign: ZegoConfig.appSign,
          userID: widget.userId,
          userName: widget.otherUserName,
          callID: widget.callId,
          config: ZegoUIKitPrebuiltCallConfig.oneOnOneVideoCall(),
        ),
      ),
    );
  }
}
