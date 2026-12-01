import 'package:flutter/material.dart';

import '../theme/brand_theme.dart';

/// Palette aligned with the school LMS web login (Tailwick custom-500 / custom-900).
/// Brand colors follow the school's assigned color tone when one exists.
class AppColors {
  AppColors._();

  static Color get primary => BrandTheme.instance.primary;
  static Color get primaryDark => BrandTheme.instance.primaryDark;
  static Color get navy => BrandTheme.instance.navy;
  static Color get navyDeep => BrandTheme.instance.navyDeep;
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Colors.white;
  static const Color text = Color(0xFF1A1F36);
  static const Color muted = Color(0xFF64748B);
  static const Color border = Color(0xFFE2E8F0);
  static const Color error = Color(0xFFDC2626);
  static const Color errorSoft = Color(0xFFFEF2F2);
  static Color get highlightSoft => BrandTheme.instance.highlightSoft;
  static const Color success = Color(0xFF059669);
  static const Color successSoft = Color(0xFFECFDF5);
  static const Color warning = Color(0xFFB45309);
  static const Color warningSoft = Color(0xFFFFF7ED);
}
