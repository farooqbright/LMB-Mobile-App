import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lmssystem/core/constants/app_strings.dart';
import 'package:lmssystem/models/auth_session.dart';
import 'package:lmssystem/models/teacher_special_task.dart';
import 'package:lmssystem/services/teacher_special_task_service.dart';
import 'package:lmssystem/views/special_tasks/teacher_special_task_detail_view.dart';
import 'package:lmssystem/views/special_tasks/teacher_special_tasks_view.dart';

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

class _FakeService extends TeacherSpecialTaskService {
  _FakeService(this.task);

  final TeacherSpecialTask task;

  @override
  Future<TeacherSpecialTaskList> fetch(
    AuthSession session, {
    String scope = 'to',
    String status = '',
  }) async {
    final visible = scope == 'by' ? const <TeacherSpecialTask>[] : [task];
    final filtered = status.isEmpty || task.status == status ? visible : const <TeacherSpecialTask>[];
    return TeacherSpecialTaskList(
      tasks: filtered,
      canAssign: false,
      scope: scope,
      status: status,
      toCount: 1,
      byCount: 0,
    );
  }

  @override
  Future<TeacherSpecialTask> show(AuthSession session, int taskId) async => task;
}

void main() {
  testWidgets('teacher sees assigned special tasks and opens the detail', (tester) async {
    final task = TeacherSpecialTask(
      id: 7,
      title: 'Prepare sports day',
      description: 'Confirm the ground booking.',
      dueDate: '2026-12-20',
      status: 'pending',
      statusLabel: 'Pending',
      isOpen: true,
      assigneeSummary: 'Sara Khan',
      teamLead: 'Sara Khan',
      assignedBy: 'Principal',
      canUpdateStatus: true,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: TeacherSpecialTasksView(
          session: _session(),
          service: _FakeService(task),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('${AppStrings.specialTasksToMe} (1)'), findsOneWidget);
    expect(find.text('Prepare sports day'), findsOneWidget);
    expect(find.text('Pending'), findsWidgets);

    await tester.tap(find.text('Prepare sports day'));
    await tester.pumpAndSettle();

    expect(find.byType(TeacherSpecialTaskDetailView), findsOneWidget);
    expect(find.text('Confirm the ground booking.'), findsOneWidget);
    expect(find.text(AppStrings.specialTaskUpdateStatus), findsWidgets);
  });
}
