class UpiUriBuilder {
  static final RegExp _vpaRegex =
      RegExp(r'^[a-zA-Z0-9._-]{2,256}@[a-zA-Z]{2,64}$');

  static bool isValidVpa(String vpa) => _vpaRegex.hasMatch(vpa.trim());

  static String buildPayUri({
    required String vpa,
    required String payeeName,
    double? amount,
    String? note,
    String? transactionRef,
    String currency = 'INR',
  }) {
    final cleanVpa = vpa.trim();
    if (!isValidVpa(cleanVpa)) {
      throw ArgumentError.value(vpa, 'vpa', 'Invalid NPCI UPI VPA handle');
    }
    final cleanName = payeeName.trim().isEmpty ? 'Merchant' : payeeName.trim();
    final clippedNote =
        note != null && note.trim().isNotEmpty ? _clip(note.trim(), 80) : null;
    final clippedRef =
        transactionRef != null && transactionRef.trim().isNotEmpty
            ? _clip(transactionRef.trim(), 35)
            : null;
    final params = <String>[
      'pa=${Uri.encodeQueryComponent(cleanVpa)}',
      'pn=${Uri.encodeQueryComponent(cleanName)}',
      if (amount != null && amount > 0) 'am=${amount.toStringAsFixed(2)}',
      'cu=${Uri.encodeQueryComponent(currency.trim().toUpperCase())}',
      if (clippedNote != null) 'tn=${Uri.encodeQueryComponent(clippedNote)}',
      if (clippedRef != null) 'tr=${Uri.encodeQueryComponent(clippedRef)}',
    ];
    return 'upi://pay?${params.join('&')}';
  }

  static String _clip(String text, int maxLen) =>
      text.length <= maxLen ? text : text.substring(0, maxLen);
}
