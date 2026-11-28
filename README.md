# smart_upi_qr_kit

NPCI `upi://pay` QR generator + printable/shareable UPI payment card + GST invoice split calculator for Flutter shops & billing apps (EN + বাংলা):

- **`UpiUriBuilder`** — spec-correct `upi://pay?pa=…&pn=…&am=…` deep links with VPA validation, note/ref clipping to NPCI limits, and proper URL encoding
- **`UpiQrMatrixView`** — pure `CustomPainter` QR renderer (via `qr`), no image assets, crisp at any size, quiet-zone included — scanned by GPay / PhonePe / Paytm / BHIM
- **`UpiPaymentCard`** — ready Material 3 "Scan & Pay" card: payee name, VPA, amount, QR, *Open UPI app* and *Share* actions
- **`InvoiceCalculator`** — Indian billing math in one call: % + flat discount, GST split into **CGST/SGST**, bill split per person, cash change due — everything rounded to 2 decimals
- **EN / বাংলা strings** — `UpiStrings.bn()` flips every label

## Install

```yaml
dependencies:
  smart_upi_qr_kit:
    git:
      url: https://github.com/Keshab1997/smart_upi_qr_kit.git
      ref: main
```

## Quick Start

```dart
import 'package:smart_upi_qr_kit/smart_upi_qr_kit.dart';

// 1) Bill math (discount -> GST -> split -> change):
final bill = InvoiceCalculator.compute(
  subtotal: 1250,
  discountPercent: 10,
  gstPercent: 5,            // auto split: 2.5% CGST + 2.5% SGST
  splitCount: 3,
  cashTendered: 1200,
);
print(bill.grandTotal);     // 1181.25
print(bill.perPersonShare); // 393.75

// 2) Build the UPI deep link:
final uri = UpiUriBuilder.buildPayUri(
  vpa: 'merchant@upi',
  payeeName: 'Keshab Store',
  amount: bill.grandTotal,
  note: 'Invoice #42',
);

// 3) Show a scannable card (QR + Open app + Share):
UpiPaymentCard(
  vpa: 'merchant@upi',
  payeeName: 'Keshab Store',
  amount: bill.grandTotal,
  strings: const UpiStrings.bn(),
  onOpenUpiUri: (uri) => launchUrl(Uri.parse(uri)),
  onShareCard: () => shareScreenshot(),
);

// Or just the raw QR anywhere:
UpiQrMatrixView(data: uri, size: 220);
```

## API

| Symbol | What it does |
|---|---|
| `UpiUriBuilder.buildPayUri(vpa:, payeeName:, amount:, note:, transactionRef:)` | validated NPCI `upi://pay` URI (throws `ArgumentError` on a bad VPA) |
| `UpiUriBuilder.isValidVpa(vpa)` | quick VPA check for form validation |
| `InvoiceCalculator.compute(...)` → `InvoiceBreakdown` | `subtotal`, `discountAmount`, `taxableAmount`, `cgst`, `sgst`, `grandTotal`, `perPersonShare`, `changeDue` |
| `UpiQrMatrixView(data:, size:, foregroundColor:, backgroundColor:)` | dependency-light QR widget |
| `UpiPaymentCard` | full Scan & Pay card with actions |
| `UpiStrings` / `UpiStrings.bn()` | all labels, English / বাংলা |
