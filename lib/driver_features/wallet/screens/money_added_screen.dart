import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:rider_app/common/constants/asset_constants.dart';
import 'package:rider_app/common/theme/app_typography.dart';
import 'package:rider_app/common/theme/torkk_colors.dart';
import 'package:rider_app/common/utils/screen_utils.dart';
import 'package:rider_app/common/widgets/t_text.dart';

/// UI preview only, until the payment APIs are connected. Debug builds show the
/// success screen over the wallet; release builds never claim a payment.
void finishTopUpPreview(BuildContext context) {
  if (!kDebugMode) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: TText('Wallet top-up payments are not available yet.'),
      ),
    );
    return;
  }
  // Close this form and Add Money, so success returns to the wallet.
  Navigator.of(context)
    ..pop()
    ..pop()
    ..push(MaterialPageRoute<void>(builder: (_) => const MoneyAddedScreen()));
}

/// Success screen. Closes by itself, on tap, or with the back button.
class MoneyAddedScreen extends StatefulWidget {
  const MoneyAddedScreen({super.key});

  @override
  State<MoneyAddedScreen> createState() => _MoneyAddedScreenState();
}

class _MoneyAddedScreenState extends State<MoneyAddedScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 3), _close);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _close() {
    _timer?.cancel();
    if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.torkk.background,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _close,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, box) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: box.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      children: [
                        SizedBox(height: context.h(40)),
                        const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: _SuccessBadge(),
                        ),
                        SizedBox(height: context.h(24)),
                        TText(
                          'Money Debited Successfully',
                          textAlign: TextAlign.center,
                          style: AppTypography.bold.copyWith(
                            fontSize: 17,
                            letterSpacing: 0,
                            color: context.torkk.textPrimary,
                          ),
                        ),
                        SizedBox(height: context.h(2)),
                        TText(
                          'In Your Torkk Wallet',
                          textAlign: TextAlign.center,
                          style: AppTypography.regular.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: context.torkk.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        context.w(30),
                        context.h(24),
                        context.w(24),
                        context.h(32),
                      ),
                      child: SvgPicture.asset(
                        AppAssets.walletSavingMoney,
                        height: context.h(320),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Green tick on a pale halo, with confetti.
class _SuccessBadge extends StatelessWidget {
  const _SuccessBadge();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 393,
      height: 175,
      child: Stack(
        children: [
          Positioned(
            left: 101,
            top: 28,
            child: Container(
              width: 176,
              height: 142,
              decoration: BoxDecoration(
                color: const Color(0xFF34D399).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(70),
              ),
            ),
          ),
          Positioned(
            left: 158,
            top: 68,
            child: Container(
              width: 62,
              height: 62,
              decoration: const BoxDecoration(
                color: Color(0xFF4A9F54),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x334A9F54),
                    blurRadius: 14,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(
                Icons.check_rounded,
                color: Colors.white,
                size: 40,
              ),
            ),
          ),
          const Positioned.fill(child: CustomPaint(painter: _Confetti())),
        ],
      ),
    );
  }
}

class _Confetti extends CustomPainter {
  const _Confetti();

  /// (x, y, color, width, height, degrees, round)
  static const _pieces = [
    (73, 29, Color(0xFFFAD34B), 8.1, 8.1, 0, true),
    (140, 24, Color(0xFF6B8FF0), 15.4, 6.5, 45, false),
    (251, 8, Color(0xFF6B8FF0), 15.4, 6.5, 45, false),
    (185, 12, Color(0xFFF7D154), 8.1, 8.1, 0, true),
    (321, 14, Color(0xFFC3B5F5), 8.1, 4.1, -45, false),
    (198, 31, Color(0xFFC3B5F5), 8.1, 4.1, -45, false),
    (167, 41, Color(0xFF7B7FF0), 8.1, 8.1, 0, true),
    (232, 39, Color(0xFFE971A8), 6.5, 6.5, 0, true),
    (255, 47, Color(0xFFE96BA8), 12.2, 6.5, -12, false),
    (133, 64, Color(0xFFE96BA8), 12.2, 6.5, -12, false),
    (120, 56, Color(0xFFE971A8), 6.5, 6.5, 0, true),
    (329, 63, Color(0xFF7ADBB8), 6.5, 6.5, 0, true),
    (89, 95, Color(0xFF6EDCCB), 10.6, 6.5, 12, false),
    (203, 79, Color(0xFF6EDCCB), 13.8, 6.5, 12, false),
    (301, 95, Color(0xFFD9B23F), 17.1, 6.5, 45, false),
    (179, 112, Color(0xFFD9B23F), 17.1, 6.5, 45, false),
    (37, 128, Color(0xFF8FD3F4), 7.3, 7.3, 45, false),
    (149, 112, Color(0xFF8FD3F4), 7.3, 7.3, 45, false),
    (57, 144, Color(0xFFB07FE8), 8.1, 8.1, 0, true),
    (169, 127, Color(0xFFB07FE8), 8.1, 8.1, 0, true),
    (336, 128, Color(0xFFE3C05C), 9.8, 9.8, 0, true),
    (214, 145, Color(0xFFE3C05C), 9.8, 9.8, 0, true),
    (107, 159, Color(0xFFF193A0), 12.2, 6.5, 12, false),
    (219, 142, Color(0xFFF193A0), 12.2, 6.5, 12, false),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (final (x, y, color, w, h, degrees, round) in _pieces) {
      canvas
        ..save()
        ..translate(x.toDouble(), y.toDouble())
        ..rotate(degrees * math.pi / 180);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: w, height: h),
          Radius.circular(round ? w / 2 : 2),
        ),
        Paint()..color = color,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Confetti oldDelegate) => false;
}
