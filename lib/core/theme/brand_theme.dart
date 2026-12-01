import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// School color tone from Laravel `tenants.color_tone`.
/// When the school has no assigned tone, the built-in Skoolix palette stays.
class BrandTheme extends ChangeNotifier {
  BrandTheme._();

  static final BrandTheme instance = BrandTheme._();

  static const Color defaultPrimary = Color(0xFF3B82F6);
  static const Color defaultPrimaryDark = Color(0xFF2563EB);
  static const Color defaultNavy = Color(0xFF1E3A8A);
  static const Color defaultNavyDeep = Color(0xFF0F1D4A);
  static const Color defaultHighlightSoft = Color(0xFFEEF2FF);

  Color primary = defaultPrimary;
  Color primaryDark = defaultPrimaryDark;
  Color navy = defaultNavy;
  Color navyDeep = defaultNavyDeep;
  Color highlightSoft = defaultHighlightSoft;

  String? assignedTone;

  bool get hasCustomTone => assignedTone != null;

  void applyFromSchool({String? colorTone}) {
    applyHex(colorTone);
  }

  void applyHex(String? hex) {
    final parsed = parseHex(hex);
    if (parsed == null) {
      reset();
      return;
    }

    final tone = _normalizeHex(hex!);
    if (assignedTone == tone && primary == parsed) {
      return;
    }

    assignedTone = tone;
    primary = parsed;
    primaryDark = _shiftLightness(parsed, -0.10);
    navy = _shiftLightness(parsed, -0.22);
    navyDeep = _shiftLightness(parsed, -0.38);
    highlightSoft = _tint(parsed, 0.90);
    _syncSystemOverlay();
    notifyListeners();
  }

  void reset() {
    if (!hasCustomTone &&
        primary == defaultPrimary &&
        navy == defaultNavy &&
        navyDeep == defaultNavyDeep) {
      return;
    }

    assignedTone = null;
    primary = defaultPrimary;
    primaryDark = defaultPrimaryDark;
    navy = defaultNavy;
    navyDeep = defaultNavyDeep;
    highlightSoft = defaultHighlightSoft;
    _syncSystemOverlay();
    notifyListeners();
  }

  static String? _normalizeHex(String raw) {
    var value = raw.trim().toLowerCase();
    if (value.isEmpty) return null;
    if (!value.startsWith('#')) value = '#$value';
    if (value.length == 4) {
      final r = value[1];
      final g = value[2];
      final b = value[3];
      value = '#$r$r$g$g$b$b';
    }
    if (!RegExp(r'^#[0-9a-f]{6}$').hasMatch(value)) return null;
    return value;
  }

  static Color? parseHex(String? raw) {
    final value = raw == null ? null : _normalizeHex(raw);
    if (value == null) return null;
    return Color(int.parse('FF${value.substring(1)}', radix: 16));
  }

  static Color _shiftLightness(Color color, double delta) {
    final hsl = HSLColor.fromColor(color);
    return hsl
        .withLightness((hsl.lightness + delta).clamp(0.08, 0.92))
        .toColor();
  }

  static Color _tint(Color color, double amount) {
    return Color.lerp(color, Colors.white, amount) ?? color;
  }

  static bool get _hasWidgetsBinding {
    try {
      WidgetsBinding.instance;
      return true;
    } catch (_) {
      return false;
    }
  }

  static void _syncSystemOverlay() {
    if (!_hasWidgetsBinding) return;
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: instance.navyDeep,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );
  }
}
