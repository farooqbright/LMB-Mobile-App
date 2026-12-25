import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lmssystem/core/constants/app_strings.dart';
import 'package:lmssystem/core/network/api_client.dart';
import 'package:lmssystem/models/auth_session.dart';
import 'package:lmssystem/models/student_profile.dart';
import 'package:lmssystem/models/teacher_class_attendance.dart';
import 'package:lmssystem/parent/models/parent_attendance.dart';
import 'package:lmssystem/parent/screens/parent_attendance_view.dart';
import 'package:lmssystem/parent/services/parent_attendance_service.dart';
import 'package:lmssystem/services/student_profile_service.dart';
import 'package:lmssystem/services/teacher_class_attendance_service.dart';
import 'package:lmssystem/views/class_attendance/teacher_class_attendance_mark_view.dart';
import 'package:lmssystem/views/students/student_profile_view.dart';

AuthSession _parentSession() {
  return AuthSession.fromJson({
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
          'branch_name': 'Main Campus',
        },
      ],
    },
    'selected_student_id': 11,
  });
}

AuthSession _teacherSession() {
  return AuthSession.fromJson({
    'token': 'teacher.token',
    'token_type': 'Bearer',
    'type': 'teacher',
    'school': {'id': '1', 'name': 'SLS', 'domain': 'sls.localhost'},
    'user': {
      'id': 58,
      'name': 'Tanveer',
      'last_name': 'Ahmed',
      'email': 'tanveer@example.com',
      'username': 'tanveer@example.com',
      'roles': ['Teacher'],
    },
    'profile': {
      'type': 'teacher',
      'teacher_id': 2,
      'branch_id': 1,
      'branch_name': 'Avicenna Campus',
      'full_name': 'Sir Tanveer',
    },
  });
}

Map<String, dynamic> _profilePayload() {
  return {
    'id': 11,
    'full_name': 'Ahmed Ali',
    'roll_number': '05',
    'gender': 'male',
    'date_of_birth': '2014-03-12',
    'religion': 'Islam',
    'b_form': '35202-1234567-1',
    'city': 'Lahore',
    'residential_address': 'Street 4',
    'status_label': 'Active',
    'branch_name': 'Main Campus',
    'class_name': 'Class 5',
    'section_name': 'A',
    'session_name': '2026-27',
    'father_name': 'Ali Parent',
    'father_phone': '0300-1111111',
    'father_cnic': '34101-0111110-6',
    'mother_name': 'Ayesha Ali',
    'mother_phone': '0300-2222222',
  };
}

class _FakeProfileService extends StudentProfileService {
  _FakeProfileService(this.profile);

  final StudentProfile profile;
  AuthSession? lastSession;
  int? lastStudentId;

  @override
  Future<StudentProfile> fetch(AuthSession session, int studentId) async {
    lastSession = session;
    lastStudentId = studentId;
    return profile;
  }
}

class _FakeAttendanceService extends ParentAttendanceService {
  @override
  Future<ParentAttendanceData> fetch(
    AuthSession session, {
    ParentAttendanceQuery query = const ParentAttendanceQuery(),
  }) async {
    return ParentAttendanceData.fromJson({
      'student': {
        'student_id': 11,
        'full_name': 'Ahmed Ali',
        'class_name': 'Class 5',
        'section_name': 'A',
        'branch_name': 'Main Campus',
      },
      'month_label': 'September 2026',
      'last_month_label': 'August 2026',
      'statuses': [
        {'key': 'present', 'label': 'Present'},
      ],
      'summary': {
        'today': {'status': 'present', 'status_label': 'Present'},
        'month': {'total': 1, 'present': 1, 'absent': 0, 'late': 0, 'leave': 0},
        'last_month': {'total': 0, 'present': 0, 'absent': 0, 'late': 0, 'leave': 0},
      },
      'last_30_days': const [],
      'records': const [],
    });
  }
}

void main() {
  tearDown(() {
    StudentProfileView.debugService = null;
  });

  test('parses a student profile payload', () {
    final profile = StudentProfile.fromJson(_profilePayload());

    expect(profile.displayName, 'Ahmed Ali');
    expect(profile.classLabel, 'Class 5 — A');
    expect(profile.initials, 'AA');
    expect(profile.fatherName, 'Ali Parent');
    expect(profile.motherName, 'Ayesha Ali');
  });

  test('parent profile request sends the selected student', () async {
    http.Request? captured;
    final client = MockClient((request) async {
      captured = request;
      return http.Response(
        jsonEncode({
          'status': 'success',
          'data': _profilePayload(),
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    final profile = await StudentProfileService(
      client: ApiClient(httpClient: client),
    ).fetch(_parentSession(), 11);

    expect(captured!.method, 'GET');
    expect(captured!.url.path, '/api/mobile/parents/students/profile');
    expect(captured!.url.queryParameters['domain'], 'sls.localhost');
    expect(captured!.url.queryParameters['student_id'], '11');
    expect(captured!.url.queryParameters.containsKey('branch_id'), isFalse);
    expect(profile.displayName, 'Ahmed Ali');
  });

  test('teacher profile request sends the active branch', () async {
    http.Request? captured;
    final client = MockClient((request) async {
      captured = request;
      return http.Response(
        jsonEncode({
          'status': 'success',
          'data': _profilePayload(),
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    await StudentProfileService(
      client: ApiClient(httpClient: client),
    ).fetch(_teacherSession(), 21);

    expect(captured!.url.path, '/api/mobile/teachers/students/profile');
    expect(captured!.url.queryParameters['branch_id'], '1');
    expect(captured!.url.queryParameters['student_id'], '21');
  });

  testWidgets('shows the student profile details', (tester) async {
    final fake = _FakeProfileService(StudentProfile.fromJson(_profilePayload()));

    await tester.pumpWidget(
      MaterialApp(
        home: StudentProfileView(
          session: _parentSession(),
          studentId: 11,
          service: fake,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.studentProfile), findsOneWidget);
    expect(find.text('Ahmed Ali'), findsOneWidget);
    expect(find.text('Class 5 — A'), findsWidgets);
    expect(find.text('05'), findsOneWidget);
    expect(find.text('Ali Parent'), findsOneWidget);
    expect(find.text('Ayesha Ali'), findsOneWidget);
    expect(fake.lastStudentId, 11);
  });

  testWidgets('parent can open a student profile from the attendance name', (tester) async {
    final fake = _FakeProfileService(StudentProfile.fromJson(_profilePayload()));
    StudentProfileView.debugService = fake;

    await tester.pumpWidget(
      MaterialApp(
        home: ParentAttendanceView(
          session: _parentSession(),
          service: _FakeAttendanceService(),
          clock: () => DateTime(2026, 9, 18),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ahmed Ali'));
    await tester.pumpAndSettle();

    expect(find.byType(StudentProfileView), findsOneWidget);
    expect(find.text('Ali Parent'), findsOneWidget);
    expect(fake.lastStudentId, 11);
  });

  testWidgets('teacher can open a student profile from the class attendance name', (tester) async {
    final fake = _FakeProfileService(StudentProfile.fromJson({
      ..._profilePayload(),
      'id': 21,
      'full_name': 'Ali Khan',
    }));
    StudentProfileView.debugService = fake;

    await tester.pumpWidget(
      MaterialApp(
        home: TeacherClassAttendanceMarkView(
          session: _teacherSession(),
          classItem: ClassAttendanceClass.fromJson({
            'academic_session_id': 1,
            'class_id': 4,
            'class_name': 'Grade 5',
            'sections': const [],
          }),
          section: ClassAttendanceSection.fromJson({
            'class_section_id': 11,
            'section_name': 'B',
          }),
          service: _FakeClassAttendanceService(),
          clock: () => DateTime(2026, 9, 17),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('1. Ali Khan'));
    await tester.pumpAndSettle();

    expect(find.byType(StudentProfileView), findsOneWidget);
    expect(find.text('Ali Khan'), findsWidgets);
    expect(fake.lastStudentId, 21);
  });
}

class _FakeClassAttendanceService extends TeacherClassAttendanceService {
  @override
  Future<TeacherClassAttendanceMark> fetchMark(
    AuthSession session, {
    required ClassAttendanceClass classItem,
    required ClassAttendanceSection section,
    required String date,
  }) async {
    return TeacherClassAttendanceMark.fromJson({
      'heading': 'Grade 5 — B',
      'date': date,
      'can_mark': true,
      'statuses': [
        {'key': 'present', 'label': 'Present'},
        {'key': 'absent', 'label': 'Absent'},
      ],
      'students': [
        {
          'id': 21,
          'full_name': 'Ali Khan',
          'roll_number': '01',
          'status': 'present',
        },
      ],
    });
  }
}
