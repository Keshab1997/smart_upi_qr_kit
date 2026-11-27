class UpiStrings {
  final String scanToPayTitle;
  final String supportedAppsHint;
  final String amountLabel;
  final String anyAmountLabel;
  final String upiIdLabel;
  final String copyUpiTooltip;
  final String upiCopiedToast;
  final String openUpiAppButton;
  final String shareQrButton;
  final String invalidVpaError;

  const UpiStrings({
    this.scanToPayTitle = 'Scan & Pay via UPI',
    this.supportedAppsHint = 'Works with GPay, PhonePe, Paytm & BHIM',
    this.amountLabel = 'Amount to Pay',
    this.anyAmountLabel = 'Enter amount in your UPI app',
    this.upiIdLabel = 'UPI ID',
    this.copyUpiTooltip = 'Copy UPI ID',
    this.upiCopiedToast = 'UPI ID copied',
    this.openUpiAppButton = 'Pay in UPI App',
    this.shareQrButton = 'Share QR Card',
    this.invalidVpaError = 'Invalid UPI ID (example: shopname@oksbi)',
  });

  const UpiStrings.bn({
    this.scanToPayTitle = 'স্ক্যান করে UPI পেমেন্ট করুন',
    this.supportedAppsHint = 'GPay, PhonePe, Paytm ও BHIM সাপোর্টেড',
    this.amountLabel = 'প্রদেয় টাকা',
    this.anyAmountLabel = 'UPI অ্যাপে টাকার পরিমাণ লিখুন',
    this.upiIdLabel = 'UPI আইডি',
    this.copyUpiTooltip = 'UPI আইডি কপি করুন',
    this.upiCopiedToast = 'UPI আইডি কপি হয়েছে',
    this.openUpiAppButton = 'UPI অ্যাপে পেমেন্ট করুন',
    this.shareQrButton = 'QR কার্ড শেয়ার করুন',
    this.invalidVpaError = 'সঠিক UPI আইডি দিন (যেমন: shopname@oksbi)',
  });
}
