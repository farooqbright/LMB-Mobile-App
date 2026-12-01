import 'package:flutter/foundation.dart';

import '../../core/network/api_exception.dart';
import '../../core/network/downloaded_file.dart';
import '../../models/auth_session.dart';
import '../models/parent_exam_documents.dart';
import '../services/parent_exam_document_service.dart';

class ParentDatesheetController extends ChangeNotifier {
  ParentDatesheetController({
    required this.session,
    ParentExamDocumentService? service,
  }) : _service = service ?? ParentExamDocumentService();

  final AuthSession session;
  final ParentExamDocumentService _service;

  bool loading = true;
  String? errorMessage;
  ParentDatesheetData? data;

  Future<void> load({bool refresh = false}) async {
    if (!refresh) {
      loading = true;
      errorMessage = null;
      notifyListeners();
    }

    try {
      data = await _service.fetchDatesheets(session);
      errorMessage = null;
    } on ApiException catch (error) {
      if (data == null) errorMessage = error.message;
    } catch (_) {
      if (data == null) {
        errorMessage = 'Unable to load datesheets. Please try again.';
      }
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  List<ParentDatesheet> visibleSheets({
    required bool phase,
    required DateTime now,
  }) {
    return data?.visibleSheets(phase: phase, now: now) ?? const [];
  }

  Future<DownloadedFile> downloadPdf(ParentDatesheet sheet) {
    return _service.downloadDatesheet(
      session,
      kind: sheet.kind,
      datesheetId: sheet.id,
    );
  }
}
