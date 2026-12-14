import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:rider_app/common/theme/app_typography.dart';
import 'package:rider_app/common/theme/torkk_colors.dart';
import 'package:rider_app/common/utils/screen_utils.dart';
import 'package:rider_app/common/widgets/t_text.dart';

const Color walletBlue = Color(0xFF1E3DB6);

/// Bold label above a rounded, outlined input.
class WalletField extends StatelessWidget {
  const WalletField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    this.keyboardType,
    this.inputFormatters,
    this.suffixIcon,
    this.obscureText = false,
    this.textCapitalization = TextCapitalization.none,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final IconData? suffixIcon;
  final bool obscureText;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(context.r(14)),
      borderSide: BorderSide(color: color),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TText(
          label,
          style: AppTypography.bold.copyWith(
            fontSize: 13,
            letterSpacing: 0,
            color: context.torkk.textPrimary,
          ),
        ),
        SizedBox(height: context.h(4)),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          obscureText: obscureText,
          textCapitalization: textCapitalization,
          autocorrect: false,
          enableSuggestions: false,
          style: AppTypography.regular.copyWith(
            fontSize: 15,
            color: context.torkk.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppTypography.regular.copyWith(
              fontSize: 15,
              color: const Color(0xFF9CA3AF),
            ),
            suffixIcon: suffixIcon == null
                ? null
                : Icon(suffixIcon, size: 18, color: const Color(0xFF6B7280)),
            filled: true,
            fillColor: context.torkk.background,
            contentPadding: EdgeInsets.symmetric(
              horizontal: context.w(16),
              vertical: context.h(14),
            ),
            enabledBorder: border(const Color(0xFFE5E7EB)),
            focusedBorder: border(walletBlue),
          ),
        ),
      ],
    );
  }
}

class WalletButton extends StatelessWidget {
  const WalletButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: context.h(52),
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: walletBlue,
          foregroundColor: Colors.white,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(context.r(12)),
          ),
        ),
        child: TText(
          label,
          style: AppTypography.bold.copyWith(
            color: Colors.white,
            fontSize: 17,
            height: 1.2,
            letterSpacing: 0,
          ),
        ),
      ),
    );
  }
}
