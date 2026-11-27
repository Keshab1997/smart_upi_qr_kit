import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_upi_qr_kit/smart_upi_qr_kit.dart';

void main() {
  test('UpiUriBuilder validates VPA and formats NPCI upi://pay URI', () {
    expect(UpiUriBuilder.isValidVpa('sarkar.store@oksbi'), isTrue);
    expect(UpiUriBuilder.isValidVpa('bad_vpa_without_at'), isFalse);

    final uri = UpiUriBuilder.buildPayUri(
      vpa: 'sarkar.store@oksbi',
      payeeName: 'Sarkar Stores',
      amount: 249.5,
      note: 'Bill #42',
    );
    expect(uri, contains('pa=sarkar.store%40oksbi'));
    expect(uri, contains('pn=Sarkar+Stores'));
    expect(uri, contains('am=249.50'));
    expect(uri, contains('cu=INR'));
    expect(uri, contains('tn=Bill+%2342'));
  });

  test('InvoiceCalculator computes discount, CGST/SGST, split, and change', () {
    final res = InvoiceCalculator.compute(
      subtotal: 1000,
      discountPercent: 10,
      gstPercent: 18,
      splitCount: 3,
      cashTendered: 1100,
    );
    expect(res.discountAmount, 100.0);
    expect(res.taxableAmount, 900.0);
    expect(res.cgst, 81.0);
    expect(res.sgst, 81.0);
    expect(res.grandTotal, 1062.0);
    expect(res.perPersonShare, 354.0);
    expect(res.changeDue, 38.0);
  });

  testWidgets('UpiPaymentCard renders Bangla QR card and triggers deep link',
      (tester) async {
    String? openedUri;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: UpiPaymentCard(
              vpa: 'keshab@okicici',
              payeeName: 'কেশব স্টোর',
              amount: 150,
              strings: const UpiStrings.bn(),
              onOpenUpiUri: (uri) => openedUri = uri,
            ),
          ),
        ),
      ),
    );

    expect(find.text('কেশব স্টোর'), findsOneWidget);
    expect(find.textContaining('₹150.00'), findsOneWidget);
    expect(find.byType(UpiQrMatrixView), findsOneWidget);

    await tester.tap(find.text('UPI অ্যাপে পেমেন্ট করুন'));
    expect(openedUri, contains('am=150.00'));
  });
}
