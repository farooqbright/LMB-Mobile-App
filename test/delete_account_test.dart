import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lmssystem/app/routes.dart';
import 'package:lmssystem/core/constants/app_strings.dart';
import 'package:lmssystem/core/network/api_client.dart';
import 'package:lmssystem/models/auth_session.dart';
import 'package:lmssystem/services/auth_service.dart';
import 'package:lmssystem/views/dashboards/teacher_dashboard_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

AuthSession _teacherSession() {
  return AuthSession.fromJson({
    'token': 'teacher.token',
    'token_type': 'Bearer',
    'type': 'teacher',
    'school': {'id': '1', 'name': 'SLS', 'domain': 'sls.localhost'},
    'user': {
      'id': 3,
      'name': 'Sara',
      'last_name': 'Khan',
      'email': 'teacher@example.com',
      'username': 'teacher@example.com',
      'roles': ['Teacher'],
    },
    'profile': {
      'type': 'teacher',
      'teacher_id': 2,
      'branch_id': 1,
      'branch_name': 'Main Campus',
      'full_name': 'Sara Khan',
    },
  });
}

Finder _drawerScrollable() {
  return find.descendant(
    of: find.byType(Drawer),
    matching: find.byType(Scrollable),
  );
}

void main() {
  test('deletes the account with school domain', () async {
    late http.Request captured;
    final client = MockClient((request) async {
      captured = request;
      return http.Response(
        jsonEncode({
          'status': 'success',
          'message': 'Account deleted.',
          'data': null,
        }),
        200,
      );
    });

    await AuthService(client: ApiClient(httpClient: client)).deleteAccount(
      _teacherSession(),
    );

    expect(captured.method, 'DELETE');
    expect(captured.url.path, contains('/mobile/auth/account'));
    expect(captured.headers['Authorization'], 'Bearer teacher.token');
    expect(jsonDecode(captured.body), {'domain': 'sls.localhost'});
  });

  testWidgets('drawer Delete Account confirms then signs the user out', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var deleted = false;
    final client = MockClient((request) async {
      if (request.method == 'DELETE') {
        deleted = true;
      }
      return http.Response(
        jsonEncode({
          'status': 'success',
          'message': 'Account deleted.',
          'data': null,
        }),
        200,
      );
    });

    await tester.pumpWidget(
      MaterialApp(
        initialRoute: '/home',
        onGenerateRoute: (settings) {
          if (settings.name == '/home') {
            return MaterialPageRoute(
              builder: (_) => TeacherDashboardView(
                session: _teacherSession(),
                authService: AuthService(client: ApiClient(httpClient: client)),
              ),
            );
          }
          if (settings.name == AppRoutes.login) {
            return MaterialPageRoute(
              builder: (_) => const Scaffold(body: Text('Signed out')),
            );
          }
          return AppRoutes.onGenerateRoute(settings);
        },
      ),
    );

    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text(AppStrings.deleteAccount),
      80,
      scrollable: _drawerScrollable(),
    );
    await tester.ensureVisible(find.text(AppStrings.deleteAccount));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.deleteAccount));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.deleteAccountTitle), findsOneWidget);
    expect(find.text(AppStrings.deleteAccountMessage), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text(AppStrings.deleteAccountConfirm),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();

    expect(deleted, isTrue);
    expect(find.text('Signed out'), findsOneWidget);
  });
}
