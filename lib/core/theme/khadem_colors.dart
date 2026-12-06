import 'package:flutter/material.dart';

abstract final class KhademColors {
  // Brand colors shared with the Khadem website.
  static const primary = Color(0xFF0E4638);
  static const evergreen = Color(0xFF257563);
  static const ink = Color(0xFF253019);
  static const body = Color(0xFF27413A);
  static const accent = Color(0xFFD3AF34);

  static const background = Color(0xFFF4F8F5);
  static const tint = Color(0xFFECF8F5);
  static const mint = Color(0xFFDCEFE5);
  static const outline = Color(0xFFD4E3DA);
  static const muted = Color(0xFF526A60);
  static const accentSurface = Color(0xFFFBF1D3);
  static const shadow = Color(0x1C0E4638);

  static const imageShadow = [
    BoxShadow(color: shadow, offset: Offset(0, 4), blurRadius: 12),
  ];
}
