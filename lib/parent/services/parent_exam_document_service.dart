import '../../core/constants/api_endpoints.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/downloaded_file.dart';
import '../../models/auth_session.dart';
import '../models/parent_exam_documents.dart';

class ParentExamDocumentService {
  ParentExamDocumentService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Map<String, String> _baseQuery(AuthSession session, {String missingStudent = 'Select a student first.'}) {
    final domain = session.school?.domain?.trim() ?? '';
    if (domain.isEmpty) {
      throw const ApiException('School domain is missing. Please sign in again.');
    }

    final studentId = session.selectedStudentId;
    if (studentId == null) {
      throw ApiException(missingStudent);
    }

    return {
      'domain': domain,
      'student_id': '$studentId',
    };
  }

  Future<ParentDatesheetData> fetchDatesheets(AuthSession session) async {
    final json = await _client.get(
      ApiEndpoints.parentStudentDatesheet,
      token: session.token,
      query: _baseQuery(
        session,
        missingStudent: 'Select a student to view datesheets.',
      ),
    );
    return ParentDatesheetData.fromJson(_dataMap(json, 'Unexpected datesheet response.'));
  }

  Future<DownloadedFile> downloadDatesheet(
    AuthSession session, {
    required String kind,
    required int datesheetId,
  }) {
    return _client.download(
      ApiEndpoints.parentStudentDatesheetPdf,
      token: session.token,
      query: {
        ..._baseQuery(session, missingStudent: 'Select a student to download the datesheet.'),
        'kind': kind,
        'datesheet_id': '$datesheetId',
      },
      fallbackFilename: 'datesheet.pdf',
    );
  }

  Future<ParentResultCardData> fetchResults(AuthSession session) async {
    final json = await _client.get(
      ApiEndpoints.parentStudentResults,
      token: session.token,
      query: _baseQuery(
        session,
        missingStudent: 'Select a student to view result cards.',
      ),
    );
    return ParentResultCardData.fromJson(_dataMap(json, 'Unexpected result card response.'));
  }

  Future<ParentResultDetail> fetchResultCard(
    AuthSession session, {
    required String kind,
    required int examId,
  }) async {
    final json = await _client.get(
      ApiEndpoints.parentStudentResultsShow,
      token: session.token,
      query: {
        ..._baseQuery(
          session,
          missingStudent: 'Select a student to view the result card.',
        ),
        'kind': kind,
        'exam_id': '$examId',
      },
    );
    return ParentResultDetail.fromJson(
      _dataMap(json, 'Unexpected result card response.'),
    );
  }

  Future<DownloadedFile> downloadResultCard(
    AuthSession session, {
    required String kind,
    required int examId,
  }) {
    return _client.download(
      ApiEndpoints.parentStudentResultsPdf,
      token: session.token,
      query: {
        ..._baseQuery(session, missingStudent: 'Select a student to download the result card.'),
        'kind': kind,
        'exam_id': '$examId',
      },
      fallbackFilename: 'result-card.pdf',
    );
  }

  Map<String, dynamic> _dataMap(Map<String, dynamic> json, String error) {
    final data = json['data'];
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    throw ApiException(error);
  }
}
