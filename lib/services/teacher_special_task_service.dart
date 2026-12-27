import '../core/constants/api_endpoints.dart';
import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../models/auth_session.dart';
import '../models/teacher_special_task.dart';

class TeacherSpecialTaskService {
  TeacherSpecialTaskService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Map<String, String> _query(AuthSession session) {
    final domain = session.school?.domain?.trim() ?? '';
    if (domain.isEmpty) {
      throw const ApiException('School domain is missing. Please sign in again.');
    }
    final branchId = session.activeBranchId;
    if (branchId == null || branchId < 1) {
      throw const ApiException('Select a branch to view special tasks.');
    }
    return {
      'domain': domain,
      'branch_id': '$branchId',
    };
  }

  Future<TeacherSpecialTaskList> fetch(
    AuthSession session, {
    String scope = 'to',
    String status = '',
  }) async {
    final json = await _client.get(
      ApiEndpoints.teacherSpecialTasks,
      token: session.token,
      query: {
        ..._query(session),
        'scope': scope,
        if (status.isNotEmpty) 'status': status,
      },
    );
    final data = json['data'];
    if (data is! Map<String, dynamic>) {
      throw const ApiException('Unexpected special tasks response.');
    }
    return TeacherSpecialTaskList.fromJson(data);
  }

  Future<int> unreadCount(AuthSession session) async {
    final json = await _client.get(
      ApiEndpoints.teacherSpecialTaskUnread,
      token: session.token,
      query: _query(session),
    );
    final data = json['data'];
    if (data is! Map) return 0;
    final value = data['unread_comments'];
    if (value is int) return value;
    return int.tryParse('$value') ?? 0;
  }

  Future<TeacherSpecialTask> show(AuthSession session, int taskId) async {
    final json = await _client.get(
      ApiEndpoints.teacherSpecialTaskShow,
      token: session.token,
      query: {
        ..._query(session),
        'task_id': '$taskId',
      },
    );
    return _task(json);
  }

  Future<TeacherSpecialTask> updateStatus(
    AuthSession session, {
    required int taskId,
    required String status,
    String? note,
  }) async {
    final json = await _client.post(
      ApiEndpoints.teacherSpecialTaskStatus,
      token: session.token,
      body: {
        ..._query(session),
        'task_id': taskId,
        'status': status,
        if (note != null && note.trim().isNotEmpty) 'completion_note': note.trim(),
      },
    );
    return _task(json);
  }

  Future<TeacherSpecialTask> comment(
    AuthSession session, {
    required int taskId,
    required String body,
    int? parentId,
  }) async {
    final json = await _client.post(
      ApiEndpoints.teacherSpecialTaskComment,
      token: session.token,
      body: {
        ..._query(session),
        'task_id': taskId,
        'body': body.trim(),
        if (parentId != null) 'parent_id': parentId,
      },
    );
    return _task(json);
  }

  Future<List<SpecialTaskAssigneeOption>> assignees(AuthSession session) async {
    final json = await _client.get(
      ApiEndpoints.teacherSpecialTaskAssignees,
      token: session.token,
      query: _query(session),
    );
    final data = json['data'];
    if (data is! Map) return const [];
    final people = <SpecialTaskAssigneeOption>[];
    for (final key in ['teachers', 'staff']) {
      final rows = data[key];
      if (rows is! List) continue;
      people.addAll(
        rows.whereType<Map>().map(
              (row) => SpecialTaskAssigneeOption.fromJson(Map<String, dynamic>.from(row)),
            ),
      );
    }
    return people.where((person) => person.value.isNotEmpty).toList(growable: false);
  }

  Future<void> create(
    AuthSession session, {
    required String title,
    String? description,
    String? dueDate,
    required List<String> assignees,
    String? teamLead,
  }) async {
    await _client.post(
      ApiEndpoints.teacherSpecialTasks,
      token: session.token,
      body: {
        ..._query(session),
        'title': title.trim(),
        if (description != null && description.trim().isNotEmpty) 'description': description.trim(),
        if (dueDate != null && dueDate.isNotEmpty) 'due_date': dueDate,
        'assignees': assignees,
        if (teamLead != null && teamLead.isNotEmpty) 'team_lead': teamLead,
      },
    );
  }

  TeacherSpecialTask _task(Map<String, dynamic> json) {
    final data = json['data'];
    final task = data is Map ? data['task'] : null;
    if (task is! Map) {
      throw const ApiException('Unexpected special task response.');
    }
    return TeacherSpecialTask.fromJson(Map<String, dynamic>.from(task));
  }
}
