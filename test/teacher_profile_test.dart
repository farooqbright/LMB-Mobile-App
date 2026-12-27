import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lmssystem/app/routes.dart';
import 'package:lmssystem/core/constants/app_strings.dart';
import 'package:lmssystem/models/auth_session.dart';
import 'package:lmssystem/services/device_registrar.dart';
import 'package:lmssystem/services/teacher_special_task_service.dart';
import 'package:lmssystem/views/dashboards/quick_access_card.dart';
import 'package:lmssystem/views/dashboards/teacher_dashboard_view.dart';
import 'package:lmssystem/views/profile/teacher_profile_view.dart';
import 'package:lmssystem/views/school/school_info_view.dart';
import 'package:lmssystem/views/widgets/school_logo.dart';
import 'package:lmssystem/views/widgets/user_avatar.dart';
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
      'avatar_url': null,
    },
    'profile': {
      'type': 'teacher',
      'teacher_id': 2,
      'branch_id': 1,
      'branch_name': 'Main Campus',
      'full_name': 'Sara Khan',
      'father_name': 'Ahmed Khan',
      'employee_number': 'T-01',
      'cnic': '35201-1234567-1',
      'phone': '0300-2222222',
      'email': 'teacher@example.com',
      'photo_url': null,
    },
  });
}

void main() {
  testWidgets('teacher dashboard hides welcome and profile details', (tester) async {
    final session = _teacherSession();

    await tester.pumpWidget(
      MaterialApp(
        onGenerateRoute: AppRoutes.onGenerateRoute,
        home: TeacherDashboardView(session: session),
      ),
    );

    expect(find.text('Welcome, Sara Khan'), findsNothing);
    expect(find.text('Teacher'), findsNothing);
    expect(
      find.text('Timetable, attendance, diary and tests for your school.'),
      findsNothing,
    );
    expect(find.text('My Timetable'), findsOneWidget);
    expect(find.text('My Attendance'), findsOneWidget);
    expect(find.text('Class Attendance'), findsOneWidget);
    expect(find.text('Daily Diary'), findsOneWidget);
    expect(find.text('Exams'), findsOneWidget);
    expect(find.text('Phase Tests'), findsOneWidget);
    expect(find.text('Employee no.'), findsNothing);
    expect(find.text('Father name'), findsNothing);
    expect(find.byType(UserAvatar), findsNothing);
    expect(find.byType(SchoolLogo), findsOneWidget);
    expect(find.byIcon(Icons.menu_rounded), findsOneWidget);
    expect(find.byIcon(Icons.home_rounded), findsWidgets);
    expect(find.byIcon(Icons.person_rounded), findsOneWidget);
    expect(find.byIcon(Icons.apartment_rounded), findsOneWidget);
    expect(find.byIcon(Icons.logout_rounded), findsNothing);
    expect(find.byIcon(Icons.arrow_back_rounded), findsNothing);

    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Sara Khan'), findsOneWidget);
    expect(find.text('Teacher'), findsOneWidget);
    expect(find.text('My Timetable'), findsNWidgets(2));
    expect(find.text('My Attendance'), findsNWidgets(2));
    expect(find.text('Class Attendance'), findsNWidgets(2));
    expect(find.text('Daily Diary'), findsNWidgets(2));
    final drawerScrollable = find.descendant(
      of: find.byType(Drawer),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.descendant(
        of: find.byType(Drawer),
        matching: find.text('Curriculum'),
      ),
      80,
      scrollable: drawerScrollable,
    );
    expect(find.text('Curriculum'), findsNWidgets(2));
    await tester.scrollUntilVisible(
      find.descendant(
        of: find.byType(Drawer),
        matching: find.text('Special Remarks'),
      ),
      80,
      scrollable: drawerScrollable,
    );
    expect(find.text('Special Remarks'), findsNWidgets(2));
    await tester.scrollUntilVisible(
      find.descendant(
        of: find.byType(Drawer),
        matching: find.text('Exams'),
      ),
      80,
      scrollable: drawerScrollable,
    );
    expect(find.text('Exams'), findsNWidgets(2));
    await tester.scrollUntilVisible(
      find.descendant(
        of: find.byType(Drawer),
        matching: find.text('Phase Tests'),
      ),
      80,
      scrollable: drawerScrollable,
    );
    expect(find.text('Phase Tests'), findsNWidgets(2));
    await tester.scrollUntilVisible(
      find.text('Change Password'),
      80,
      scrollable: find.descendant(
        of: find.byType(Drawer),
        matching: find.byType(Scrollable),
      ),
    );
    expect(find.text('Change Password'), findsOneWidget);
    expect(find.text('Sign out'), findsOneWidget);
    expect(find.byIcon(Icons.logout_rounded), findsOneWidget);
    expect(find.byType(UserAvatar), findsOneWidget);
  });

  testWidgets('teacher bottom bar opens profile with details', (tester) async {
    final session = _teacherSession();

    await tester.pumpWidget(
      MaterialApp(
        onGenerateRoute: AppRoutes.onGenerateRoute,
        home: TeacherDashboardView(session: session),
      ),
    );

    await tester.tap(find.byIcon(Icons.person_rounded));
    await tester.pumpAndSettle();

    expect(find.byType(TeacherProfileContent), findsOneWidget);
    expect(find.text('Sara Khan'), findsWidgets);
    expect(find.text('Father name'), findsOneWidget);
    expect(find.text('Ahmed Khan'), findsOneWidget);
    expect(find.text('T-01'), findsOneWidget);
    expect(find.text('Main Campus'), findsOneWidget);
  });

  testWidgets('teacher bottom bar opens school information', (tester) async {
    final session = _teacherSession();

    await tester.pumpWidget(
      MaterialApp(
        onGenerateRoute: AppRoutes.onGenerateRoute,
        home: TeacherDashboardView(session: session),
      ),
    );

    await tester.tap(find.byIcon(Icons.apartment_rounded));
    await tester.pumpAndSettle();

    expect(find.byType(SchoolInfoContent), findsOneWidget);
    expect(find.text(AppStrings.schoolInformation), findsOneWidget);
    expect(find.text('SLS'), findsWidgets);
    expect(find.text('School'), findsOneWidget);
    expect(find.text('Branch'), findsOneWidget);
    expect(find.text('Domain'), findsOneWidget);
    expect(find.text('sls.localhost'), findsOneWidget);
    expect(find.text('Main Campus'), findsOneWidget);

    final labels = tester
        .widgetList<Text>(find.descendant(
          of: find.byType(SchoolInfoContent),
          matching: find.byType(Text),
        ))
        .map((text) => text.data)
        .whereType<String>()
        .toList();
    expect(
      labels.indexOf('School'),
      lessThan(labels.indexOf('Branch')),
    );
    expect(
      labels.indexOf('Branch'),
      lessThan(labels.indexOf('Domain')),
    );
  });

  testWidgets('drawer Sign out asks to confirm before leaving', (tester) async {
    SharedPreferences.setMockInitialValues({});
    DeviceRegistrar.debugInstance = DeviceRegistrar(enabled: false);
    addTearDown(() => DeviceRegistrar.debugInstance = null);

    await tester.pumpWidget(
      MaterialApp(
        initialRoute: '/home',
        onGenerateRoute: (settings) {
          if (settings.name == '/home') {
            return MaterialPageRoute(
              builder: (_) => TeacherDashboardView(session: _teacherSession()),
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
    await tester.tap(find.text(AppStrings.signOut));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.signOutTitle), findsOneWidget);
    expect(find.text(AppStrings.signOutMessage), findsOneWidget);
    expect(find.text(AppStrings.cancel), findsOneWidget);
    expect(find.text(AppStrings.confirm), findsOneWidget);

    await tester.tap(find.text(AppStrings.cancel));
    await tester.pumpAndSettle();
    expect(find.text('Signed out'), findsNothing);
    expect(find.text('My Timetable'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.signOut));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.confirm));
    await tester.pumpAndSettle();

    expect(find.text('Signed out'), findsOneWidget);
  });

  testWidgets('dashboard buttons keep icon and label centered', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 110,
              height: 72,
              child: QuickAccessCard(
                action: const DashboardAction(
                  icon: Icons.calendar_month_rounded,
                  label: 'My Timetable',
                  badge: 3,
                ),
                onTap: () {},
              ),
            ),
          ),
        ),
      ),
    );

    final card = tester.getRect(find.byType(QuickAccessCard));
    final icon = tester.getRect(find.byIcon(Icons.calendar_month_rounded));
    final label = tester.getRect(find.text('My Timetable'));
    expect((icon.center.dx - card.center.dx).abs(), lessThan(1));
    expect((label.center.dx - card.center.dx).abs(), lessThan(1));
  });

  testWidgets('special tasks button shows unread comment count', (tester) async {
    final session = _teacherSession();

    await tester.pumpWidget(
      MaterialApp(
        onGenerateRoute: AppRoutes.onGenerateRoute,
        home: TeacherDashboardView(
          session: session,
          specialTaskService: _UnreadSpecialTasks(4),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.specialTasks), findsOneWidget);
    expect(find.byType(UnreadCountBadge), findsOneWidget);
    expect(find.text('4'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pumpAndSettle();
    final drawerScrollable = find.descendant(
      of: find.byType(Drawer),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.descendant(
        of: find.byType(Drawer),
        matching: find.text(AppStrings.specialTasks),
      ),
      80,
      scrollable: drawerScrollable,
    );
    expect(find.byType(UnreadCountBadge), findsNWidgets(2));
  });
}

class _UnreadSpecialTasks extends TeacherSpecialTaskService {
  _UnreadSpecialTasks(this.count);

  final int count;

  @override
  Future<int> unreadCount(AuthSession session) async => count;
}
