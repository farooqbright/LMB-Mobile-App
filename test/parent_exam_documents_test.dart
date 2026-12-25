import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lmssystem/core/constants/app_strings.dart';
import 'package:lmssystem/core/network/api_client.dart';
import 'package:lmssystem/core/network/downloaded_file.dart';
import 'package:lmssystem/models/auth_session.dart';
import 'package:lmssystem/parent/models/parent_exam_documents.dart';
import 'package:lmssystem/parent/screens/parent_datesheet_view.dart';
import 'package:lmssystem/parent/screens/parent_result_card_view.dart';
import 'package:lmssystem/parent/screens/parent_results_view.dart';
import 'package:lmssystem/parent/services/parent_exam_document_service.dart';
import 'package:lmssystem/parent/services/parent_pdf_opener.dart';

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
          'photo_url':
              'http://sls.localhost/tenancy/assets/branches/1/Students/ahmed.jpg',
        },
      ],
    },
    'selected_student_id': 11,
  });
}

Map<String, dynamic> _apiEnvelope(Map<String, dynamic> payload) {
  return {'status': 'success', 'data': payload};
}

DateTime _datesheetNow() => DateTime(2026, 10, 31);

Map<String, dynamic> _datesheetItem({
  required String date,
  required String examDate,
  required String weekday,
  required String subject,
  String time = '09:00 AM – 11:00 AM',
  String room = 'Hall 1',
}) {
  return {
    'date': date,
    'exam_date': examDate,
    'weekday': weekday,
    'subject': subject,
    'time': time,
    'room': room,
    'marks': '50',
  };
}

Map<String, dynamic> _datesheetPayload() {
  return {
    'student': {
      'student_id': 11,
      'full_name': 'Ahmed Ali',
      'class_name': 'Class 5',
      'section_name': 'A',
      'branch_name': 'Main Campus',
    },
    'has_enrollment': true,
    'datesheets': [
      {
        'kind': 'exam',
        'id': 5,
        'kind_label': 'Exam',
        'title': 'December Papers',
        'exam_name': 'Final Term',
        'session_name': '2026-27',
        'period': '01 Dec 2026 — 05 Dec 2026',
        'last_paper_date': '2026-12-05',
        'item_count': 1,
        'can_download_pdf': true,
        'items': [
          _datesheetItem(
            date: '05 Dec 2026',
            examDate: '2026-12-05',
            weekday: 'Saturday',
            subject: 'History',
          ),
        ],
      },
      {
        'kind': 'exam',
        'id': 3,
        'kind_label': 'Exam',
        'title': 'Written Papers',
        'exam_name': 'Mid Term',
        'session_name': '2026-27',
        'period': '10 Nov 2026 — 12 Nov 2026',
        'last_paper_date': '2026-11-12',
        'item_count': 1,
        'can_download_pdf': true,
        'items': [
          _datesheetItem(
            date: '12 Nov 2026',
            examDate: '2026-11-12',
            weekday: 'Thursday',
            subject: 'Mathematics',
          ),
        ],
      },
      {
        'kind': 'exam',
        'id': 4,
        'kind_label': 'Exam',
        'title': 'Past Finals',
        'exam_name': 'Final Term',
        'last_paper_date': '2026-10-01',
        'item_count': 1,
        'can_download_pdf': true,
        'items': [
          _datesheetItem(
            date: '01 Oct 2026',
            examDate: '2026-10-01',
            weekday: 'Thursday',
            subject: 'English',
          ),
        ],
      },
      {
        'kind': 'phase',
        'id': 8,
        'kind_label': 'Phase test',
        'title': 'Phase 2 Papers',
        'exam_name': 'Phase 2',
        'last_paper_date': '2026-11-05',
        'item_count': 1,
        'can_download_pdf': true,
        'items': [
          _datesheetItem(
            date: '05 Nov 2026',
            examDate: '2026-11-05',
            weekday: 'Thursday',
            subject: 'Science',
            time: '45 min',
            room: 'Lab 2',
          ),
        ],
      },
      {
        'kind': 'phase',
        'id': 9,
        'kind_label': 'Phase test',
        'title': 'Old Phase Papers',
        'exam_name': 'Phase 1',
        'last_paper_date': '2026-10-20',
        'item_count': 1,
        'can_download_pdf': true,
        'items': [
          _datesheetItem(
            date: '20 Oct 2026',
            examDate: '2026-10-20',
            weekday: 'Tuesday',
            subject: 'Urdu',
          ),
        ],
      },
    ],
  };
}

Map<String, dynamic> _resultCard({
  required String kind,
  required int id,
  required String examName,
  required String sortDate,
  required double percentage,
  String grade = 'A',
  String position = '2',
}) {
  return {
    'kind': kind,
    'id': id,
    'kind_label': kind == 'phase' ? 'Phase test' : 'Exam',
    'exam_name': examName,
    'session_name': '2026-27',
    'start_date': sortDate,
    'end_date': sortDate,
    'sort_date': sortDate,
    'percentage': percentage,
    'grade': grade,
    'passed': true,
    'position': position,
    'subjects_count': 6,
    'can_download_pdf': true,
  };
}

Map<String, dynamic> _examResultDetailPayload() {
  return {
    'kind': 'exam',
    'id': 7,
    'kind_label': 'Exam',
    'exam_name': 'Mid Term',
    'session_name': '2026-27',
    'class_section': ' (Class 5 / A)',
    'student_name': 'Ahmed Ali',
    'roll_number': '12',
    'father_name': 'Ali Parent',
    'photo_url':
        'http://sls.localhost/tenancy/assets/branches/1/Students/ahmed.jpg',
    'class_name': 'Class 5',
    'section_name': 'A',
    'percentage': 88.5,
    'grade': 'A',
    'passed': true,
    'position': '2nd',
    'total_obtained': 177,
    'total_max': 200,
    'subjects_count': 2,
    'marked_count': 2,
    'uses_grading': true,
    'uses_passing': true,
    'test_headers': const [],
    'max_tests': 0,
    'can_download_pdf': true,
    'rows': [
      {
        'subject': 'Mathematics',
        'total_marks': 100,
        'marks_obtained': 90,
        'is_absent': false,
        'percentage': 90,
        'grade': 'A',
        'passed': true,
        'obtained_label': '90',
      },
      {
        'subject': 'English',
        'total_marks': 100,
        'marks_obtained': 87,
        'is_absent': false,
        'percentage': 87,
        'grade': 'A',
        'passed': true,
        'obtained_label': '87',
      },
    ],
    'subject_groups': const [],
  };
}

Map<String, dynamic> _phaseResultDetailPayload() {
  return {
    'kind': 'phase',
    'id': 11,
    'kind_label': 'Phase test',
    'exam_name': 'Phase 2',
    'session_name': '2026-27',
    'student_name': 'Ahmed Ali',
    'roll_number': '12',
    'father_name': 'Ali Parent',
    'photo_url':
        'http://sls.localhost/tenancy/assets/branches/1/Students/ahmed.jpg',
    'class_name': 'Class 5',
    'section_name': 'A',
    'percentage': 84.0,
    'grade': 'A',
    'passed': true,
    'position': '2nd',
    'subjects_count': 1,
    'tests_count': 2,
    'total_obtained': 84,
    'total_max': 100,
    'grade_remarks': 'Excellent',
    'marked_count': 2,
    'uses_grading': true,
    'uses_passing': true,
    'test_headers': ['Test 1', 'Test 2'],
    'test_totals': [
      {'obtained': 42, 'total': 50, 'score_label': '42 / 50'},
      {'obtained': 42, 'total': 50, 'score_label': '42 / 50'},
    ],
    'max_tests': 2,
    'can_download_pdf': true,
    'rows': const [],
    'subject_groups': [
      {
        'subject': 'Science',
        'average': 84,
        'grade': 'A',
        'passed': true,
        'tests': [
          {
            'test_name': 'Test 1',
            'total_marks': 50,
            'marks_obtained': 42,
            'is_absent': false,
            'score_label': '42 / 50',
          },
          {
            'test_name': 'Test 2',
            'total_marks': 50,
            'marks_obtained': 42,
            'is_absent': false,
            'score_label': '42 / 50',
          },
        ],
      },
    ],
  };
}

Map<String, dynamic> _resultsPayload() {
  return {
    'student': {
      'student_id': 11,
      'full_name': 'Ahmed Ali',
      'class_name': 'Class 5',
      'section_name': 'A',
      'branch_name': 'Main Campus',
    },
    'has_enrollment': true,
    'results': [
      _resultCard(
        kind: 'exam',
        id: 7,
        examName: 'Mid Term',
        sortDate: '2026-10-10',
        percentage: 88.5,
      ),
      _resultCard(
        kind: 'exam',
        id: 12,
        examName: 'Final Term',
        sortDate: '2026-12-05',
        percentage: 91.0,
        position: '1',
      ),
      _resultCard(
        kind: 'phase',
        id: 8,
        examName: 'Phase 1',
        sortDate: '2026-09-15',
        percentage: 80.0,
      ),
      _resultCard(
        kind: 'phase',
        id: 11,
        examName: 'Phase 2',
        sortDate: '2026-11-05',
        percentage: 84.0,
      ),
    ],
  };
}

class _RecordingPdfOpener implements ParentPdfOpener {
  DownloadedFile? last;

  @override
  Future<void> open(DownloadedFile file) async {
    last = file;
  }
}

class _FakeExamDocumentService extends ParentExamDocumentService {
  _FakeExamDocumentService({
    ParentDatesheetData? datesheets,
    ParentResultCardData? results,
  })  : datesheets = datesheets ?? ParentDatesheetData.fromJson(_datesheetPayload()),
        results = results ?? ParentResultCardData.fromJson(_resultsPayload());

  final ParentDatesheetData datesheets;
  final ParentResultCardData results;
  var datesheetDownloads = 0;
  var resultDownloads = 0;
  var resultShows = 0;
  final downloadedResultIds = <int>[];
  final shownResultIds = <int>[];

  @override
  Future<ParentDatesheetData> fetchDatesheets(AuthSession session) async {
    return datesheets;
  }

  @override
  Future<DownloadedFile> downloadDatesheet(
    AuthSession session, {
    required String kind,
    required int datesheetId,
  }) async {
    datesheetDownloads += 1;
    return DownloadedFile(
      bytes: Uint8List.fromList('%PDF-1.4'.codeUnits),
      filename: 'datesheet.pdf',
    );
  }

  @override
  Future<ParentResultCardData> fetchResults(AuthSession session) async {
    return results;
  }

  @override
  Future<ParentResultDetail> fetchResultCard(
    AuthSession session, {
    required String kind,
    required int examId,
  }) async {
    resultShows += 1;
    shownResultIds.add(examId);
    final payload =
        kind == 'phase' ? _phaseResultDetailPayload() : _examResultDetailPayload();
    return ParentResultDetail.fromJson({
      ...payload,
      'id': examId,
      'kind': kind,
    });
  }

  @override
  Future<DownloadedFile> downloadResultCard(
    AuthSession session, {
    required String kind,
    required int examId,
  }) async {
    resultDownloads += 1;
    downloadedResultIds.add(examId);
    return DownloadedFile(
      bytes: Uint8List.fromList('%PDF-1.4'.codeUnits),
      filename: 'result-card.pdf',
    );
  }
}

void main() {
  test('parses parent datesheets and result cards', () {
    final sheets = ParentDatesheetData.fromJson(_datesheetPayload());
    expect(sheets.studentName, 'Ahmed Ali');
    expect(sheets.datesheets.first.displayTitle, 'December Papers');
    expect(sheets.datesheets.first.canDownloadPdf, isTrue);
    expect(
      sheets.datesheets.firstWhere((sheet) => sheet.id == 3).items.single.subject,
      'Mathematics',
    );
    expect(
      sheets.datesheets.firstWhere((sheet) => sheet.id == 3).items.single.timeRoomLabel,
      '09:00 AM – 11:00 AM\nRoom Hall 1',
    );

    final now = _datesheetNow();
    expect(
      sheets.visibleSheets(phase: false, now: now).map((sheet) => sheet.title),
      ['December Papers', 'Written Papers'],
    );
    expect(
      sheets.visibleSheets(phase: true, now: now).map((sheet) => sheet.title),
      ['Phase 2 Papers'],
    );

    final results = ParentResultCardData.fromJson(_resultsPayload());
    expect(
      results.visibleResults(phase: false).map((card) => card.examName),
      ['Final Term', 'Mid Term'],
    );
    expect(
      results.visibleResults(phase: true).map((card) => card.examName),
      ['Phase 2', 'Phase 1'],
    );
    expect(results.results.firstWhere((card) => card.id == 7).percentageLabel, '88.5%');
    expect(results.results.firstWhere((card) => card.id == 7).resultLabel, 'Pass');
    expect(results.results.firstWhere((card) => card.id == 7).canDownloadPdf, isTrue);

    final examCard = ParentResultDetail.fromJson(_examResultDetailPayload());
    expect(examCard.displayTitle, 'Mid Term');
    expect(examCard.isPhase, isFalse);
    expect(
      examCard.photoUrl,
      'http://sls.localhost/tenancy/assets/branches/1/Students/ahmed.jpg',
    );
    expect(examCard.rows.map((row) => row.subject), ['Mathematics', 'English']);
    expect(examCard.rows.first.obtainedDisplay, '90');

    final phaseCard = ParentResultDetail.fromJson(_phaseResultDetailPayload());
    expect(phaseCard.isPhase, isTrue);
    expect(phaseCard.testHeaders, ['Test 1', 'Test 2']);
    expect(phaseCard.subjectGroups.single.subject, 'Science');
    expect(phaseCard.subjectGroups.single.tests.first.displayScore, '42 / 50');
    expect(phaseCard.testsCount, 2);
    expect(phaseCard.phaseTotalMarksLabel, '84 / 100');
    expect(phaseCard.testTotalLabel(0), '42 / 50');
    expect(phaseCard.gradeRemarksLabel, 'Excellent');
  });

  test('fetches and downloads datesheet and result card PDFs', () async {
    http.Request? captured;
    final client = MockClient((request) async {
      captured = request;
      if (request.url.path.endsWith('/pdf')) {
        return http.Response.bytes(
          Uint8List.fromList('%PDF-1.4 exam'.codeUnits),
          200,
          headers: {
            'content-type': 'application/pdf',
            'content-disposition': 'attachment; filename="document.pdf"',
          },
        );
      }
      final payload = request.url.path.contains('datesheet')
          ? _datesheetPayload()
          : request.url.path.endsWith('/results/show')
              ? _examResultDetailPayload()
              : _resultsPayload();
      return http.Response(
        jsonEncode(_apiEnvelope(payload)),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    final service = ParentExamDocumentService(
      client: ApiClient(httpClient: client),
    );

    final sheets = await service.fetchDatesheets(_parentSession());
    expect(captured!.url.path, '/api/mobile/parents/students/datesheet');
    expect(sheets.datesheets.map((sheet) => sheet.title).first, 'December Papers');

    final datesheetPdf = await service.downloadDatesheet(
      _parentSession(),
      kind: 'exam',
      datesheetId: 3,
    );
    expect(captured!.url.path, '/api/mobile/parents/students/datesheet/pdf');
    expect(captured!.url.queryParameters['kind'], 'exam');
    expect(captured!.url.queryParameters['datesheet_id'], '3');
    expect(datesheetPdf.filename, 'document.pdf');

    final results = await service.fetchResults(_parentSession());
    expect(captured!.url.path, '/api/mobile/parents/students/results');
    expect(results.results.firstWhere((card) => card.id == 7).examName, 'Mid Term');

    final resultPdf = await service.downloadResultCard(
      _parentSession(),
      kind: 'exam',
      examId: 7,
    );
    expect(captured!.url.path, '/api/mobile/parents/students/results/pdf');
    expect(captured!.url.queryParameters['exam_id'], '7');
    expect(resultPdf.bytes.take(4).toList(), '%PDF'.codeUnits);

    final detail = await service.fetchResultCard(
      _parentSession(),
      kind: 'exam',
      examId: 7,
    );
    expect(captured!.url.path, '/api/mobile/parents/students/results/show');
    expect(captured!.url.queryParameters['kind'], 'exam');
    expect(captured!.url.queryParameters['exam_id'], '7');
    expect(detail.rows.first.subject, 'Mathematics');
    expect(
      detail.photoUrl,
      'http://sls.localhost/tenancy/assets/branches/1/Students/ahmed.jpg',
    );
  });

  testWidgets('shows datesheets and downloads PDF', (tester) async {
    final fake = _FakeExamDocumentService();
    final opener = _RecordingPdfOpener();

    await tester.pumpWidget(
      MaterialApp(
        home: ParentDatesheetView(
          session: _parentSession(),
          service: fake,
          pdfOpener: opener,
          now: _datesheetNow(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.datesheet), findsOneWidget);
    expect(find.text(AppStrings.phaseTests), findsOneWidget);
    expect(find.text(AppStrings.exams), findsOneWidget);
    expect(find.text('Phase 2 Papers'), findsOneWidget);
    expect(find.text('Science'), findsOneWidget);
    expect(find.text('45 min\nRoom Lab 2'), findsOneWidget);
    expect(find.text('Old Phase Papers'), findsNothing);
    expect(find.text('Written Papers'), findsNothing);

    await tester.tap(find.text(AppStrings.exams));
    await tester.pumpAndSettle();

    expect(find.text('December Papers'), findsOneWidget);
    expect(find.text('Written Papers'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Mathematics'), findsOneWidget);
    expect(find.text(AppStrings.datesheetColDate), findsWidgets);
    expect(find.text(AppStrings.datesheetColSubject), findsWidgets);
    expect(find.text(AppStrings.datesheetColTimeRoom), findsWidgets);
    expect(find.text('Past Finals'), findsNothing);
    expect(find.text(AppStrings.downloadPdf), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('download-datesheet-exam-3')));
    await tester.pumpAndSettle();

    expect(fake.datesheetDownloads, 1);
    expect(opener.last?.filename, 'datesheet.pdf');
  });

  testWidgets('shows result cards and downloads PDF', (tester) async {
    final fake = _FakeExamDocumentService();
    final opener = _RecordingPdfOpener();

    await tester.pumpWidget(
      MaterialApp(
        home: ParentResultsView(
          session: _parentSession(),
          service: fake,
          pdfOpener: opener,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.results), findsOneWidget);
    expect(find.text(AppStrings.phaseTests), findsOneWidget);
    expect(find.text(AppStrings.exams), findsOneWidget);
    expect(find.text('Phase 2'), findsOneWidget);
    expect(find.text('Phase 1'), findsOneWidget);
    expect(find.text('Final Term'), findsNothing);
    expect(find.text('Mid Term'), findsNothing);

    await tester.tap(find.text(AppStrings.exams));
    await tester.pumpAndSettle();

    expect(find.text('Final Term'), findsOneWidget);
    expect(find.text('Mid Term'), findsOneWidget);
    expect(find.textContaining('88.5%'), findsOneWidget);
    expect(find.textContaining('Pass'), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('download-result-exam-7')));
    await tester.pumpAndSettle();

    expect(fake.resultDownloads, 1);
    expect(fake.downloadedResultIds, [7]);
    expect(opener.last?.filename, 'result-card.pdf');

    await tester.tap(find.byKey(const ValueKey('open-result-exam-7')));
    await tester.pumpAndSettle();

    expect(find.byType(ParentResultCardView), findsOneWidget);
    expect(find.text('RESULT CARD (Class 5 / A)'), findsOneWidget);
    expect(find.text('Mathematics'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.textContaining('Ahmed Ali'), findsOneWidget);
    expect(find.byKey(const Key('result-student-photo')), findsOneWidget);
    expect(fake.resultShows, 1);
    expect(fake.shownResultIds, [7]);
  });

  testWidgets('opens phase result card in landscape', (tester) async {
    final fake = _FakeExamDocumentService();

    await tester.pumpWidget(
      MaterialApp(
        home: ParentResultsView(
          session: _parentSession(),
          service: fake,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('open-result-phase-11')));
    await tester.pumpAndSettle();

    expect(find.byType(ParentResultCardView), findsOneWidget);
    expect(find.byKey(const Key('result-student-photo')), findsOneWidget);
    expect(find.text('Science'), findsOneWidget);
    expect(find.text('TEST 1'), findsOneWidget);
    expect(find.text('42 / 50'), findsWidgets);
    expect(find.text('TESTS'), findsOneWidget);
    expect(find.text('TOTAL MARKS'), findsOneWidget);
    expect(find.text('84 / 100'), findsOneWidget);
    expect(find.text('Total'), findsOneWidget);
    expect(find.text('Excellent'), findsOneWidget);
    expect(fake.shownResultIds, [11]);
  });
}
