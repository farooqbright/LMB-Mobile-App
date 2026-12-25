import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../models/auth_session.dart';
import '../../views/students/student_name_link.dart';
import '../../views/widgets/pull_to_refresh.dart';
import '../controllers/parent_results_controller.dart';
import '../models/parent_exam_documents.dart';
import '../services/parent_exam_document_service.dart';
import '../services/parent_pdf_opener.dart';
import '../widgets/parent_download_button.dart';
import 'parent_result_card_view.dart';

class ParentResultsView extends StatefulWidget {
  const ParentResultsView({
    super.key,
    required this.session,
    this.service,
    this.pdfOpener,
  });

  final AuthSession session;
  final ParentExamDocumentService? service;
  final ParentPdfOpener? pdfOpener;

  @override
  State<ParentResultsView> createState() => _ParentResultsViewState();
}

class _ParentResultsViewState extends State<ParentResultsView> {
  late final ParentResultsController _controller = ParentResultsController(
    session: widget.session,
    service: widget.service,
  );
  late final ParentPdfOpener _opener =
      widget.pdfOpener ?? const FileParentPdfOpener();
  String? _downloadingKey;

  @override
  void initState() {
    super.initState();
    _controller.load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _open(ParentResultCard card) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ParentResultCardView(
          session: widget.session,
          card: card,
          service: widget.service,
          pdfOpener: widget.pdfOpener,
        ),
      ),
    );
  }

  Future<void> _download(ParentResultCard card) async {
    await runParentPdfDownload(
      context: context,
      download: () => _controller.downloadPdf(card),
      opener: _opener,
      setBusy: (busy) {
        if (!mounted) return;
        setState(() => _downloadingKey = busy ? card.downloadKey : null);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text(AppStrings.results),
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Color(0xFFBFDBFE),
            indicatorColor: Colors.white,
            indicatorWeight: 3,
            tabs: [
              Tab(text: AppStrings.phaseTests),
              Tab(text: AppStrings.exams),
            ],
          ),
        ),
        body: ListenableBuilder(
          listenable: _controller,
          builder: (context, _) {
            if (_controller.loading && _controller.data == null) {
              return Center(
                child: CircularProgressIndicator(color: AppColors.navy),
              );
            }

            if (_controller.errorMessage != null && _controller.data == null) {
              return PullToRefresh(
                color: AppColors.navy,
                onRefresh: () => _controller.load(refresh: true),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 48, 20, 32),
                  children: [
                    Text(
                      _controller.errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: _controller.load,
                      child: const Text(AppStrings.retry),
                    ),
                  ],
                ),
              );
            }

            final data = _controller.data ?? const ParentResultCardData();
            final child = widget.session.selectedStudent;
            final studentName = (data.studentName ?? child?.title)?.trim();
            final classLabel = data.classLabel.isNotEmpty
                ? data.classLabel
                : (child?.classLabel ?? '');
            final branchName =
                (data.branchName ?? child?.branchName)?.trim() ?? '';

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: _StudentHeader(
                    name: (studentName == null || studentName.isEmpty)
                        ? AppStrings.results
                        : studentName,
                    classLabel: classLabel,
                    branchName: branchName,
                    onNameTap: studentName == null || studentName.isEmpty
                        ? null
                        : () => openStudentProfile(
                              context,
                              session: widget.session,
                              studentId: widget.session.selectedStudentId ?? 0,
                            ),
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _ResultsTabList(
                        cards: data.hasEnrollment
                            ? _controller.visibleResults(phase: true)
                            : const [],
                        emptyText: data.hasEnrollment
                            ? AppStrings.noPhaseResults
                            : AppStrings.noResultEnrollment,
                        downloadingKey: _downloadingKey,
                        onRefresh: () => _controller.load(refresh: true),
                        onOpen: _open,
                        onDownload: _download,
                      ),
                      _ResultsTabList(
                        cards: data.hasEnrollment
                            ? _controller.visibleResults(phase: false)
                            : const [],
                        emptyText: data.hasEnrollment
                            ? AppStrings.noExamResults
                            : AppStrings.noResultEnrollment,
                        downloadingKey: _downloadingKey,
                        onRefresh: () => _controller.load(refresh: true),
                        onOpen: _open,
                        onDownload: _download,
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ResultsTabList extends StatelessWidget {
  const _ResultsTabList({
    required this.cards,
    required this.emptyText,
    required this.downloadingKey,
    required this.onRefresh,
    required this.onOpen,
    required this.onDownload,
  });

  final List<ParentResultCard> cards;
  final String emptyText;
  final String? downloadingKey;
  final Future<void> Function() onRefresh;
  final ValueChanged<ParentResultCard> onOpen;
  final Future<void> Function(ParentResultCard card) onDownload;

  @override
  Widget build(BuildContext context) {
    return PullToRefresh(
      color: AppColors.navy,
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          if (cards.isEmpty)
            _MessageCard(text: emptyText)
          else
            for (final card in cards) ...[
              if (card != cards.first) const SizedBox(height: 12),
              _ResultCard(
                key: ValueKey('result-${card.downloadKey}'),
                card: card,
                downloading: downloadingKey == card.downloadKey,
                onOpen: () => onOpen(card),
                onDownload: () => onDownload(card),
              ),
            ],
        ],
      ),
    );
  }
}

class _StudentHeader extends StatelessWidget {
  const _StudentHeader({
    required this.name,
    required this.classLabel,
    required this.branchName,
    this.onNameTap,
  });

  final String name;
  final String classLabel;
  final String branchName;
  final VoidCallback? onNameTap;

  @override
  Widget build(BuildContext context) {
    final subtitle = [
      if (classLabel.isNotEmpty) classLabel,
      if (branchName.isNotEmpty) branchName,
    ].join(' · ');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: onNameTap,
            child: Text(
              name,
              style: TextStyle(
                color: onNameTap == null ? AppColors.text : AppColors.navy,
                fontWeight: FontWeight.w800,
                fontSize: 18,
                decoration: onNameTap == null ? null : TextDecoration.underline,
                decorationColor: AppColors.navy,
              ),
            ),
          ),
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                color: AppColors.muted,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    super.key,
    required this.card,
    required this.downloading,
    required this.onOpen,
    required this.onDownload,
  });

  final ParentResultCard card;
  final bool downloading;
  final VoidCallback onOpen;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        key: ValueKey('open-result-${card.downloadKey}'),
        onTap: onOpen,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          card.displayTitle,
                          style: const TextStyle(
                            color: AppColors.text,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                        if (card.metaLine.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            card.metaLine,
                            style: const TextStyle(
                              color: AppColors.muted,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (card.canDownloadPdf)
                    ParentDownloadButton(
                      key: ValueKey('download-result-${card.downloadKey}'),
                      onPressed: downloading ? null : onDownload,
                      busy: downloading,
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 16,
                runSpacing: 8,
                children: [
                  _Stat(label: 'Percentage', value: card.percentageLabel),
                  if ((card.grade ?? '').trim().isNotEmpty)
                    _Stat(label: 'Grade', value: card.grade!.trim()),
                  if (card.resultLabel != null)
                    _Stat(label: 'Result', value: card.resultLabel!),
                  if ((card.position ?? '').trim().isNotEmpty)
                    _Stat(label: 'Position', value: card.position!.trim()),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                AppStrings.tapToViewResult,
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: '$label: ',
        style: const TextStyle(
          color: AppColors.muted,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
        children: [
          TextSpan(
            text: value,
            style: const TextStyle(
              color: AppColors.text,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageCard extends StatelessWidget {
  const _MessageCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: AppColors.muted,
          fontWeight: FontWeight.w600,
          height: 1.4,
        ),
      ),
    );
  }
}
