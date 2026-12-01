import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lmssystem/controllers/auth_controller.dart';
import 'package:lmssystem/core/constants/app_strings.dart';
import 'package:lmssystem/core/formatters/cnic_input_formatter.dart';
import 'package:lmssystem/core/theme/app_theme.dart';
import 'package:lmssystem/models/login_credentials.dart';
import 'package:lmssystem/views/auth/login_view.dart';

void main() {
  test('formats CNIC as 00000-0000000-0 while typing', () {
    expect(CnicInputFormatter.format('34101'), '34101');
    expect(CnicInputFormatter.format('341010111110'), '34101-0111110');
    expect(CnicInputFormatter.format('3410101111106'), '34101-0111110-6');
    expect(CnicInputFormatter.format('34101-0111110-6 extra'), '34101-0111110-6');
    expect(CnicInputFormatter.isComplete('34101-0111110-6'), isTrue);
    expect(CnicInputFormatter.isComplete('34101-0111110'), isFalse);
  });

  test('validates parent CNIC and teacher email separately', () {
    final controller = AuthController();
    addTearDown(controller.dispose);

    expect(controller.validateUsername(''), 'CNIC is required');
    expect(
      controller.validateUsername('34101-0111110-6'),
      isNull,
    );

    controller.setAccountType(LoginAccountType.teacher);
    expect(controller.validateUsername(''), 'Email is required');
    expect(controller.validateUsername('not-an-email'), 'Enter a valid email');
    expect(controller.validateUsername('teacher@school.com'), isNull);
  });

  test('subdomain field accepts school code or custom domain', () {
    final controller = AuthController();
    addTearDown(controller.dispose);

    expect(controller.validateHost('sls'), isNull);
    expect(controller.validateHost('sciencelyceum.edu.pk'), isNull);
    expect(controller.validateHost('not a host'), isNotNull);
  });

  testWidgets('switches username field between CNIC and email', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const LoginView(),
      ),
    );

    expect(find.text(AppStrings.parentsLogin), findsOneWidget);
    expect(find.text(AppStrings.teachersLogin), findsOneWidget);
    expect(find.text(AppStrings.cnicLabel), findsOneWidget);
    expect(find.text(AppStrings.cnicHint), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(1), '3410101111106');
    await tester.pump();
    expect(find.text('34101-0111110-6'), findsOneWidget);

    await tester.tap(find.text(AppStrings.teachersLogin));
    await tester.pump();

    expect(find.text(AppStrings.emailLabel), findsOneWidget);
    expect(find.text(AppStrings.emailHint), findsOneWidget);
    expect(find.text('34101-0111110-6'), findsNothing);
  });
}
