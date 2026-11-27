class InvoiceBreakdown {
  final double subtotal;
  final double discountAmount;
  final double taxableAmount;
  final double cgst;
  final double sgst;
  final double totalGst;
  final double grandTotal;
  final int splitCount;
  final double perPersonShare;
  final double changeDue;

  const InvoiceBreakdown({
    required this.subtotal,
    required this.discountAmount,
    required this.taxableAmount,
    required this.cgst,
    required this.sgst,
    required this.totalGst,
    required this.grandTotal,
    required this.splitCount,
    required this.perPersonShare,
    required this.changeDue,
  });
}

class InvoiceCalculator {
  static InvoiceBreakdown compute({
    required double subtotal,
    double discountPercent = 0,
    double flatDiscount = 0,
    double gstPercent = 0,
    int splitCount = 1,
    double cashTendered = 0,
  }) {
    final safeSub = subtotal < 0 ? 0.0 : subtotal;
    final pctDisc = safeSub * (discountPercent.clamp(0.0, 100.0) / 100.0);
    final rawDiscount = pctDisc + (flatDiscount < 0 ? 0.0 : flatDiscount);
    final discount = _round2(rawDiscount.clamp(0.0, safeSub));
    final taxable = _round2(safeSub - discount);
    final safeGstPct = gstPercent < 0 ? 0.0 : gstPercent;
    final halfGst = _round2(taxable * (safeGstPct / 200.0));
    final totalGst = _round2(halfGst * 2);
    final grandTotal = _round2(taxable + totalGst);
    final safeSplit = splitCount < 1 ? 1 : splitCount;
    final perPerson = _round2(grandTotal / safeSplit);
    final change =
        cashTendered > grandTotal ? _round2(cashTendered - grandTotal) : 0.0;

    return InvoiceBreakdown(
      subtotal: _round2(safeSub),
      discountAmount: discount,
      taxableAmount: taxable,
      cgst: halfGst,
      sgst: halfGst,
      totalGst: totalGst,
      grandTotal: grandTotal,
      splitCount: safeSplit,
      perPersonShare: perPerson,
      changeDue: change,
    );
  }

  static double _round2(double value) =>
      (value * 100.0).roundToDouble() / 100.0;
}
