import 'package:flutter/foundation.dart';
import 'package:livekit_client/livekit_client.dart';

/// Microphone, mute and loudspeaker for one voice call.
///
/// No server is involved yet. When the voice APIs are connected, the same
/// object will also join the LiveKit room with `data.media.url` / `token`.
class CallAudio {
  LocalAudioTrack? _track;
  bool _muted = false;
  bool _disposed = false;

  /// Opens the microphone; the OS asks for permission the first time.
  /// Returns false when the driver has not allowed it.
  Future<bool> start() async {
    if (_track != null) return true;
    try {
      final track = await LocalAudioTrack.create();
      if (_disposed) {
        await track.stop();
        return false;
      }
      _track = track;
      track.mediaStreamTrack.enabled = !_muted;
      return true;
    } catch (e) {
      debugPrint('[CALL AUDIO] microphone not available: $e');
      return false;
    }
  }

  /// Mute: the microphone stays open but sends silence.
  Future<void> setMuted(bool muted) async {
    _muted = muted;
    _track?.mediaStreamTrack.enabled = !muted;
  }

  /// Loudspeaker on, or back to the earpiece.
  Future<void> setSpeaker(bool on) async {
    try {
      await AudioManager.instance.setSpeakerOutputPreferred(on);
    } catch (e) {
      debugPrint('[CALL AUDIO] speaker change failed: $e');
    }
  }

  /// Releases the microphone. Safe to call more than once.
  Future<void> stop() async {
    final track = _track;
    _track = null;
    _muted = false;
    if (track == null) return;
    try {
      await setSpeaker(false);
      await track.stop();
      await track.dispose();
    } catch (e) {
      debugPrint('[CALL AUDIO] stop failed: $e');
    }
  }

  Future<void> dispose() {
    _disposed = true;
    return stop();
  }
}
