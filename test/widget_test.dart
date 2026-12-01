import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lmssystem/app/app.dart';
import 'package:lmssystem/core/theme/brand_theme.dart';
import 'package:lmssystem/models/auth_session.dart';
import 'package:lmssystem/services/session_store.dart';
import 'package:lmssystem/views/auth/login_view.dart';
import 'package:lmssystem/parent/screens/parent_student_select_view.dart';
import 'package:lmssystem/parent/screens/parent_dashboard_view.dart';
import 'package:lmssystem/views/dashboards/teacher_dashboard_view.dart';
import 'package:lmssystem/views/splash/splash_view.dart';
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

void main() {
  setUp(() {
    SessionStore.instance.current = null;
    BrandTheme.instance.reset();
    SharedPreferences.setMockInitialValues({});
  });
  testWidgets('splash loads then skip opens login', (WidgetTester tester) async {
    await tester.pumpWidget(const LmsApp());
    await tester.pump();
    await tester.pump();

    expect(find.byType(SplashView), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump();

    expect(find.text('Skip'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginView), findsOneWidget);
    expect(find.text('My Skoolix'), findsWidgets);
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('CNIC'), findsOneWidget);
    expect(find.text('Parent Login'), findsNothing);
    expect(find.text('Domain / SubDomain'), findsOneWidget);
    expect(find.text('Subdomain'), findsNothing);
    expect(find.text('Domain'), findsNothing);
  });

  testWidgets('saved teacher session opens dashboard after restart', (tester) async {
    final session = _teacherSession();
    SharedPreferences.setMockInitialValues({
      'auth_session': jsonEncode(session.toJson()),
    });

    await tester.pumpWidget(const LmsApp());
    await tester.pump();
    await tester.pump();

    expect(find.byType(LoginView), findsNothing);
    expect(find.byType(TeacherDashboardView), findsOneWidget);
  });

  testWidgets('saved parent session with one child opens dashboard after restart', (tester) async {
    final session = AuthSession.fromJson({
      'token': 'parent.token',
      'token_type': 'Bearer',
      'type': 'parent',
      'school': {'id': '1', 'name': 'SLS', 'domain': 'sls.localhost'},
      'user': {
        'id': 9,
        'name': 'Ali',
        'last_name': 'Parent',
        'username': '34101-0111110-6',
        'roles': ['Parent'],
      },
      'profile': {
        'type': 'parent',
        'guardian_id': 4,
        'full_name': 'Ali Parent',
        'children': [
          {
            'student_id': 11,
            'full_name': 'Ahmed Ali',
            'class_name': 'Class 5',
            'section_name': 'A',
          },
        ],
      },
    });
    SharedPreferences.setMockInitialValues({
      'auth_session': jsonEncode(session.toJson()),
    });

    await tester.pumpWidget(const LmsApp());
    await tester.pump();
    await tester.pump();

    expect(find.byType(LoginView), findsNothing);
    expect(find.byType(ParentDashboardView), findsOneWidget);
    expect(find.text('Ahmed Ali'), findsWidgets);
  });

  testWidgets('saved parent session with many children opens student picker', (tester) async {
    final session = AuthSession.fromJson({
      'token': 'parent.token',
      'token_type': 'Bearer',
      'type': 'parent',
      'school': {'id': '1', 'name': 'SLS', 'domain': 'sls.localhost'},
      'user': {
        'id': 9,
        'name': 'Ali',
        'last_name': 'Parent',
        'username': '34101-0111110-6',
        'roles': ['Parent'],
      },
      'profile': {
        'type': 'parent',
        'guardian_id': 4,
        'full_name': 'Ali Parent',
        'children': [
          {'student_id': 11, 'full_name': 'Ahmed Ali'},
          {'student_id': 12, 'full_name': 'Sara Ali'},
        ],
      },
    });
    SharedPreferences.setMockInitialValues({
      'auth_session': jsonEncode(session.toJson()),
    });

    await tester.pumpWidget(const LmsApp());
    await tester.pump();
    await tester.pump();

    expect(find.byType(LoginView), findsNothing);
    expect(find.byType(ParentDashboardView), findsNothing);
    expect(find.byType(ParentStudentSelectView), findsOneWidget);
    expect(find.text('Select your child'), findsOneWidget);
  });

  testWidgets('login validates empty credentials and host type', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginView()));

    await tester.tap(find.text('Sign In'));
    await tester.pump();

    expect(find.text('Domain / SubDomain is required'), findsOneWidget);
    expect(find.text('CNIC is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
    expect(find.text('Parent Login'), findsNothing);
  });

  testWidgets('login uses subdomain field by default', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginView()));

    expect(find.text('Domain / SubDomain'), findsOneWidget);
    expect(find.text('Subdomain'), findsNothing);
    expect(find.text('Domain'), findsNothing);
    expect(find.text('Enter school code or domain, e.g. sls'), findsOneWidget);
  });
}
