import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:rider_app/common/constants/app_urls.dart';
import 'package:rider_app/service/api_client.dart';

class VoiceCallException implements Exception {
  VoiceCallException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// What is needed to join the audio room of one call.
class VoiceCallSession {
  const VoiceCallSession({
    required this.callId,
    required this.url,
    required this.token,
  });

  final String callId;
  final String url;
  final String token;
}

/// The voice call APIs (see voice_call_apis.md).
class VoiceCallApi {
  const VoiceCallApi();

  /// Driver -> customer.
  Future<VoiceCallSession> initiate(int rideId) async {
    final data = await _send('POST', '${AppUrls.voiceCalls}/initiate', {
      'booking_type': 'ride',
      'booking_id': rideId,
    });
    final session = _session(data, '${data['call_id'] ?? ''}');
    // Not awaited: the driver joins the room without waiting for the push.
    unawaited(notify(rideId, session.callId));
    return session;
  }

  /// Sends the incoming-call push to the customer. A failure is only logged,
  /// so it never drops a call that has already started.
  Future<void> notify(int rideId, String callId) async {
    try {
      final data = await _send('POST', '${AppUrls.voiceCalls}/notify', {
        'booking_type': 'ride',
        'booking_id': rideId,
        'call_id': callId,
      });
      debugPrint('[VOICE] notify ok: delivery=${data['delivery']}');
    } catch (e) {
      debugPrint('[VOICE] notify failed: $e');
    }
  }

  /// Answers an incoming call. Used once the incoming-call push exists.
  Future<VoiceCallSession> accept(String callId) async => _session(
    await _send('POST', AppUrls.voiceCall(callId, 'accept')),
    callId,
  );

  Future<void> reject(String callId) =>
      _send('POST', AppUrls.voiceCall(callId, 'reject'));

  /// Hang up, or cancel while still ringing.
  Future<void> end(String callId) =>
      _send('POST', AppUrls.voiceCall(callId, 'end'));

  /// `ringing`, `active`, `ended`, `declined`, `missed`, `cancelled`.
  Future<String> status(String callId) async {
    final data = await _send('GET', AppUrls.voiceCall(callId));
    final call = data['call'];
    return '${data['status'] ?? (call is Map ? call['status'] : '') ?? ''}';
  }

  VoiceCallSession _session(Map<String, dynamic> data, String callId) {
    final media = data['media'] is Map ? data['media'] as Map : data;
    final url = '${media['url'] ?? ''}';
    final token = '${media['token'] ?? ''}';
    if (callId.isEmpty || url.isEmpty || token.isEmpty) {
      throw VoiceCallException('Call could not be started.');
    }
    return VoiceCallSession(callId: callId, url: url, token: token);
  }

  Future<Map<String, dynamic>> _send(
    String method,
    String url, [
    Map<String, Object>? body,
  ]) async {
    final int code;
    Map<String, dynamic> json = {};
    try {
      final uri = Uri.parse(url);
      final response =
          await (method == 'GET'
                  ? apiClient.get(uri)
                  : apiClient.post(
                      uri,
                      headers: {'Content-Type': 'application/json'},
                      body: body == null ? null : jsonEncode(body),
                    ))
              .timeout(const Duration(seconds: 15));
      code = response.statusCode;
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map) json = Map<String, dynamic>.from(decoded);
      } catch (_) {}
    } catch (_) {
      throw VoiceCallException('Could not reach the server');
    }
    if (code < 200 || code >= 300 || json['success'] == false) {
      final error = json['error'];
      final message =
          '${json['message'] ?? (error is Map ? error['message'] : error) ?? ''}';
      throw VoiceCallException(
        message.isEmpty ? 'Server error ($code)' : message,
      );
    }
    final data = json['data'];
    return data is Map ? Map<String, dynamic>.from(data) : json;
  }
}
