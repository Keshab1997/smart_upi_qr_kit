import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr/qr.dart';

import 'upi_strings.dart';
import 'upi_tokens.dart';
import 'upi_uri_builder.dart';

class UpiQrMatrixView extends StatelessWidget {
  final String data;
  final double size;
  final Color foregroundColor;
  final Color backgroundColor;
  final int quietZoneModules;

  const UpiQrMatrixView({
    super.key,
    required this.data,
    this.size = 200,
    this.foregroundColor = upiQrInkColor,
    this.backgroundColor = Colors.white,
    this.quietZoneModules = 2,
  });

  @override
  Widget build(BuildContext context) {
    final qrCode = QrCode.fromData(
      data: data,
      errorCorrectLevel: QrErrorCorrectLevel.M,
    );
    final qrImage = QrImage(qrCode);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: CustomPaint(
        size: Size.square(size),
        painter: _QrMatrixPainter(
          qrImage: qrImage,
          foregroundColor: foregroundColor,
          quietZoneModules: quietZoneModules,
        ),
      ),
    );
  }
}

class _QrMatrixPainter extends CustomPainter {
  final QrImage qrImage;
  final Color foregroundColor;
  final int quietZoneModules;

  _QrMatrixPainter({
    required this.qrImage,
    required this.foregroundColor,
    required this.quietZoneModules,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final count = qrImage.moduleCount;
    final totalModules = count + (quietZoneModules * 2);
    final cell = size.width / totalModules;
    final paint = Paint()
      ..color = foregroundColor
      ..style = PaintingStyle.fill;

    for (var row = 0; row < count; row++) {
      for (var col = 0; col < count; col++) {
        if (qrImage.isDark(row, col)) {
          final left = (col + quietZoneModules) * cell;
          final top = (row + quietZoneModules) * cell;
          canvas.drawRect(
            Rect.fromLTWH(left, top, cell + 0.35, cell + 0.35),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _QrMatrixPainter oldDelegate) =>
      oldDelegate.qrImage != qrImage ||
      oldDelegate.foregroundColor != foregroundColor ||
      oldDelegate.quietZoneModules != quietZoneModules;
}

class UpiPaymentCard extends StatelessWidget {
  final String vpa;
  final String payeeName;
  final double? amount;
  final String? note;
  final String currencySymbol;
  final UpiStrings strings;
  final ValueChanged<String>? onOpenUpiUri;
  final VoidCallback? onShareCard;

  const UpiPaymentCard({
    super.key,
    required this.vpa,
    required this.payeeName,
    this.amount,
    this.note,
    this.currencySymbol = '₹',
    this.strings = const UpiStrings(),
    this.onOpenUpiUri,
    this.onShareCard,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (!UpiUriBuilder.isValidVpa(vpa)) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            strings.invalidVpaError,
            style: TextStyle(color: scheme.error),
          ),
        ),
      );
    }

    final uri = UpiUriBuilder.buildPayUri(
      vpa: vpa,
      payeeName: payeeName,
      amount: amount,
      note: note,
    );

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              payeeName,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              strings.scanToPayTitle,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 16),
            UpiQrMatrixView(data: uri, size: 208),
            const SizedBox(height: 14),
            if (amount != null && amount! > 0)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${strings.amountLabel}: $currencySymbol${amount!.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              )
            else
              Text(
                strings.anyAmountLabel,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            if (note != null && note!.trim().isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                note!.trim(),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 10),
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () async {
                await Clipboard.setData(ClipboardData(text: vpa.trim()));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(strings.upiCopiedToast)),
                  );
                }
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${strings.upiIdLabel}: ${vpa.trim()}',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.copy_rounded, size: 15),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              strings.supportedAppsHint,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
            ),
            if (onOpenUpiUri != null || onShareCard != null) ...[
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  if (onOpenUpiUri != null)
                    FilledButton.icon(
                      icon: const Icon(Icons.currency_rupee_rounded, size: 18),
                      label: Text(strings.openUpiAppButton),
                      onPressed: () => onOpenUpiUri!(uri),
                    ),
                  if (onShareCard != null)
                    OutlinedButton.icon(
                      icon: const Icon(Icons.share_outlined, size: 18),
                      label: Text(strings.shareQrButton),
                      onPressed: onShareCard,
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
