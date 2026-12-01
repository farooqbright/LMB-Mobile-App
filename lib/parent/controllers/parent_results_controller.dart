import 'package:flutter/foundation.dart';

import '../../core/network/api_exception.dart';
import '../../core/network/downloaded_file.dart';
import '../../models/auth_session.dart';
import '../models/parent_exam_documents.dart';
import '../services/parent_exam_document_service.dart';

class ParentResultsController extends ChangeNotifier {
  ParentResultsController({
    required this.session,
    ParentExamDocumentService? service,
  }) : _service = service ?? ParentExamDocumentService();

  final AuthSession session;
  final ParentExamDocumentService _service;

  bool loading = true;
  String? errorMessage;
  ParentResultCardData? data;

  Future<void> load({bool refresh = false}) async {
    if (!refresh) {
      loading = true;
      errorMessage = null;
      notifyListeners();
    }

    try {
      data = await _service.fetchResults(session);
      errorMessage = null;
    } on ApiException catch (error) {
      if (data == null) errorMessage = error.message;
    } catch (_) {
      if (data == null) {
        errorMessage = 'Unable to load result cards. Please try again.';
      }
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  List<ParentResultCard> visibleResults({required bool phase}) {
    return data?.visibleResults(phase: phase) ?? const [];
  }

  Future<DownloadedFile> downloadPdf(ParentResultCard card) {
    return _service.downloadResultCard(
      session,
      kind: card.kind,
      examId: card.id,
    );
  }
}
