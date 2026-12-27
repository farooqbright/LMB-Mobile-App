class TeacherMeeting {
  const TeacherMeeting({
    required this.id,
    required this.title,
    this.agenda,
    this.startsAtLabel,
    this.endsAtLabel,
    this.meetUrl,
    this.arrangedBy,
    this.canJoin = false,
  });

  final int id;
  final String title;
  final String? agenda;
  final String? startsAtLabel;
  final String? endsAtLabel;
  final String? meetUrl;
  final String? arrangedBy;
  final bool canJoin;

  factory TeacherMeeting.fromJson(Map<String, dynamic> json) {
    final url = _asString(json['meet_url']);
    return TeacherMeeting(
      id: _asInt(json['id']) ?? 0,
      title: _asString(json['title']) ?? 'Meeting',
      agenda: _asString(json['agenda']),
      startsAtLabel: _asString(json['starts_at_label']),
      endsAtLabel: _asString(json['ends_at_label']),
      meetUrl: url,
      arrangedBy: _asString(json['arranged_by']),
      canJoin: json['can_join'] == true && url != null,
    );
  }
}

int? _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

String? _asString(dynamic value) {
  if (value == null) return null;
  if (value is String) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
  return value.toString();
}
