import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../models/auth_session.dart';
import '../../views/students/student_name_link.dart';
import '../../views/widgets/pull_to_refresh.dart';
import '../controllers/parent_datesheet_controller.dart';
import '../models/parent_exam_documents.dart';
import '../services/parent_exam_document_service.dart';
import '../services/parent_pdf_opener.dart';
import '../widgets/parent_download_button.dart';

class ParentDatesheetView extends StatefulWidget {
  const ParentDatesheetView({
    super.key,
    required this.session,
    this.service,
    this.pdfOpener,
    this.now,
  });

  final AuthSession session;
  final ParentExamDocumentService? service;
  final ParentPdfOpener? pdfOpener;
  final DateTime? now;

  @override
  State<ParentDatesheetView> createState() => _ParentDatesheetViewState();
}

class _ParentDatesheetViewState extends State<ParentDatesheetView> {
  late final ParentDatesheetController _controller = ParentDatesheetController(
    session: widget.session,
    service: widget.service,
  );
  late final ParentPdfOpener _opener =
      widget.pdfOpener ?? const FileParentPdfOpener();
  String? _downloadingKey;

  DateTime get _now => widget.now ?? DateTime.now();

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

  Future<void> _download(ParentDatesheet sheet) async {
    await runParentPdfDownload(
      context: context,
      download: () => _controller.downloadPdf(sheet),
      opener: _opener,
      setBusy: (busy) {
        if (!mounted) return;
        setState(() => _downloadingKey = busy ? sheet.downloadKey : null);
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
          title: const Text(AppStrings.datesheet),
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

            final data = _controller.data ?? const ParentDatesheetData();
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
                        ? AppStrings.datesheet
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
                      _DatesheetTabList(
                        sheets: data.hasEnrollment
                            ? _controller.visibleSheets(
                                phase: true,
                                now: _now,
                              )
                            : const [],
                        emptyText: data.hasEnrollment
                            ? AppStrings.noUpcomingPhaseDatesheets
                            : AppStrings.noDatesheetEnrollment,
                        downloadingKey: _downloadingKey,
                        onRefresh: () => _controller.load(refresh: true),
                        onDownload: _download,
                      ),
                      _DatesheetTabList(
                        sheets: data.hasEnrollment
                            ? _controller.visibleSheets(
                                phase: false,
                                now: _now,
                              )
                            : const [],
                        emptyText: data.hasEnrollment
                            ? AppStrings.noUpcomingExamDatesheets
                            : AppStrings.noDatesheetEnrollment,
                        downloadingKey: _downloadingKey,
                        onRefresh: () => _controller.load(refresh: true),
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

class _DatesheetTabList extends StatelessWidget {
  const _DatesheetTabList({
    required this.sheets,
    required this.emptyText,
    required this.downloadingKey,
    required this.onRefresh,
    required this.onDownload,
  });

  final List<ParentDatesheet> sheets;
  final String emptyText;
  final String? downloadingKey;
  final Future<void> Function() onRefresh;
  final Future<void> Function(ParentDatesheet sheet) onDownload;

  @override
  Widget build(BuildContext context) {
    return PullToRefresh(
      color: AppColors.navy,
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          if (sheets.isEmpty)
            _MessageCard(text: emptyText)
          else
            for (final sheet in sheets) ...[
              if (sheet != sheets.first) const SizedBox(height: 12),
              _DatesheetCard(
                key: ValueKey('datesheet-${sheet.downloadKey}'),
                sheet: sheet,
                downloading: downloadingKey == sheet.downloadKey,
                onDownload: () => onDownload(sheet),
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

class _DatesheetCard extends StatelessWidget {
  const _DatesheetCard({
    super.key,
    required this.sheet,
    required this.downloading,
    required this.onDownload,
  });

  final ParentDatesheet sheet;
  final bool downloading;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sheet.displayTitle,
                        style: const TextStyle(
                          color: AppColors.text,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      if (sheet.metaLine.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          sheet.metaLine,
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (sheet.canDownloadPdf)
                  ParentDownloadButton(
                    key: ValueKey('download-datesheet-${sheet.kind}-${sheet.id}'),
                    onPressed: onDownload,
                    busy: downloading,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (sheet.items.isEmpty)
            const Padding(
              padding: EdgeInsets.fromLTRB(4, 0, 4, 4),
              child: Text(
                AppStrings.noDatesheetSubjects,
                style: TextStyle(
                  color: AppColors.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          else
            _DatesheetTable(items: sheet.items),
        ],
      ),
    );
  }
}

class _DatesheetTable extends StatelessWidget {
  const _DatesheetTable({required this.items});

  final List<ParentDatesheetItem> items;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Table(
        columnWidths: const {
          0: FlexColumnWidth(1.15),
          1: FlexColumnWidth(1.35),
          2: FlexColumnWidth(1.25),
        },
        border: TableBorder.all(color: AppColors.border, width: 1),
        defaultVerticalAlignment: TableCellVerticalAlignment.top,
        children: [
          TableRow(
            decoration: BoxDecoration(color: AppColors.highlightSoft),
            children: const [
              _TableHeader(AppStrings.datesheetColDate),
              _TableHeader(AppStrings.datesheetColSubject),
              _TableHeader(AppStrings.datesheetColTimeRoom),
            ],
          ),
          for (final item in items)
            TableRow(
              children: [
                _TableCell(
                  item.dateLabel,
                  caption: item.weekday,
                ),
                _TableCell(item.subject ?? 'Subject'),
                _TableCell(item.timeRoomLabel),
              ],
            ),
        ],
      ),
    );
  }
}

class _TableHeader extends StatelessWidget {
  const _TableHeader(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Text(
        label,
        style: TextStyle(
          color: AppColors.navy,
          fontWeight: FontWeight.w800,
          fontSize: 11,
        ),
      ),
    );
  }
}

class _TableCell extends StatelessWidget {
  const _TableCell(this.text, {this.caption});

  final String text;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final extra = caption?.trim();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text,
            style: const TextStyle(
              color: AppColors.text,
              fontWeight: FontWeight.w700,
              fontSize: 12.5,
              height: 1.35,
            ),
          ),
          if (extra != null && extra.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              extra,
              style: const TextStyle(
                color: AppColors.muted,
                fontWeight: FontWeight.w600,
                fontSize: 11,
              ),
            ),
          ],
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
