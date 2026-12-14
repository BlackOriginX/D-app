import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:rider_app/common/theme/app_typography.dart';
import 'package:rider_app/common/theme/torkk_colors.dart';
import 'package:rider_app/common/utils/screen_utils.dart';
import 'package:rider_app/common/widgets/t_text.dart';
import 'package:rider_app/driver_features/profile/widgets/profile_widgets.dart';
import 'package:rider_app/driver_features/wallet/screens/money_added_screen.dart';
import 'package:rider_app/driver_features/wallet/screens/wallet_form_widgets.dart';

/// Card form UI. Nothing typed here is stored or sent anywhere yet.
class AddCardScreen extends StatefulWidget {
  const AddCardScreen({super.key});

  @override
  State<AddCardScreen> createState() => _AddCardScreenState();
}

class _AddCardScreenState extends State<AddCardScreen> {
  final _number = TextEditingController();
  final _expiry = TextEditingController();
  final _cvv = TextEditingController();
  final _name = TextEditingController();
  bool _saveAsDefault = true;

  @override
  void dispose() {
    _number.dispose();
    _expiry.dispose();
    _cvv.dispose();
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    final digits = _number.text.replaceAll(' ', '');
    final String? error;
    if (digits.length < 12) {
      error = 'Enter a valid card number.';
    } else if (!RegExp(r'^(0[1-9]|1[0-2])/\d{2}$').hasMatch(_expiry.text)) {
      error = 'Enter the expiry date as MM/YY.';
    } else if (_cvv.text.length < 3) {
      error = 'Enter a valid CVV.';
    } else if (_name.text.trim().isEmpty) {
      error = 'Enter the card holder name.';
    } else {
      error = null;
    }
    if (error != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: TText(error)));
      return;
    }
    finishTopUpPreview(context);
  }

  @override
  Widget build(BuildContext context) {
    return ProfilePage(
      title: 'Add Credit / Debit Card',
      showAiChat: false,
      bottom: Padding(
        padding: EdgeInsets.fromLTRB(
          context.w(32),
          context.h(8),
          context.w(32),
          context.h(20),
        ),
        child: Column(
          children: [
            InkWell(
              onTap: () => setState(() => _saveAsDefault = !_saveAsDefault),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Checkbox(
                    value: _saveAsDefault,
                    activeColor: walletBlue,
                    onChanged: (v) => setState(() => _saveAsDefault = v!),
                  ),
                  Flexible(
                    child: TText(
                      'Save as default payment method',
                      style: AppTypography.bold.copyWith(
                        fontSize: 13,
                        letterSpacing: 0,
                        color: context.torkk.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: context.h(4)),
            WalletButton(label: 'Save Card Details', onPressed: _submit),
          ],
        ),
      ),
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          context.w(32),
          context.h(24),
          context.w(32),
          context.h(8),
        ),
        children: [
          WalletField(
            label: 'Card Number',
            hint: '1234 5678 2345',
            controller: _number,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(19),
              _GroupFormatter(4, ' '),
            ],
            suffixIcon: Icons.credit_card_outlined,
          ),
          SizedBox(height: context.h(16)),
          Row(
            children: [
              Expanded(
                child: WalletField(
                  label: 'Expiry Date',
                  hint: 'MM/YY',
                  controller: _expiry,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(4),
                    _GroupFormatter(2, '/'),
                  ],
                ),
              ),
              SizedBox(width: context.w(18)),
              Expanded(
                child: WalletField(
                  label: 'CVV',
                  hint: '1234',
                  controller: _cvv,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(4),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: context.h(16)),
          WalletField(
            label: 'Card Holder Name',
            hint: 'Enter Name',
            controller: _name,
            textCapitalization: TextCapitalization.words,
          ),
        ],
      ),
    );
  }
}

/// Inserts [separator] after every [size] digits.
class _GroupFormatter extends TextInputFormatter {
  _GroupFormatter(this.size, this.separator);

  final int size;
  final String separator;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final raw = newValue.text;
    final out = StringBuffer();
    for (var i = 0; i < raw.length; i++) {
      if (i > 0 && i % size == 0) out.write(separator);
      out.write(raw[i]);
    }
    final text = out.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
