import 'package:flutter/material.dart';

import 'package:rider_app/common/theme/app_typography.dart';
import 'package:rider_app/common/utils/screen_utils.dart';
import 'package:rider_app/common/widgets/t_text.dart';

class CallContact {
  const CallContact({required this.label, required this.phone});

  final String label;
  final String phone;
}

class CallContactSelectionScreen extends StatefulWidget {
  const CallContactSelectionScreen({
    super.key,
    required this.customerName,
    required this.riderId,
    required this.bookingReference,
    required this.contacts,
  });

  final String customerName;
  final String riderId;
  final String bookingReference;
  final List<CallContact> contacts;

  @override
  State<CallContactSelectionScreen> createState() =>
      _CallContactSelectionScreenState();
}

class _CallContactSelectionScreenState
    extends State<CallContactSelectionScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final selectedContact = widget.contacts[_selectedIndex];
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              context.w(24),
              context.h(28),
              context.w(24),
              context.h(24),
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - context.h(52),
              ),
              child: Column(
                children: [
                  TText(
                    'Select Contact',
                    style: AppTypography.bold.copyWith(
                      fontSize: 24,
                      height: 1.2,
                      color: const Color(0xFF111827),
                      decoration: TextDecoration.underline,
                      decorationThickness: 2,
                    ),
                  ),
                  SizedBox(height: context.h(48)),
                  for (var i = 0; i < widget.contacts.length; i++) ...[
                    _ContactOption(
                      label: widget.contacts[i].label,
                      selected: _selectedIndex == i,
                      onTap: () => setState(() => _selectedIndex = i),
                    ),
                    if (i < widget.contacts.length - 1)
                      SizedBox(height: context.h(6)),
                  ],
                  SizedBox(height: context.h(96)),
                  _RideContactCard(
                    customerName: widget.customerName,
                    riderId: widget.riderId,
                    bookingReference: widget.bookingReference,
                    onCancel: () => Navigator.of(context).pop(),
                    onCall: () =>
                        Navigator.of(context).pop(selectedContact.phone),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ContactOption extends StatelessWidget {
  const _ContactOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final iconColor = switch (label) {
      'Booking Customer' => const Color(0xFFEF2929),
      'Actual Customer' => const Color(0xFF142EB8),
      _ => const Color(0xFF7811AF),
    };
    final icon = switch (label) {
      'Booking Customer' => Icons.verified_rounded,
      'Actual Customer' => Icons.account_circle_outlined,
      _ => Icons.person_add_alt_1_rounded,
    };
    final iconBackground = switch (label) {
      'Booking Customer' => const Color(0xFFFFEBD3),
      'Actual Customer' => const Color(0xFFE9E6FF),
      _ => const Color(0xFFEBD5FA),
    };

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(context.r(14)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(context.r(14)),
        child: Container(
          height: context.h(60),
          padding: EdgeInsets.symmetric(horizontal: context.w(16)),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(context.r(14)),
            border: Border.all(
              color: selected
                  ? const Color(0xFF1714E8)
                  : const Color(0xFFD8E2FF),
              width: selected ? 2 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 3,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: context.w(36),
                height: context.w(36),
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(context.r(10)),
                ),
                child: Icon(icon, size: context.w(23), color: iconColor),
              ),
              SizedBox(width: context.w(14)),
              Expanded(
                child: TText(
                  label,
                  style: AppTypography.bold.copyWith(
                    fontSize: 14,
                    color: const Color(0xFF111827),
                  ),
                ),
              ),
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: selected
                    ? const Color(0xFF1029D7)
                    : const Color(0xFF73819B),
                size: context.w(24),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RideContactCard extends StatelessWidget {
  const _RideContactCard({
    required this.customerName,
    required this.riderId,
    required this.bookingReference,
    required this.onCancel,
    required this.onCall,
  });

  final String customerName;
  final String riderId;
  final String bookingReference;
  final VoidCallback onCancel;
  final VoidCallback onCall;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(context.w(3)),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(context.r(30)),
        gradient: const LinearGradient(
          colors: [Color(0xFF4A0B67), Color(0xFF152EC7)],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(context.r(27)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                context.w(20),
                context.h(20),
                context.w(16),
                context.h(22),
              ),
              child: Row(
                children: [
                  Container(
                    width: context.w(70),
                    height: context.w(70),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0EAFE),
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFDCD5F1)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.16),
                          blurRadius: 5,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.person_rounded,
                      size: context.w(46),
                      color: const Color(0xFF9B7BD5),
                    ),
                  ),
                  SizedBox(width: context.w(16)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: context.w(8),
                          runSpacing: context.h(4),
                          children: [
                            TText(
                              customerName,
                              style: AppTypography.bold.copyWith(
                                fontSize: 17,
                                color: const Color(0xFF111827),
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: context.w(8),
                                vertical: context.h(4),
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE9F8F1),
                                borderRadius: BorderRadius.circular(
                                  context.r(20),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: context.w(6),
                                    height: context.w(6),
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF09A66D),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  SizedBox(width: context.w(5)),
                                  TText(
                                    'Online',
                                    style: AppTypography.bold.copyWith(
                                      fontSize: 10,
                                      color: const Color(0xFF078D59),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: context.h(6)),
                        TText(
                          'Rider ID : $riderId',
                          style: AppTypography.bold.copyWith(
                            fontSize: 12,
                            color: const Color(0xFF788092),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                context.w(32),
                context.h(18),
                context.w(24),
                context.h(22),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TText(
                          'Booking Reference',
                          style: AppTypography.bold.copyWith(
                            fontSize: 14,
                            color: const Color(0xFF5C6472),
                          ),
                        ),
                        SizedBox(height: context.h(4)),
                        TText(
                          bookingReference,
                          style: AppTypography.regular.copyWith(
                            fontSize: 12,
                            color: const Color(0xFF555D6B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.w(12),
                      vertical: context.h(9),
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEDF8F3),
                      borderRadius: BorderRadius.circular(context.r(12)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.circle,
                          size: context.w(9),
                          color: const Color(0xFF10B981),
                        ),
                        SizedBox(width: context.w(8)),
                        TText(
                          'Active Ride',
                          style: AppTypography.bold.copyWith(
                            fontSize: 12,
                            color: const Color(0xFF159A62),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.fromLTRB(
                context.w(20),
                context.h(20),
                context.w(20),
                context.h(24),
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(context.r(27)),
                  top: Radius.circular(context.r(22)),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: context.h(52),
                      child: OutlinedButton(
                        onPressed: onCancel,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF123DCB),
                          side: const BorderSide(
                            color: Color(0xFF123DCB),
                            width: 1.2,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(context.r(14)),
                          ),
                        ),
                        child: TText(
                          'Cancel',
                          style: AppTypography.bold.copyWith(
                            fontSize: 15,
                            color: const Color(0xFF123DCB),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: context.w(10)),
                  Expanded(
                    child: SizedBox(
                      height: context.h(52),
                      child: FilledButton(
                        onPressed: onCall,
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF1642C8),
                          foregroundColor: Colors.white,
                          elevation: 3,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(context.r(14)),
                          ),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: TText(
                            'Call & Voice Chat',
                            style: AppTypography.bold.copyWith(
                              fontSize: 15,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
