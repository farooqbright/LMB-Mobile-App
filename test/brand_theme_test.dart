import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lmssystem/core/constants/app_colors.dart';
import 'package:lmssystem/core/theme/brand_theme.dart';
import 'package:lmssystem/models/auth_session.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(BrandTheme.instance.reset);

  test('keeps the current palette when the school has no color tone', () {
    BrandTheme.instance.applyFromSchool(colorTone: null);
    expect(BrandTheme.instance.hasCustomTone, isFalse);
    expect(AppColors.primary, BrandTheme.defaultPrimary);
    expect(AppColors.navy, BrandTheme.defaultNavy);
  });

  test('applies the school color tone to brand colors', () {
    BrandTheme.instance.applyFromSchool(colorTone: '#c81e1e');
    expect(BrandTheme.instance.hasCustomTone, isTrue);
    expect(AppColors.primary, const Color(0xFFC81E1E));
    expect(AppColors.navy, isNot(BrandTheme.defaultNavy));
    expect(AppColors.navyDeep, isNot(BrandTheme.defaultNavyDeep));
  });

  test('parses color_tone from the school payload', () {
    final session = AuthSession.fromJson({
      'token': 'abc.token',
      'token_type': 'Bearer',
      'type': 'parent',
      'school': {
        'id': '1',
        'name': 'SLS',
        'domain': 'sls.localhost',
        'color_tone': '#3B7EF6',
      },
      'user': {
        'id': 9,
        'name': 'Ali',
        'roles': ['Parent'],
      },
      'profile': {
        'type': 'parent',
        'guardian_id': 4,
        'full_name': 'Ali Parent',
      },
    });

    expect(session.school?.colorTone, '#3b7ef6');
  });
}
