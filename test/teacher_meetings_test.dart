import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lmssystem/core/constants/app_strings.dart';
import 'package:lmssystem/models/auth_session.dart';
import 'package:lmssystem/models/teacher_meeting.dart';
import 'package:lmssystem/services/teacher_meeting_service.dart';
import 'package:lmssystem/views/meetings/teacher_meetings_view.dart';

AuthSession _session() {
  return AuthSession.fromJson({
    'token': 'teacher.token',
    'token_type': 'Bearer',
    'type': 'teacher',
    'school': {'id': '1', 'name': 'SLS', 'domain': 'sls.localhost'},
    'user': {
      'id': 3,
      'name': 'Sara',
      'email': 'teacher@example.com',
      'username': 'teacher@example.com',
    },
    'profile': {
      'type': 'teacher',
      'teacher_id': 2,
      'branch_id': 1,
      'full_name': 'Sara Khan',
    },
  });
}

class _FakeService extends TeacherMeetingService {
  _FakeService(this.meetings);

  final List<TeacherMeeting> meetings;

  @override
  Future<List<TeacherMeeting>> fetch(AuthSession session) async => meetings;
}

void main() {
  test('parses a teacher meeting', () {
    final meeting = TeacherMeeting.fromJson({
      'id': 9,
      'title': 'Staff briefing',
      'agenda': 'Term plan',
      'starts_at_label': '28-12-2026, 10:00 AM',
      'ends_at_label': '11:00 AM',
      'meet_url': 'https://meet.google.com/abc-defg-hij',
      'arranged_by': 'Principal',
      'can_join': true,
    });

    expect(meeting.title, 'Staff briefing');
    expect(meeting.canJoin, isTrue);
    expect(meeting.meetUrl, 'https://meet.google.com/abc-defg-hij');
  });

  testWidgets('teacher sees meetings and joins Google Meet', (tester) async {
    Uri? opened;
    final meeting = TeacherMeeting.fromJson({
      'id': 9,
      'title': 'Staff briefing',
      'agenda': 'Term plan',
      'starts_at_label': '28-12-2026, 10:00 AM',
      'meet_url': 'https://meet.google.com/abc-defg-hij',
      'arranged_by': 'Principal',
      'can_join': true,
    });

    await tester.pumpWidget(
      MaterialApp(
        home: TeacherMeetingsView(
          session: _session(),
          service: _FakeService([meeting]),
          openMeeting: (uri) async {
            opened = uri;
            return true;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Staff briefing'), findsOneWidget);
    expect(find.text('Term plan'), findsOneWidget);
    expect(find.text(AppStrings.joinMeeting), findsOneWidget);

    await tester.tap(find.text(AppStrings.joinMeeting));
    await tester.pumpAndSettle();

    expect(opened, Uri.parse('https://meet.google.com/abc-defg-hij'));
  });
}
