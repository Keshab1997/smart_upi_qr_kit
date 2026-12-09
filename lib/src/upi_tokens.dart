import 'package:flutter/material.dart';

/// Default ink colour for the UPI QR matrix.
///
/// QR codes must stay dark-on-light to remain scannable in every theme:
/// following [ColorScheme] would paint light ink in dark themes onto the
/// white plate and break scanning. This is a functional QR-brand colour,
/// so it lives here instead of widget code.
const Color upiQrInkColor = Color(0xFF111827);
