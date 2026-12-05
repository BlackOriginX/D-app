import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:rider_app/common/constants/asset_constants.dart';
import 'package:rider_app/common/theme/app_typography.dart';
import 'package:rider_app/common/utils/screen_utils.dart';
import 'package:rider_app/common/widgets/t_text.dart';
import 'package:rider_app/driver_features/profile/widgets/profile_widgets.dart';
import 'package:rider_app/driver_features/wallet/screens/wallet_form_widgets.dart';

class AddUpiScreen extends StatefulWidget {
  const AddUpiScreen({super.key, required this.onSubmit});

  /// Starts the payment with the typed UPI Id.
  final void Function(BuildContext context, String upiId) onSubmit;

  @override
  State<AddUpiScreen> createState() => _AddUpiScreenState();
}

class _AddUpiScreenState extends State<AddUpiScreen> {
  final _upiId = TextEditingController();

  @override
  void dispose() {
    _upiId.dispose();
    super.dispose();
  }

  void _submit() {
    if (!RegExp(r'^[\w.\-]{2,}@[a-zA-Z]{2,}$').hasMatch(_upiId.text)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: TText('Enter a valid UPI Id.')));
      return;
    }
    widget.onSubmit(context, _upiId.text);
  }

  @override
  Widget build(BuildContext context) {
    return ProfilePage(
      title: 'Add UPI Id',
      showAiChat: false,
      bottom: Padding(
        padding: EdgeInsets.fromLTRB(
          context.w(20),
          context.h(8),
          context.w(20),
          context.h(20),
        ),
        child: WalletButton(label: 'Verify & Save', onPressed: _submit),
      ),
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          context.w(16),
          context.h(36),
          context.w(16),
          context.h(8),
        ),
        children: [
          Center(
            child: SvgPicture.asset(
              AppAssets.upiLogo,
              width: context.w(112),
              semanticsLabel: 'UPI',
            ),
          ),
          SizedBox(height: context.h(8)),
          TText(
            'Enter your UPI ID to pay instantly',
            textAlign: TextAlign.center,
            style: AppTypography.regular.copyWith(
              fontSize: 13,
              color: const Color(0xFF9CA3AF),
            ),
          ),
          SizedBox(height: context.h(28)),
          WalletField(
            label: 'UPI Id',
            hint: 'abcd@ajdh',
            controller: _upiId,
            keyboardType: TextInputType.emailAddress,
            inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
          ),
        ],
      ),
    );
  }
}
