import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

enum CallStage { incoming, calling, ringing, connected, ended }

/// The look of a voice call. It holds no call state: the screen that owns the
/// call says which stage to show and handles the buttons.
class CallView extends StatelessWidget {
  const CallView({
    super.key,
    required this.stage,
    required this.name,
    required this.onEnd,
    required this.onClose,
    this.onReceive,
    this.onSpeaker,
    this.onMute,
    this.speakerOn = false,
    this.muted = false,
    this.micDenied = false,
    this.seconds = 0,
    this.endedMessage = 'Call Ended',
  });

  final CallStage stage;
  final String name;
  final VoidCallback onEnd;
  final VoidCallback onClose;
  final VoidCallback? onReceive;
  final VoidCallback? onSpeaker;
  final VoidCallback? onMute;
  final bool speakerOn;
  final bool muted;
  final bool micDenied;
  final int seconds;
  final String endedMessage;

  static const _cyan = Color(0xFF38E5DE);
  static const _green = Color(0xFF00E637);
  static const _red = Color(0xFFF31319);
  static const _white = Colors.white;

  String get _callDuration {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final rest = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$rest';
  }

  @override
  Widget build(BuildContext context) {
    final connected = stage == CallStage.connected;
    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 450),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: connected
                ? const [
                    Color(0xFF194ACD),
                    Color(0xFF5712A0),
                    Color(0xFF40105F),
                  ]
                : const [
                    Color(0xFF4A0D66),
                    Color(0xFF4A176F),
                    Color(0xFF1746C9),
                  ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _topBar(),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: switch (stage) {
                    CallStage.incoming => _incomingScreen(),
                    CallStage.calling => _callingScreen(),
                    CallStage.ringing => _ringingScreen(),
                    CallStage.connected => _connectedScreen(),
                    CallStage.ended => _endedScreen(),
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Close',
            onPressed: onClose,
            icon: const Icon(Icons.close_rounded, color: _white),
          ),
        ],
      ),
    );
  }

  Widget _incomingScreen() {
    return _stageLayout(
      key: const ValueKey(CallStage.incoming),
      top: Column(
        children: [
          _statusPill('Torkk Calling....'),
          const SizedBox(height: 15),
          _avatar(radius: 45),
          const SizedBox(height: 15),
          const Text(
            'Customer Calling',
            style: TextStyle(
              color: _white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          _customerLine(fontSize: 29),
        ],
      ),
      bottom: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _largeCallAction(
                label: 'Receive',
                icon: Icons.call_rounded,
                color: _green,
                iconColor: Colors.black,
                onPressed: () => onReceive?.call(),
              ),
              _largeCallAction(
                label: 'End Call',
                icon: Icons.call_end_rounded,
                color: _red,
                onPressed: onEnd,
              ),
            ],
          ),
          const SizedBox(height: 30),
          _secureCallingCaption(),
        ],
      ),
    );
  }

  Widget _callingScreen() {
    return _stageLayout(
      key: const ValueKey(CallStage.calling),
      top: Column(
        children: [
          _statusPill('Torkk Calling....'),
          const SizedBox(height: 34),
          _avatar(radius: 45),
          const SizedBox(height: 30),
          _customerLine(fontSize: 27),
        ],
      ),
      bottom: Column(
        children: [
          const Icon(Icons.call_rounded, color: _green, size: 20),
          const SizedBox(height: 7),
          const Text(
            'Connecting your call....',
            style: TextStyle(
              color: _cyan,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Please wait while the connection is established',
            textAlign: TextAlign.center,
            style: TextStyle(color: _white, fontSize: 11),
          ),
          const SizedBox(height: 24),
          _largeCallAction(
            label: 'End Call',
            icon: Icons.call_end_rounded,
            color: _red,
            onPressed: onEnd,
          ),
          const SizedBox(height: 24),
          _secureCallingCaption(),
        ],
      ),
    );
  }

  Widget _ringingScreen() {
    return _stageLayout(
      key: const ValueKey(CallStage.ringing),
      top: Column(
        children: [
          _statusPill('Call Ringing....'),
          const SizedBox(height: 40),
          _avatar(radius: 45),
          const SizedBox(height: 28),
          _customerLine(fontSize: 27),
          const SizedBox(height: 12),
          const Text(
            'Connecting your call....',
            style: TextStyle(color: _white, fontSize: 12),
          ),
        ],
      ),
      bottom: Column(
        children: [
          _callControls(),
          const SizedBox(height: 24),
          _secureCallingCaption(),
        ],
      ),
    );
  }

  Widget _connectedScreen() {
    return _stageLayout(
      key: const ValueKey(CallStage.connected),
      top: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.circle, size: 10, color: _green),
              SizedBox(width: 9),
              Text(
                'Call Connected',
                style: TextStyle(
                  color: _white,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          _avatar(radius: 45),
          const SizedBox(height: 26),
          _customerLine(fontSize: 22),
          const SizedBox(height: 22),
          Text(
            'Call Timing $_callDuration',
            style: const TextStyle(
              color: _white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              decoration: TextDecoration.underline,
              decorationColor: _white,
            ),
          ),
        ],
      ),
      bottom: Column(
        children: [
          _callControls(),
          const SizedBox(height: 24),
          _secureCallingCaption(),
        ],
      ),
    );
  }

  /// Speaker | End Call | Mute, working on the phone's real audio.
  Widget _callControls() {
    final row = Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _roundControl(
          icon: speakerOn ? Icons.volume_up_rounded : Icons.volume_down_rounded,
          label: speakerOn ? 'Speaker On' : 'Speaker',
          active: speakerOn,
          onPressed: () => onSpeaker?.call(),
        ),
        _largeCallAction(
          label: 'End Call',
          icon: Icons.call_end_rounded,
          color: _red,
          onPressed: onEnd,
        ),
        _roundControl(
          icon: muted ? Icons.mic_off_rounded : Icons.mic_rounded,
          label: muted ? 'Muted' : 'Mute',
          active: muted,
          onPressed: () => onMute?.call(),
        ),
      ],
    );
    if (!micDenied) return row;
    return Column(
      children: [
        const Text(
          'Microphone is off. Allow it to talk on calls.',
          textAlign: TextAlign.center,
          style: TextStyle(color: _white, fontSize: 13),
        ),
        TextButton(
          onPressed: () async {
            await Geolocator.openAppSettings(); // this app's Settings page
          },
          style: TextButton.styleFrom(foregroundColor: _cyan),
          child: const Text('Open Settings'),
        ),
        const SizedBox(height: 8),
        row,
      ],
    );
  }

  Widget _endedScreen() {
    return _stageLayout(
      key: const ValueKey(CallStage.ended),
      top: Column(
        children: [
          const SizedBox(height: 60),
          _avatar(radius: 45),
          const SizedBox(height: 26),
          Text(
            name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: _white,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            endedMessage,
            textAlign: TextAlign.center,
            style: const TextStyle(color: _white, fontSize: 18),
          ),
          if (micDenied)
            TextButton(
              onPressed: () async {
                await Geolocator.openAppSettings();
              },
              style: TextButton.styleFrom(foregroundColor: _cyan),
              child: const Text('Open Settings'),
            ),
          if (seconds > 0) ...[
            const SizedBox(height: 8),
            Text(
              _callDuration,
              style: const TextStyle(color: _cyan, fontSize: 16),
            ),
          ],
        ],
      ),
      bottom: SizedBox(
        width: double.infinity,
        height: 52,
        child: FilledButton(
          onPressed: onClose,
          style: FilledButton.styleFrom(
            backgroundColor: _white,
            foregroundColor: const Color(0xFF40105F),
          ),
          child: const Text('Done'),
        ),
      ),
    );
  }

  Widget _stageLayout({
    required Key key,
    required Widget top,
    required Widget bottom,
  }) {
    return LayoutBuilder(
      key: key,
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [top, bottom],
            ),
          ),
        ),
      ),
    );
  }

  Widget _statusPill(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF9A416B), Color(0xFF22659A)],
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.circle, size: 12, color: _green),
          const SizedBox(width: 9),
          Text(
            label,
            style: const TextStyle(
              color: _white,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _avatar({required double radius}) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFD8C6FF).withValues(alpha: 0.5),
            blurRadius: 16,
            spreadRadius: 4,
          ),
        ],
      ),
      child: CircleAvatar(
        radius: radius,
        backgroundColor: const Color(0xFFF2ECFF),
        child: Icon(
          Icons.person_rounded,
          size: radius * 0.6,
          color: const Color(0xFF9A79D5),
        ),
      ),
    );
  }

  Widget _customerLine({required double fontSize}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: const Color(0xFFA8A1FF),
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        // Only a connected call tells us the customer is really there.
        if (stage == CallStage.connected) ...[
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFE9FFF7),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              children: [
                Icon(Icons.circle, color: Color(0xFF00A879), size: 7),
                SizedBox(width: 5),
                Text(
                  'Online',
                  style: TextStyle(
                    color: Color(0xFF087F5B),
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _secureCallingCaption() {
    return const Text(
      'Secure calling · Personal numbers are hidden',
      textAlign: TextAlign.center,
      style: TextStyle(color: _white, fontSize: 14),
    );
  }

  Widget _largeCallAction({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
    Color iconColor = _white,
  }) {
    return Column(
      children: [
        SizedBox(
          width: 65,
          height: 65,
          child: Material(
            color: color,
            shape: const CircleBorder(),
            elevation: 8,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onPressed,
              child: Icon(icon, size: 25, color: iconColor),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          label,
          style: const TextStyle(
            color: _white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
            decoration: TextDecoration.underline,
            decorationColor: _white,
          ),
        ),
      ],
    );
  }

  Widget _roundControl({
    required IconData icon,
    required String label,
    required bool active,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: 102,
      child: Column(
        children: [
          SizedBox(
            width: 76,
            height: 76,
            child: Material(
              color: active ? const Color(0xFFE7F8F5) : const Color(0xFFB084C5),
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onPressed,
                child: Icon(icon, size: 36, color: Colors.black),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: const TextStyle(
              color: _white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
