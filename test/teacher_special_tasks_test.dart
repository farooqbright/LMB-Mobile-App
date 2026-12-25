import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lmssystem/core/constants/app_strings.dart';
import 'package:lmssystem/models/auth_session.dart';
import 'package:lmssystem/models/teacher_special_task.dart';
import 'package:lmssystem/services/special_task_comment_realtime.dart';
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

  TeacherSpecialTask task;
  int? lastParentId;
  String? lastBody;
  var commentCalls = 0;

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

  @override
  Future<TeacherSpecialTask> comment(
    AuthSession session, {
    required int taskId,
    required String body,
    int? parentId,
  }) async {
    commentCalls += 1;
    lastBody = body;
    lastParentId = parentId;
    final reply = SpecialTaskComment(
      id: 22,
      body: body,
      author: 'Sara Khan',
    );
    final comments = [
      for (final comment in task.comments)
        if (parentId != null && comment.id == parentId)
          SpecialTaskComment(
            id: comment.id,
            body: comment.body,
            author: comment.author,
            createdAt: comment.createdAt,
            replies: [...comment.replies, reply],
          )
        else
          comment,
      if (parentId == null)
        SpecialTaskComment(id: 21, body: body, author: 'Sara Khan'),
    ];
    task = TeacherSpecialTask(
      id: task.id,
      title: task.title,
      description: task.description,
      dueDate: task.dueDate,
      status: task.status,
      statusLabel: task.statusLabel,
      isOpen: task.isOpen,
      assigneeSummary: task.assigneeSummary,
      teamLead: task.teamLead,
      assignedBy: task.assignedBy,
      canUpdateStatus: task.canUpdateStatus,
      comments: comments,
    );
    return task;
  }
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

  testWidgets('replying to a comment posts against that comment', (tester) async {
    final fake = _FakeService(
      TeacherSpecialTask(
        id: 7,
        title: 'Prepare sports day',
        status: 'pending',
        statusLabel: 'Pending',
        comments: const [
          SpecialTaskComment(
            id: 11,
            body: 'Ground is booked.',
            author: 'Principal',
            replies: [
              SpecialTaskComment(
                id: 12,
                body: 'Thanks, I will confirm.',
                author: 'Sara Khan',
              ),
            ],
          ),
        ],
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: TeacherSpecialTaskDetailView(
          session: _session(),
          taskId: 7,
          service: fake,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ground is booked.'), findsOneWidget);
    expect(find.text('Thanks, I will confirm.'), findsOneWidget);
    expect(find.text(AppStrings.specialTaskReply), findsNWidgets(2));

    await tester.ensureVisible(find.text(AppStrings.specialTaskReply).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.specialTaskReply).first);
    await tester.pumpAndSettle();

    expect(find.text('${AppStrings.specialTaskReplyingTo} Principal'), findsOneWidget);
    expect(find.text(AppStrings.specialTaskReplyHint), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, 'Noted, thank you.');
    await tester.tap(find.byTooltip(AppStrings.specialTaskReply));
    await tester.pumpAndSettle();

    expect(fake.commentCalls, 1);
    expect(fake.lastParentId, 11);
    expect(fake.lastBody, 'Noted, thank you.');
    expect(find.text('Noted, thank you.'), findsOneWidget);
    expect(find.text('${AppStrings.specialTaskReplyingTo} Principal'), findsNothing);
  });

  testWidgets('replying to a nested reply stays on the original comment', (tester) async {
    final fake = _FakeService(
      TeacherSpecialTask(
        id: 7,
        title: 'Prepare sports day',
        status: 'pending',
        statusLabel: 'Pending',
        comments: const [
          SpecialTaskComment(
            id: 11,
            body: 'Ground is booked.',
            author: 'Principal',
            replies: [
              SpecialTaskComment(
                id: 12,
                body: 'Thanks, I will confirm.',
                author: 'Sara Khan',
              ),
            ],
          ),
        ],
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: TeacherSpecialTaskDetailView(
          session: _session(),
          taskId: 7,
          service: fake,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text(AppStrings.specialTaskReply).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.specialTaskReply).last);
    await tester.pumpAndSettle();

    expect(find.text('${AppStrings.specialTaskReplyingTo} Sara Khan'), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, 'Please share the booking slip.');
    await tester.tap(find.byTooltip(AppStrings.specialTaskReply));
    await tester.pumpAndSettle();

    expect(fake.lastParentId, 11);
    expect(fake.lastBody, 'Please share the booking slip.');
  });

  test('task payload includes realtime config and comment parents', () {
    final task = TeacherSpecialTask.fromJson({
      'id': 7,
      'title': 'Prepare sports day',
      'status': 'pending',
      'status_label': 'Pending',
      'comments': [
        {
          'id': 11,
          'parent_id': null,
          'body': 'Ground is booked.',
          'author': 'Principal',
          'replies': [
            {
              'id': 12,
              'parent_id': 11,
              'body': 'Thanks, I will confirm.',
              'author': 'Sara Khan',
            },
          ],
        },
      ],
      'realtime': {
        'key': 'app-key',
        'host': 'sls.example.com',
        'port': 443,
        'scheme': 'https',
        'channel': 'tenant.school.special-task.7',
        'event': 'special-task.comment',
        'tenant_id': 'school',
        'task_id': 7,
      },
    });

    expect(task.comments.single.replies.single.parentId, 11);
    expect(task.realtime?.isReady, isTrue);
    expect(task.realtime?.channel, 'tenant.school.special-task.7');
    expect(task.realtime?.useTls, isTrue);
  });

  test('incoming comments and replies are merged once', () {
    const task = TeacherSpecialTask(
      id: 7,
      title: 'Prepare sports day',
      status: 'pending',
      statusLabel: 'Pending',
      comments: [
        SpecialTaskComment(
          id: 11,
          body: 'Ground is booked.',
          author: 'Principal',
        ),
      ],
    );

    final withComment = task.withIncomingComment(
      const SpecialTaskComment(
        id: 21,
        body: 'On it.',
        author: 'Sara Khan',
      ),
    );
    final duplicate = withComment.withIncomingComment(
      const SpecialTaskComment(
        id: 21,
        body: 'On it.',
        author: 'Sara Khan',
      ),
    );
    final withReply = withComment.withIncomingComment(
      const SpecialTaskComment(
        id: 22,
        parentId: 11,
        body: 'Noted.',
        author: 'Sara Khan',
      ),
    );

    expect(withComment.comments.length, 2);
    expect(duplicate.comments.length, 2);
    expect(withReply.comments.first.replies.single.body, 'Noted.');
  });

  test('local websocket hosts stay reachable from the device', () {
    expect(SpecialTaskCommentRealtime.socketHost('localhost'), '127.0.0.1');
    expect(SpecialTaskCommentRealtime.socketHost('sls.example.com'), 'sls.example.com');
  });
}
