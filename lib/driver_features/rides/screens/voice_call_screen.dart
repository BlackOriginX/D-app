import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:livekit_client/livekit_client.dart';

import 'package:rider_app/driver_features/rides/widgets/call_view.dart';
import 'package:rider_app/service/voice_call/call_audio.dart';
import 'package:rider_app/service/voice_call/voice_call_api.dart';

/// Opens the in-app call from a ride's call icon. Returns false when the
/// phone dialer should be used instead: release builds, while in-app calling
/// is being tested, or a ride without an id.
Future<bool> openAppCall(
  BuildContext context, {
  required int? rideId,
  required String customerName,
}) async {
  if (!kDebugMode || rideId == null) return false;
  await Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) =>
          VoiceCallScreen(rideId: rideId, customerName: customerName),
    ),
  );
  return true;
}

/// Driver -> customer in-app call.
class VoiceCallScreen extends StatefulWidget {
  const VoiceCallScreen({
    super.key,
    required this.rideId,
    required this.customerName,
  });

  final int rideId;
  final String customerName;

  @override
  State<VoiceCallScreen> createState() => _VoiceCallScreenState();
}

class _VoiceCallScreenState extends State<VoiceCallScreen> {
  static const _api = VoiceCallApi();

  final Room _room = Room();
  final CallAudio _audio = CallAudio();
  Timer? _poll;
  Timer? _clock;
  String? _callId;
  String _endedMessage = 'Call Ended';
  bool _ringing = false;
  bool _micDenied = false;
  int _seconds = 0;
  bool _muted = false;
  bool _speaker = false;
  bool _connected = false;
  bool _over = false;
  bool _polling = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    // Check the microphone first, so the customer is not rung for nothing.
    final micAllowed = await _audio.start();
    await _audio.stop();
    if (_over || !mounted) return;
    if (!micAllowed) {
      setState(() => _micDenied = true);
      return _finish('Allow the microphone in Settings to make calls.');
    }
    try {
      final session = await _api.initiate(widget.rideId);
      _callId = session.callId;
      // The driver may have hung up while the request was on its way.
      if (_over || !mounted) return await _endOnServer();
      await _room.connect(session.url, session.token);
      if (_over || !mounted) return;
      await _room.localParticipant?.setMicrophoneEnabled(!_muted);
      if (_over || !mounted) return;
      setState(() => _ringing = true);
      _poll = Timer.periodic(const Duration(seconds: 2), (_) => _check());
    } on VoiceCallException catch (e) {
      _finish(e.message);
    } catch (e) {
      debugPrint('[VOICE CALL] start failed: $e');
      _finish('Call could not be connected.');
    }
  }

  Future<void> _check() async {
    final callId = _callId;
    if (callId == null || _over || _polling) return;
    _polling = true;
    try {
      final status = await _api.status(callId);
      if (_over || !mounted) return;
      if (status == 'active' && !_connected) {
        setState(() => _connected = true);
        _clock = Timer.periodic(const Duration(seconds: 1), (_) {
          setState(() => _seconds++);
        });
      } else if (status.isNotEmpty &&
          status != 'active' &&
          status != 'ringing') {
        _finish(switch (status) {
          'declined' => 'Call declined',
          'missed' => 'No answer',
          _ => 'Call Ended',
        });
      }
    } on VoiceCallException catch (e) {
      // One failed check must not drop a running call.
      debugPrint('[VOICE CALL] status check failed: $e');
    } finally {
      _polling = false;
    }
  }

  /// Stops the audio and timers and shows why the call is over.
  void _finish(String message) {
    if (_over) return;
    _over = true;
    _poll?.cancel();
    _clock?.cancel();
    _room.disconnect();
    _endOnServer();
    if (_speaker) _audio.setSpeaker(false);
    if (mounted) setState(() => _endedMessage = message);
  }

  Future<void> _endOnServer() async {
    final callId = _callId;
    if (callId == null) return;
    try {
      await _api.end(callId); // Safe to repeat: the API returns the same state.
    } on VoiceCallException catch (e) {
      debugPrint('[VOICE CALL] end failed: $e');
    }
  }

  @override
  void dispose() {
    _poll?.cancel();
    _clock?.cancel();
    if (!_over) {
      _over = true;
      _endOnServer();
    }
    if (_speaker) _audio.setSpeaker(false);
    _room.disconnect().whenComplete(_room.dispose);
    _audio.dispose();
    super.dispose();
  }

  CallStage get _stage {
    if (_over) return CallStage.ended;
    if (_connected) return CallStage.connected;
    return _ringing ? CallStage.ringing : CallStage.calling;
  }

  @override
  Widget build(BuildContext context) {
    return CallView(
      stage: _stage,
      name: widget.customerName,
      seconds: _seconds,
      muted: _muted,
      speakerOn: _speaker,
      micDenied: _micDenied,
      endedMessage: _endedMessage,
      onEnd: () => _finish('Call Ended'),
      onClose: () => Navigator.of(context).pop(),
      onSpeaker: () {
        setState(() => _speaker = !_speaker);
        _audio.setSpeaker(_speaker);
      },
      onMute: () {
        setState(() => _muted = !_muted);
        _room.localParticipant?.setMicrophoneEnabled(!_muted);
      },
    );
  }
}
