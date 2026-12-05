import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rider_app/common/widgets/ai_chat_button.dart';
import 'package:rider_app/driver_features/onboarding/kyc_resume.dart';
import 'package:rider_app/driver_features/onboarding/screens/kyc_verification_screen.dart';
import 'package:rider_app/service/driver_api_service.dart';

/// Profile > Document & KYC status: the same screen as onboarding, read only.
class DocumentKycScreen extends StatefulWidget {
  const DocumentKycScreen({super.key});

  @override
  State<DocumentKycScreen> createState() => _DocumentKycScreenState();
}

class _DocumentKycScreenState extends State<DocumentKycScreen> {
  KycProgress _saved = const KycProgress();
  Map<String, dynamic> _profile = const {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final saved = await KycResume.progress();
    if (mounted) setState(() => _saved = saved);
    final prefs = await SharedPreferences.getInstance();
    final phone = prefs.getString('user_phone') ?? '';
    if (phone.isEmpty) return;
    try {
      final data = await DriverApiService.fetchProfile(phone);
      final profile = data['profile'];
      if (mounted && profile is Map) {
        setState(() => _profile = Map<String, dynamic>.from(profile));
      }
    } catch (e) {
      debugPrint('[KYC STATUS] profile not loaded: $e');
    }
  }

  bool _has(String key) => '${_profile[key] ?? ''}'.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    // The profile API has no per-step status, so a step counts as done when
    // the account is approved, or the profile already holds its data.
    final kycStatus = '${_profile['kyc_status'] ?? ''}'.toLowerCase();
    final approved =
        _profile['is_verified'] == true ||
        kycStatus == 'approved' ||
        kycStatus == 'verified';
    final bank = _profile['bank_details'];
    final hasBank =
        bank is Map && '${bank['account_number'] ?? ''}'.trim().isNotEmpty;

    return KycVerificationScreen(
      readOnly: true,
      aadhaarVerified: approved || _saved.aadhaar,
      dlVerified:
          approved || _saved.drivingLicence || _has('driving_licence_number'),
      rcVerified: approved || _saved.rc || _has('rc_number'),
      vehiclePhotosVerified: approved || _saved.vehiclePhotos,
      faceVerified: approved || _saved.face,
      bankVerified: approved || _saved.bank || hasBank,
      profileSubmitted: approved,
      onBack: () => Navigator.of(context).pop(),
      onHelp: () => openAiChatScreen(context),
      onAadhaarTap: () {},
      onDlTap: () {},
      onRcTap: () {},
      onVehiclePhotosTap: () {},
      onFaceTap: () {},
      onBankTap: () {},
      onProfileTap: () {},
    );
  }
}
