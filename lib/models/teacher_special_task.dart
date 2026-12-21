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

class SpecialTaskComment {
  const SpecialTaskComment({
    required this.id,
    required this.body,
    required this.author,
    this.createdAt,
    this.replies = const [],
  });

  final int id;
  final String body;
  final String author;
  final DateTime? createdAt;
  final List<SpecialTaskComment> replies;

  factory SpecialTaskComment.fromJson(Map<String, dynamic> json) {
    final rawReplies = json['replies'];
    return SpecialTaskComment(
      id: int.tryParse('${json['id']}') ?? 0,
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

  factory TeacherSpecialTask.fromJson(Map<String, dynamic> json) {
    final people = json['assignees'];
    final comments = json['comments'];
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
