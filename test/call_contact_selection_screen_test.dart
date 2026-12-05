import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/driver_features/rides/screens/call_contact_selection_screen.dart';

void main() {
  testWidgets('returns the selected contact phone when Call is tapped', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    String? selectedPhone;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async {
                  selectedPhone = await Navigator.of(context).push<String>(
                    MaterialPageRoute<String>(
                      builder: (_) => const CallContactSelectionScreen(
                        customerName: 'Rahul',
                        riderId: '#234',
                        bookingReference: 'TORK#127',
                        contacts: [
                          CallContact(
                            label: 'Booking Customer',
                            phone: '1111111111',
                          ),
                          CallContact(
                            label: 'Actual Customer',
                            phone: '2222222222',
                          ),
                          CallContact(
                            label: 'Next Stop Customer',
                            phone: '3333333333',
                          ),
                        ],
                      ),
                    ),
                  );
                },
                child: const Text('Open contacts'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open contacts'));
    await tester.pumpAndSettle();
    expect(find.text('Select Contact'), findsOneWidget);

    await tester.tap(find.text('Next Stop Customer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Call & Voice Chat'));
    await tester.pumpAndSettle();

    expect(selectedPhone, '3333333333');
  });
}
