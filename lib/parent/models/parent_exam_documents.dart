class ParentDatesheetData {
  const ParentDatesheetData({
    this.studentName,
    this.className,
    this.sectionName,
    this.branchName,
    this.hasEnrollment = true,
    this.datesheets = const [],
  });

  final String? studentName;
  final String? className;
  final String? sectionName;
  final String? branchName;
  final bool hasEnrollment;
  final List<ParentDatesheet> datesheets;

  String get classLabel => _classLabel(className, sectionName);

  bool get isEmpty => datesheets.isEmpty;

  List<ParentDatesheet> visibleSheets({
    required bool phase,
    required DateTime now,
  }) {
    final sheets = [
      for (final sheet in datesheets)
        if (sheet.isPhase == phase && sheet.isCurrentOn(now)) sheet,
    ];
    sheets.sort((left, right) {
      final leftDate = left.lastPaperOn;
      final rightDate = right.lastPaperOn;
      if (leftDate != null && rightDate != null) {
        final byDate = rightDate.compareTo(leftDate);
        if (byDate != 0) return byDate;
      } else if (leftDate != null) {
        return -1;
      } else if (rightDate != null) {
        return 1;
      }
      return right.id.compareTo(left.id);
    });
    return sheets;
  }

  factory ParentDatesheetData.fromJson(Map<String, dynamic> json) {
    final student = _asMap(json['student']) ?? const <String, dynamic>{};
    return ParentDatesheetData(
      studentName: _asString(student['full_name']) ?? _asString(json['student_name']),
      className: _asString(student['class_name']) ?? _asString(json['class_name']),
      sectionName:
          _asString(student['section_name']) ?? _asString(json['section_name']),
      branchName:
          _asString(student['branch_name']) ?? _asString(json['branch_name']),
      hasEnrollment: json['has_enrollment'] != false,
      datesheets: _asObjectList(json['datesheets'], ParentDatesheet.fromJson),
    );
  }
}

class ParentDatesheet {
  const ParentDatesheet({
    required this.id,
    this.kind = 'exam',
    this.kindLabel,
    this.title,
    this.examName,
    this.sessionName,
    this.period,
    this.lastPaperDate,
    this.itemCount = 0,
    this.canDownloadPdf = false,
    this.items = const [],
  });

  final int id;
  final String kind;
  final String? kindLabel;
  final String? title;
  final String? examName;
  final String? sessionName;
  final String? period;
  final String? lastPaperDate;
  final int itemCount;
  final bool canDownloadPdf;
  final List<ParentDatesheetItem> items;

  bool get isPhase => kind == 'phase';

  bool get isExam => !isPhase;

  String get downloadKey => '$kind-$id';

  String get displayTitle =>
      (title ?? '').trim().isNotEmpty ? title!.trim() : 'Datesheet';

  String get displayKind =>
      (kindLabel ?? '').trim().isNotEmpty ? kindLabel!.trim() : 'Exam';

  String get metaLine {
    final subjects = itemCount == 1 ? '1 subject' : '$itemCount subjects';
    return [
      if ((examName ?? '').trim().isNotEmpty) examName!.trim(),
      if ((sessionName ?? '').trim().isNotEmpty) sessionName!.trim(),
      if ((period ?? '').trim().isNotEmpty) period!.trim(),
      subjects,
    ].join(' · ');
  }

  DateTime? get lastPaperOn {
    final fromField = parsePaperDate(lastPaperDate);
    if (fromField != null) return fromField;
    DateTime? last;
    for (final item in items) {
      final date = item.paperOn;
      if (date == null) continue;
      if (last == null || date.isAfter(last)) last = date;
    }
    return last;
  }

  /// Hide a datesheet once today is after its last paper.
  bool isCurrentOn(DateTime now) {
    final last = lastPaperOn;
    if (last == null) return true;
    final today = DateTime(now.year, now.month, now.day);
    return !today.isAfter(last);
  }

  factory ParentDatesheet.fromJson(Map<String, dynamic> json) {
    final itemCount = _asInt(json['item_count']) ?? 0;
    return ParentDatesheet(
      id: _asInt(json['id']) ?? 0,
      kind: _asString(json['kind']) ?? 'exam',
      kindLabel: _asString(json['kind_label']),
      title: _asString(json['title']),
      examName: _asString(json['exam_name']),
      sessionName: _asString(json['session_name']),
      period: _asString(json['period']),
      lastPaperDate: _asString(json['last_paper_date']),
      itemCount: itemCount,
      canDownloadPdf: json['can_download_pdf'] == true ||
          (json.containsKey('can_download_pdf') ? false : itemCount > 0),
      items: _asObjectList(json['items'], ParentDatesheetItem.fromJson),
    );
  }
}

class ParentDatesheetItem {
  const ParentDatesheetItem({
    this.date,
    this.examDate,
    this.weekday,
    this.subject,
    this.time,
    this.room,
    this.marks,
  });

  final String? date;
  final String? examDate;
  final String? weekday;
  final String? subject;
  final String? time;
  final String? room;
  final String? marks;

  DateTime? get paperOn => parsePaperDate(examDate) ?? parsePaperDate(date);

  String get dateLabel {
    final day = (date ?? '').trim();
    if (day.isEmpty) return '—';
    return day;
  }

  String get timeRoomLabel {
    final schedule = _blankIfDash(time);
    final venue = _blankIfDash(room);
    if (schedule != null && venue != null) return '$schedule\nRoom $venue';
    if (schedule != null) return schedule;
    if (venue != null) return 'Room $venue';
    return '—';
  }

  factory ParentDatesheetItem.fromJson(Map<String, dynamic> json) {
    return ParentDatesheetItem(
      date: _asString(json['date']),
      examDate: _asString(json['exam_date']),
      weekday: _asString(json['weekday']),
      subject: _asString(json['subject']),
      time: _asString(json['time']),
      room: _asString(json['room']),
      marks: _asString(json['marks']),
    );
  }
}

class ParentResultCardData {
  const ParentResultCardData({
    this.studentName,
    this.className,
    this.sectionName,
    this.branchName,
    this.hasEnrollment = true,
    this.results = const [],
  });

  final String? studentName;
  final String? className;
  final String? sectionName;
  final String? branchName;
  final bool hasEnrollment;
  final List<ParentResultCard> results;

  String get classLabel => _classLabel(className, sectionName);

  bool get isEmpty => results.isEmpty;

  List<ParentResultCard> visibleResults({required bool phase}) {
    final cards = [
      for (final card in results)
        if (card.isPhase == phase) card,
    ];
    cards.sort((left, right) {
      final leftDate = left.sortOn;
      final rightDate = right.sortOn;
      if (leftDate != null && rightDate != null) {
        final byDate = rightDate.compareTo(leftDate);
        if (byDate != 0) return byDate;
      } else if (leftDate != null) {
        return -1;
      } else if (rightDate != null) {
        return 1;
      }
      return right.id.compareTo(left.id);
    });
    return cards;
  }

  factory ParentResultCardData.fromJson(Map<String, dynamic> json) {
    final student = _asMap(json['student']) ?? const <String, dynamic>{};
    return ParentResultCardData(
      studentName: _asString(student['full_name']) ?? _asString(json['student_name']),
      className: _asString(student['class_name']) ?? _asString(json['class_name']),
      sectionName:
          _asString(student['section_name']) ?? _asString(json['section_name']),
      branchName:
          _asString(student['branch_name']) ?? _asString(json['branch_name']),
      hasEnrollment: json['has_enrollment'] != false,
      results: _asObjectList(json['results'], ParentResultCard.fromJson),
    );
  }
}

class ParentResultCard {
  const ParentResultCard({
    required this.id,
    this.kind = 'exam',
    this.kindLabel,
    this.examName,
    this.sessionName,
    this.startDate,
    this.endDate,
    this.sortDate,
    this.percentage,
    this.grade,
    this.passed,
    this.position,
    this.subjectsCount = 0,
    this.canDownloadPdf = true,
  });

  final int id;
  final String kind;
  final String? kindLabel;
  final String? examName;
  final String? sessionName;
  final String? startDate;
  final String? endDate;
  final String? sortDate;
  final double? percentage;
  final String? grade;
  final bool? passed;
  final String? position;
  final int subjectsCount;
  final bool canDownloadPdf;

  bool get isPhase => kind == 'phase';

  String get downloadKey => '$kind-$id';

  DateTime? get sortOn =>
      parsePaperDate(sortDate) ?? parsePaperDate(endDate) ?? parsePaperDate(startDate);

  String get displayTitle =>
      (examName ?? '').trim().isNotEmpty ? examName!.trim() : 'Exam';

  String get displayKind =>
      (kindLabel ?? '').trim().isNotEmpty ? kindLabel!.trim() : 'Exam';

  String get metaLine {
    final subjects =
        subjectsCount == 1 ? '1 subject' : '$subjectsCount subjects';
    return [
      if ((sessionName ?? '').trim().isNotEmpty) sessionName!.trim(),
      subjects,
    ].join(' · ');
  }

  String get percentageLabel {
    if (percentage == null) return '—';
    return '${percentage!.toStringAsFixed(1)}%';
  }

  String? get resultLabel {
    if (passed == true) return 'Pass';
    if (passed == false) return 'Fail';
    return null;
  }

  factory ParentResultCard.fromJson(Map<String, dynamic> json) {
    return ParentResultCard(
      id: _asInt(json['id']) ?? 0,
      kind: _asString(json['kind']) ?? 'exam',
      kindLabel: _asString(json['kind_label']),
      examName: _asString(json['exam_name']),
      sessionName: _asString(json['session_name']),
      startDate: _asString(json['start_date']),
      endDate: _asString(json['end_date']),
      sortDate: _asString(json['sort_date']),
      percentage: _asDouble(json['percentage']),
      grade: _asString(json['grade']),
      passed: json['passed'] is bool ? json['passed'] as bool : null,
      position: _asString(json['position']) ??
          (_asInt(json['position']) != null ? '${_asInt(json['position'])}' : null),
      subjectsCount: _asInt(json['subjects_count']) ?? 0,
      canDownloadPdf: json['can_download_pdf'] != false,
    );
  }
}

class ParentResultDetail {
  const ParentResultDetail({
    required this.id,
    this.kind = 'exam',
    this.kindLabel,
    this.examName,
    this.sessionName,
    this.classSection,
    this.studentName,
    this.rollNumber,
    this.fatherName,
    this.photoUrl,
    this.className,
    this.sectionName,
    this.percentage,
    this.grade,
    this.passed,
    this.position,
    this.totalObtained,
    this.totalMax,
    this.subjectsCount = 0,
    this.testsCount = 0,
    this.markedCount = 0,
    this.usesGrading = false,
    this.usesPassing = false,
    this.gradeRemarks,
    this.testHeaders = const [],
    this.testTotals = const [],
    this.maxTests = 0,
    this.rows = const [],
    this.subjectGroups = const [],
    this.canDownloadPdf = true,
  });

  final int id;
  final String kind;
  final String? kindLabel;
  final String? examName;
  final String? sessionName;
  final String? classSection;
  final String? studentName;
  final String? rollNumber;
  final String? fatherName;
  final String? photoUrl;
  final String? className;
  final String? sectionName;
  final double? percentage;
  final String? grade;
  final bool? passed;
  final String? position;
  final double? totalObtained;
  final double? totalMax;
  final int subjectsCount;
  final int testsCount;
  final int markedCount;
  final bool usesGrading;
  final bool usesPassing;
  final String? gradeRemarks;
  final List<String> testHeaders;
  final List<ParentResultTestTotal> testTotals;
  final int maxTests;
  final List<ParentResultSubjectRow> rows;
  final List<ParentResultSubjectGroup> subjectGroups;
  final bool canDownloadPdf;

  bool get isPhase => kind == 'phase';

  String get displayTitle =>
      (examName ?? '').trim().isNotEmpty ? examName!.trim() : 'Exam';

  String get classLabel => _classLabel(className, sectionName);

  String get bannerTitle {
    final extra = (classSection ?? '').trim();
    if (extra.isEmpty) return 'RESULT CARD';
    return extra.startsWith('(') ? 'RESULT CARD $extra' : 'RESULT CARD · $extra';
  }

  String get subtitle {
    return [
      if ((examName ?? '').trim().isNotEmpty) examName!.trim(),
      if ((sessionName ?? '').trim().isNotEmpty) sessionName!.trim(),
    ].join(' · ');
  }

  String get percentageLabel => formatResultPercent(percentage);

  String get resultLabel {
    if (passed == true) return 'Pass';
    if (passed == false) return 'Fail';
    return '—';
  }

  String get obtainedStatLabel {
    if (markedCount < 1 || totalObtained == null) return '—';
    return formatResultMarks(totalObtained);
  }

  String get totalStatLabel {
    if (totalMax == null || totalMax! <= 0) return '—';
    return formatResultMarks(totalMax, decimals: 0);
  }

  String get phaseTotalMarksLabel {
    if (totalObtained == null) return '—';
    final obtained = formatResultMarks(totalObtained);
    final max = totalMax == null ? '—' : formatResultMarks(totalMax, decimals: 0);
    return '$obtained / $max';
  }

  String get gradeRemarksLabel {
    final value = (gradeRemarks ?? '').trim();
    return value.isEmpty ? '—' : value;
  }

  String testTotalLabel(int index) {
    if (index < 0 || index >= testTotals.length) return '—';
    return testTotals[index].displayScore;
  }

  factory ParentResultDetail.fromJson(Map<String, dynamic> json) {
    final headers = [
      for (final header in (json['test_headers'] is List
          ? json['test_headers'] as List
          : const []))
        if (_asString(header) != null) _asString(header)!,
    ];
    return ParentResultDetail(
      id: _asInt(json['id']) ?? 0,
      kind: _asString(json['kind']) ?? 'exam',
      kindLabel: _asString(json['kind_label']),
      examName: _asString(json['exam_name']),
      sessionName: _asString(json['session_name']),
      classSection: _asString(json['class_section']),
      studentName: _asString(json['student_name']),
      rollNumber: _asString(json['roll_number']),
      fatherName: _asString(json['father_name']),
      photoUrl: _asString(json['photo_url']),
      className: _asString(json['class_name']),
      sectionName: _asString(json['section_name']),
      percentage: _asDouble(json['percentage']),
      grade: _asString(json['grade']),
      passed: json['passed'] is bool ? json['passed'] as bool : null,
      position: _asString(json['position']) ??
          (_asInt(json['position']) != null ? '${_asInt(json['position'])}' : null),
      totalObtained: _asDouble(json['total_obtained']),
      totalMax: _asDouble(json['total_max']),
      subjectsCount: _asInt(json['subjects_count']) ?? 0,
      testsCount: _asInt(json['tests_count']) ?? 0,
      markedCount: _asInt(json['marked_count']) ?? 0,
      usesGrading: json['uses_grading'] == true,
      usesPassing: json['uses_passing'] == true,
      gradeRemarks: _asString(json['grade_remarks']),
      testHeaders: headers,
      testTotals: _asObjectList(json['test_totals'], ParentResultTestTotal.fromJson),
      maxTests: _asInt(json['max_tests']) ?? headers.length,
      rows: _asObjectList(json['rows'], ParentResultSubjectRow.fromJson),
      subjectGroups:
          _asObjectList(json['subject_groups'], ParentResultSubjectGroup.fromJson),
      canDownloadPdf: json['can_download_pdf'] != false,
    );
  }
}

class ParentResultSubjectRow {
  const ParentResultSubjectRow({
    this.subject,
    this.examDate,
    this.totalMarks,
    this.marksObtained,
    this.isAbsent = false,
    this.percentage,
    this.grade,
    this.passed,
    this.obtainedLabel,
  });

  final String? subject;
  final String? examDate;
  final double? totalMarks;
  final double? marksObtained;
  final bool isAbsent;
  final double? percentage;
  final String? grade;
  final bool? passed;
  final String? obtainedLabel;

  String get subjectLabel =>
      (subject ?? '').trim().isNotEmpty ? subject!.trim() : 'Subject';

  String get totalLabel => formatResultMarks(totalMarks, decimals: 0);

  String get obtainedDisplay {
    final label = (obtainedLabel ?? '').trim();
    if (label.isNotEmpty) return label;
    if (isAbsent) return 'Absent';
    return formatResultMarks(marksObtained);
  }

  String get percentageLabel => formatResultPercent(percentage, suffix: false);

  String get resultLabel {
    if (passed == true) return 'Pass';
    if (passed == false) return 'Fail';
    return '—';
  }

  factory ParentResultSubjectRow.fromJson(Map<String, dynamic> json) {
    return ParentResultSubjectRow(
      subject: _asString(json['subject']),
      examDate: _asString(json['exam_date']),
      totalMarks: _asDouble(json['total_marks']),
      marksObtained: _asDouble(json['marks_obtained']),
      isAbsent: json['is_absent'] == true,
      percentage: _asDouble(json['percentage']),
      grade: _asString(json['grade']),
      passed: json['passed'] is bool ? json['passed'] as bool : null,
      obtainedLabel: _asString(json['obtained_label']),
    );
  }
}

class ParentResultSubjectGroup {
  const ParentResultSubjectGroup({
    this.subject,
    this.average,
    this.grade,
    this.passed,
    this.tests = const [],
  });

  final String? subject;
  final double? average;
  final String? grade;
  final bool? passed;
  final List<ParentResultTestMark> tests;

  String get subjectLabel =>
      (subject ?? '').trim().isNotEmpty ? subject!.trim() : 'Subject';

  String get averageLabel => formatResultPercent(average, suffix: false);

  String remark({required bool usesGrading, required bool usesPassing}) {
    if (usesGrading) {
      final value = (grade ?? '').trim();
      return value.isEmpty ? '—' : value;
    }
    if (usesPassing) {
      if (passed == true) return 'Pass';
      if (passed == false) return 'Fail';
    }
    return '—';
  }

  factory ParentResultSubjectGroup.fromJson(Map<String, dynamic> json) {
    return ParentResultSubjectGroup(
      subject: _asString(json['subject']),
      average: _asDouble(json['average']),
      grade: _asString(json['grade']),
      passed: json['passed'] is bool ? json['passed'] as bool : null,
      tests: _asObjectList(json['tests'], ParentResultTestMark.fromJson),
    );
  }
}

class ParentResultTestTotal {
  const ParentResultTestTotal({
    this.obtained,
    this.total,
    this.scoreLabel,
  });

  final double? obtained;
  final double? total;
  final String? scoreLabel;

  String get displayScore {
    final label = (scoreLabel ?? '').trim();
    if (label.isNotEmpty) return label;
    if (obtained == null) return '—';
    final marks = formatResultMarks(obtained);
    if (total == null) return marks;
    return '$marks / ${formatResultMarks(total, decimals: 0)}';
  }

  factory ParentResultTestTotal.fromJson(Map<String, dynamic> json) {
    return ParentResultTestTotal(
      obtained: _asDouble(json['obtained']),
      total: _asDouble(json['total']),
      scoreLabel: _asString(json['score_label']),
    );
  }
}

class ParentResultTestMark {
  const ParentResultTestMark({
    this.testName,
    this.examDate,
    this.totalMarks,
    this.marksObtained,
    this.isAbsent = false,
    this.percentage,
    this.grade,
    this.passed,
    this.scoreLabel,
  });

  final String? testName;
  final String? examDate;
  final double? totalMarks;
  final double? marksObtained;
  final bool isAbsent;
  final double? percentage;
  final String? grade;
  final bool? passed;
  final String? scoreLabel;

  String get displayScore {
    final label = (scoreLabel ?? '').trim();
    if (label.isNotEmpty) return label;
    if (isAbsent) return 'Absent';
    if (marksObtained == null) return '—';
    final obtained = formatResultMarks(marksObtained);
    if (totalMarks == null) return obtained;
    return '$obtained / ${formatResultMarks(totalMarks, decimals: 0)}';
  }

  factory ParentResultTestMark.fromJson(Map<String, dynamic> json) {
    return ParentResultTestMark(
      testName: _asString(json['test_name']),
      examDate: _asString(json['exam_date']),
      totalMarks: _asDouble(json['total_marks']),
      marksObtained: _asDouble(json['marks_obtained']),
      isAbsent: json['is_absent'] == true,
      percentage: _asDouble(json['percentage']),
      grade: _asString(json['grade']),
      passed: json['passed'] is bool ? json['passed'] as bool : null,
      scoreLabel: _asString(json['score_label']),
    );
  }
}

String formatResultMarks(num? value, {int decimals = 1}) {
  if (value == null) return '—';
  if (decimals <= 0) return value.round().toString();
  var text = value.toStringAsFixed(decimals);
  if (text.contains('.')) {
    text = text.replaceFirst(RegExp(r'0+$'), '');
    if (text.endsWith('.')) {
      text = text.substring(0, text.length - 1);
    }
  }
  return text;
}

String formatResultPercent(num? value, {bool suffix = true}) {
  if (value == null) return '—';
  final text = value.toStringAsFixed(1);
  return suffix ? '$text%' : text;
}

DateTime? parsePaperDate(String? value) {
  final raw = value?.trim();
  if (raw == null || raw.isEmpty) return null;

  final iso = DateTime.tryParse(raw);
  if (iso != null) return DateTime(iso.year, iso.month, iso.day);

  final match = RegExp(r'^(\d{1,2})\s+([A-Za-z]+)\s+(\d{4})$').firstMatch(raw);
  if (match == null) return null;
  final month = _monthNumber(match.group(2)!);
  if (month == null) return null;
  final day = int.tryParse(match.group(1)!);
  final year = int.tryParse(match.group(3)!);
  if (day == null || year == null) return null;
  return DateTime(year, month, day);
}

int? _monthNumber(String label) {
  const months = <String, int>{
    'jan': 1,
    'january': 1,
    'feb': 2,
    'february': 2,
    'mar': 3,
    'march': 3,
    'apr': 4,
    'april': 4,
    'may': 5,
    'jun': 6,
    'june': 6,
    'jul': 7,
    'july': 7,
    'aug': 8,
    'august': 8,
    'sep': 9,
    'sept': 9,
    'september': 9,
    'oct': 10,
    'october': 10,
    'nov': 11,
    'november': 11,
    'dec': 12,
    'december': 12,
  };
  return months[label.toLowerCase()];
}

String? _blankIfDash(String? value) {
  final trimmed = value?.trim();
  if (trimmed == null || trimmed.isEmpty || trimmed == '—') return null;
  return trimmed;
}

String _classLabel(String? className, String? sectionName) {
  final klass = className?.trim();
  final section = sectionName?.trim();
  if (klass != null && klass.isNotEmpty && section != null && section.isNotEmpty) {
    return '$klass - $section';
  }
  if (klass != null && klass.isNotEmpty) return klass;
  if (section != null && section.isNotEmpty) return section;
  return '';
}

int? _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

double? _asDouble(dynamic value) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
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

Map<String, dynamic>? _asMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return null;
}

List<T> _asObjectList<T>(
  dynamic value,
  T Function(Map<String, dynamic> json) map,
) {
  if (value is List) {
    return [
      for (final item in value)
        if (_asMap(item) != null) map(_asMap(item)!),
    ];
  }
  return const [];
}
