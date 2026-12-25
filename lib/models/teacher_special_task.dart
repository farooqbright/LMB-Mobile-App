class SpecialTaskAssigneeOption {
  const SpecialTaskAssigneeOption({
    required this.value,
    required this.name,
    required this.label,
  });

  final String value;
  final String name;
  final String label;

  factory SpecialTaskAssigneeOption.fromJson(Map<String, dynamic> json) {
    return SpecialTaskAssigneeOption(
      value: json['value']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      label: json['label']?.toString() ?? json['name']?.toString() ?? '',
    );
  }
}

class SpecialTaskPerson {
  const SpecialTaskPerson({
    required this.name,
    required this.type,
    required this.isTeamLead,
  });

  final String name;
  final String type;
  final bool isTeamLead;

  factory SpecialTaskPerson.fromJson(Map<String, dynamic> json) {
    return SpecialTaskPerson(
      name: json['name']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      isTeamLead: json['is_team_lead'] == true,
    );
  }
}

class SpecialTaskRealtimeConfig {
  const SpecialTaskRealtimeConfig({
    required this.key,
    required this.host,
    required this.port,
    required this.scheme,
    required this.channel,
    this.event = 'special-task.comment',
    this.tenantId = '',
    this.taskId = 0,
  });

  final String key;
  final String host;
  final int port;
  final String scheme;
  final String channel;
  final String event;
  final String tenantId;
  final int taskId;

  bool get isReady =>
      key.trim().isNotEmpty &&
      host.trim().isNotEmpty &&
      channel.trim().isNotEmpty &&
      port > 0;

  bool get useTls => scheme.toLowerCase() == 'https';

  factory SpecialTaskRealtimeConfig.fromJson(Map<String, dynamic> json) {
    return SpecialTaskRealtimeConfig(
      key: json['key']?.toString() ?? '',
      host: json['host']?.toString() ?? '',
      port: int.tryParse('${json['port']}') ?? 0,
      scheme: json['scheme']?.toString() ?? 'https',
      channel: json['channel']?.toString() ?? '',
      event: json['event']?.toString() ?? 'special-task.comment',
      tenantId: json['tenant_id']?.toString() ?? '',
      taskId: int.tryParse('${json['task_id']}') ?? 0,
    );
  }
}

class SpecialTaskComment {
  const SpecialTaskComment({
    required this.id,
    required this.body,
    required this.author,
    this.parentId,
    this.createdAt,
    this.replies = const [],
  });

  final int id;
  final int? parentId;
  final String body;
  final String author;
  final DateTime? createdAt;
  final List<SpecialTaskComment> replies;

  SpecialTaskComment copyWith({
    List<SpecialTaskComment>? replies,
  }) {
    return SpecialTaskComment(
      id: id,
      parentId: parentId,
      body: body,
      author: author,
      createdAt: createdAt,
      replies: replies ?? this.replies,
    );
  }

  factory SpecialTaskComment.fromJson(Map<String, dynamic> json) {
    final rawReplies = json['replies'];
    final parentId = int.tryParse('${json['parent_id'] ?? ''}');
    return SpecialTaskComment(
      id: int.tryParse('${json['id']}') ?? 0,
      parentId: parentId != null && parentId > 0 ? parentId : null,
      body: json['body']?.toString() ?? '',
      author: json['author']?.toString() ?? 'User',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
      replies: rawReplies is List
          ? rawReplies
              .whereType<Map>()
              .map((row) => SpecialTaskComment.fromJson(Map<String, dynamic>.from(row)))
              .toList(growable: false)
          : const [],
    );
  }
}

class TeacherSpecialTask {
  const TeacherSpecialTask({
    required this.id,
    required this.title,
    required this.status,
    required this.statusLabel,
    this.description,
    this.dueDate,
    this.isOpen = false,
    this.isOverdue = false,
    this.assigneeSummary = '',
    this.teamLead = '',
    this.assignedBy,
    this.assignedByMe = false,
    this.canUpdateStatus = false,
    this.canCancel = false,
    this.unreadComments = 0,
    this.completionNote,
    this.assignees = const [],
    this.comments = const [],
    this.realtime,
  });

  final int id;
  final String title;
  final String? description;
  final String? dueDate;
  final String status;
  final String statusLabel;
  final bool isOpen;
  final bool isOverdue;
  final String assigneeSummary;
  final String teamLead;
  final String? assignedBy;
  final bool assignedByMe;
  final bool canUpdateStatus;
  final bool canCancel;
  final int unreadComments;
  final String? completionNote;
  final List<SpecialTaskPerson> assignees;
  final List<SpecialTaskComment> comments;
  final SpecialTaskRealtimeConfig? realtime;

  bool containsComment(int commentId) {
    for (final comment in comments) {
      if (comment.id == commentId) return true;
      if (comment.replies.any((reply) => reply.id == commentId)) return true;
    }
    return false;
  }

  TeacherSpecialTask copyWith({
    List<SpecialTaskComment>? comments,
    SpecialTaskRealtimeConfig? realtime,
  }) {
    return TeacherSpecialTask(
      id: id,
      title: title,
      description: description,
      dueDate: dueDate,
      status: status,
      statusLabel: statusLabel,
      isOpen: isOpen,
      isOverdue: isOverdue,
      assigneeSummary: assigneeSummary,
      teamLead: teamLead,
      assignedBy: assignedBy,
      assignedByMe: assignedByMe,
      canUpdateStatus: canUpdateStatus,
      canCancel: canCancel,
      unreadComments: unreadComments,
      completionNote: completionNote,
      assignees: assignees,
      comments: comments ?? this.comments,
      realtime: realtime ?? this.realtime,
    );
  }

  TeacherSpecialTask withIncomingComment(SpecialTaskComment incoming) {
    if (incoming.id < 1 || containsComment(incoming.id)) return this;

    if (incoming.parentId != null) {
      var attached = false;
      final next = comments.map((comment) {
        if (comment.id != incoming.parentId) return comment;
        attached = true;
        return comment.copyWith(replies: [...comment.replies, incoming]);
      }).toList(growable: false);
      return attached ? copyWith(comments: next) : this;
    }

    return copyWith(comments: [...comments, incoming]);
  }

  factory TeacherSpecialTask.fromJson(Map<String, dynamic> json) {
    final people = json['assignees'];
    final comments = json['comments'];
    final realtime = json['realtime'];
    return TeacherSpecialTask(
      id: int.tryParse('${json['id']}') ?? 0,
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString(),
      dueDate: json['due_date']?.toString(),
      status: json['status']?.toString() ?? 'pending',
      statusLabel: json['status_label']?.toString() ?? 'Pending',
      isOpen: json['is_open'] == true,
      isOverdue: json['is_overdue'] == true,
      assigneeSummary: json['assignee_summary']?.toString() ?? '',
      teamLead: json['team_lead']?.toString() ?? '',
      assignedBy: json['assigned_by']?.toString(),
      assignedByMe: json['assigned_by_me'] == true,
      canUpdateStatus: json['can_update_status'] == true,
      canCancel: json['can_cancel'] == true,
      unreadComments: int.tryParse('${json['unread_comments']}') ?? 0,
      completionNote: json['completion_note']?.toString(),
      assignees: people is List
          ? people
              .whereType<Map>()
              .map((row) => SpecialTaskPerson.fromJson(Map<String, dynamic>.from(row)))
              .toList(growable: false)
          : const [],
      comments: comments is List
          ? comments
              .whereType<Map>()
              .map((row) => SpecialTaskComment.fromJson(Map<String, dynamic>.from(row)))
              .toList(growable: false)
          : const [],
      realtime: realtime is Map
          ? SpecialTaskRealtimeConfig.fromJson(Map<String, dynamic>.from(realtime))
          : null,
    );
  }
}

class TeacherSpecialTaskList {
  const TeacherSpecialTaskList({
    required this.tasks,
    required this.canAssign,
    required this.scope,
    required this.status,
    this.toCount = 0,
    this.byCount = 0,
    this.statusCounts = const {},
  });

  final List<TeacherSpecialTask> tasks;
  final bool canAssign;
  final String scope;
  final String status;
  final int toCount;
  final int byCount;
  final Map<String, int> statusCounts;

  factory TeacherSpecialTaskList.fromJson(Map<String, dynamic> json) {
    final raw = json['tasks'];
    final counts = json['counts'];
    final statusCounts = json['status_counts'];
    return TeacherSpecialTaskList(
      canAssign: json['can_assign'] == true,
      scope: json['scope']?.toString() ?? 'to',
      status: json['status']?.toString() ?? '',
      toCount: counts is Map ? int.tryParse('${counts['to']}') ?? 0 : 0,
      byCount: counts is Map ? int.tryParse('${counts['by']}') ?? 0 : 0,
      statusCounts: statusCounts is Map
          ? statusCounts.map((key, value) => MapEntry('$key', int.tryParse('$value') ?? 0))
          : const {},
      tasks: raw is List
          ? raw
              .whereType<Map>()
              .map((row) => TeacherSpecialTask.fromJson(Map<String, dynamic>.from(row)))
              .where((task) => task.id > 0)
              .toList(growable: false)
          : const [],
    );
  }
}
