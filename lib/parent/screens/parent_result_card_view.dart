import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/media_url.dart';
import '../../core/network/api_exception.dart';
import '../../models/auth_session.dart';
import '../models/parent_exam_documents.dart';
import '../services/parent_exam_document_service.dart';
import '../services/parent_pdf_opener.dart';
import '../widgets/parent_download_button.dart';
import '../../views/students/student_name_link.dart';

class ParentResultCardView extends StatefulWidget {
  const ParentResultCardView({
    super.key,
    required this.session,
    required this.card,
    this.service,
    this.pdfOpener,
    this.initialDetail,
    this.lockLandscape = true,
  });

  final AuthSession session;
  final ParentResultCard card;
  final ParentExamDocumentService? service;
  final ParentPdfOpener? pdfOpener;
  final ParentResultDetail? initialDetail;
  final bool lockLandscape;

  @override
  State<ParentResultCardView> createState() => _ParentResultCardViewState();
}

class _ParentResultCardViewState extends State<ParentResultCardView> {
  static const _landscape = [
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ];
  static const _unlocked = [
    DeviceOrientation.portraitUp,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ];

  late final ParentExamDocumentService _service =
      widget.service ?? ParentExamDocumentService();
  late final ParentPdfOpener _opener =
      widget.pdfOpener ?? const FileParentPdfOpener();

  bool _loading = true;
  bool _downloading = false;
  String? _errorMessage;
  ParentResultDetail? _detail;

  @override
  void initState() {
    super.initState();
    if (widget.lockLandscape) {
      SystemChrome.setPreferredOrientations(_landscape);
    }
    if (widget.initialDetail != null) {
      _detail = widget.initialDetail;
      _loading = false;
    } else {
      _load();
    }
  }

  @override
  void dispose() {
    if (widget.lockLandscape) {
      SystemChrome.setPreferredOrientations(_unlocked);
    }
    super.dispose();
  }

  Future<void> _load({bool refresh = false}) async {
    if (!refresh) {
      setState(() {
        _loading = true;
        _errorMessage = null;
      });
    }

    try {
      final detail = await _service.fetchResultCard(
        widget.session,
        kind: widget.card.kind,
        examId: widget.card.id,
      );
      if (!mounted) return;
      setState(() {
        _detail = detail;
        _errorMessage = null;
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        if (_detail == null) _errorMessage = error.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        if (_detail == null) {
          _errorMessage = 'Unable to load the result card. Please try again.';
        }
        _loading = false;
      });
    }
  }

  Future<void> _download() async {
    await runParentPdfDownload(
      context: context,
      download: () => _service.downloadResultCard(
        widget.session,
        kind: widget.card.kind,
        examId: widget.card.id,
      ),
      opener: _opener,
      setBusy: (busy) {
        if (!mounted) return;
        setState(() => _downloading = busy);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = _detail?.displayTitle ?? widget.card.displayTitle;
    return Scaffold(
      backgroundColor: const Color(0xFFE8EEF6),
      appBar: AppBar(
        title: Text(title),
        actions: [
          if (widget.card.canDownloadPdf)
            ParentDownloadButton(
              key: ValueKey('download-result-card-${widget.card.downloadKey}'),
              compact: true,
              busy: _downloading,
              onPressed: _downloading ? null : _download,
            ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading && _detail == null) {
      return Center(
        child: CircularProgressIndicator(color: AppColors.navy),
      );
    }

    if (_errorMessage != null && _detail == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: _load,
                child: const Text(AppStrings.retry),
              ),
            ],
          ),
        ),
      );
    }

    final detail = _detail;
    if (detail == null) {
      return const Center(
        child: Text(
          AppStrings.noResultSubjects,
          style: TextStyle(
            color: AppColors.muted,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight - 20),
              child: _ResultPaper(
                detail: detail,
                photoUrl: _resolvedPhotoUrl(detail),
                onNameTap: () => openStudentProfile(
                  context,
                  session: widget.session,
                  studentId: widget.session.selectedStudentId ?? 0,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  String? _resolvedPhotoUrl(ParentResultDetail detail) {
    return MediaUrl.resolve(
          detail.photoUrl,
          schoolDomain: widget.session.school?.domain,
        ) ??
        widget.session.selectedStudentPhotoUrl;
  }
}

class _ResultPaper extends StatelessWidget {
  const _ResultPaper({required this.detail, this.photoUrl, this.onNameTap});

  final ParentResultDetail detail;
  final String? photoUrl;
  final VoidCallback? onNameTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFCBD5E1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            detail.bannerTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF0F2744),
              fontWeight: FontWeight.w800,
              fontSize: 15,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 4),
          Container(height: 1.5, color: const Color(0xFF1E3A5F)),
          if (detail.subtitle.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              detail.subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.muted,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _MetaRow(detail: detail, onNameTap: onNameTap)),
              const SizedBox(width: 12),
              _ResultStudentPhoto(
                name: detail.studentName ?? '',
                photoUrl: photoUrl,
              ),
            ],
          ),
          const SizedBox(height: 10),
          _StatsRow(detail: detail),
          const SizedBox(height: 12),
          _MarksTable(detail: detail),
          if (detail.isPhase && detail.usesGrading) ...[
            const SizedBox(height: 10),
            _GradeRemarks(value: detail.gradeRemarksLabel),
          ],
          const SizedBox(height: 22),
          const _Signatures(),
        ],
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.detail, this.onNameTap});

  final ParentResultDetail detail;
  final VoidCallback? onNameTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _MetaItem(
                label: AppStrings.resultStudent,
                value: (detail.studentName ?? '').trim().isEmpty
                    ? '—'
                    : detail.studentName!.trim(),
                onTap: (detail.studentName ?? '').trim().isEmpty ? null : onNameTap,
              ),
            ),
            Expanded(
              child: _MetaItem(
                label: AppStrings.resultRoll,
                value: (detail.rollNumber ?? '').trim().isEmpty
                    ? '—'
                    : detail.rollNumber!.trim(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              child: _MetaItem(
                label: AppStrings.resultClass,
                value: detail.classLabel.isEmpty ? '—' : detail.classLabel,
              ),
            ),
            Expanded(
              child: _MetaItem(
                label: AppStrings.resultFather,
                value: (detail.fatherName ?? '').trim().isEmpty
                    ? '—'
                    : detail.fatherName!.trim(),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ResultStudentPhoto extends StatelessWidget {
  const _ResultStudentPhoto({required this.name, this.photoUrl});

  final String name;
  final String? photoUrl;

  static const _width = 72.0;
  static const _height = 86.0;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('result-student-photo'),
      width: _width,
      height: _height,
      decoration: BoxDecoration(
        color: const Color(0xFFEEF2FF),
        border: Border.all(color: const Color(0xFFCBD5E1)),
      ),
      clipBehavior: Clip.antiAlias,
      child: photoUrl == null || photoUrl!.trim().isEmpty
          ? _initials()
          : Image.network(
              photoUrl!,
              fit: BoxFit.cover,
              width: _width,
              height: _height,
              alignment: Alignment.center,
              filterQuality: FilterQuality.medium,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => _initials(),
            ),
    );
  }

  Widget _initials() {
    final trimmed = name.trim();
    final letter = trimmed.isEmpty ? 'S' : trimmed.substring(0, 1).toUpperCase();
    return Center(
      child: Text(
        letter,
        style: const TextStyle(
          color: Color(0xFF4338CA),
          fontWeight: FontWeight.w800,
          fontSize: 28,
        ),
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({required this.label, required this.value, this.onTap});

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Text.rich(
      TextSpan(
        text: '$label  ',
        style: const TextStyle(
          color: AppColors.muted,
          fontWeight: FontWeight.w800,
          fontSize: 11,
        ),
        children: [
          TextSpan(
            text: value,
            style: TextStyle(
              color: onTap == null ? AppColors.text : AppColors.navy,
              fontWeight: FontWeight.w700,
              decoration: onTap == null ? null : TextDecoration.underline,
              decorationColor: AppColors.navy,
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return text;
    return InkWell(onTap: onTap, child: text);
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.detail});

  final ParentResultDetail detail;

  @override
  Widget build(BuildContext context) {
    final items = <_StatBox>[
      if (detail.isPhase) ...[
        _StatBox(
          label: AppStrings.resultSubjects,
          value: '${detail.subjectsCount}',
        ),
        _StatBox(
          label: AppStrings.resultTests,
          value: '${detail.testsCount}',
        ),
      ] else ...[
        _StatBox(
          label: AppStrings.resultObtained,
          value: detail.obtainedStatLabel,
        ),
        _StatBox(
          label: AppStrings.resultTotal,
          value: detail.totalStatLabel,
        ),
      ],
      if (detail.usesGrading)
        _StatBox(
          label: AppStrings.resultGrade,
          value: (detail.grade ?? '').trim().isEmpty
              ? '—'
              : detail.grade!.trim(),
        ),
      if (detail.usesPassing)
        _StatBox(
          label: AppStrings.resultResult,
          value: detail.resultLabel,
        ),
      if (detail.isPhase)
        _StatBox(
          label: AppStrings.resultTotalMarks,
          value: detail.phaseTotalMarksLabel,
        ),
      _StatBox(
        label: detail.isPhase
            ? AppStrings.resultTotalPercentage
            : AppStrings.resultPercentage,
        value: detail.percentageLabel,
      ),
      if (!detail.isPhase)
        _StatBox(
          label: AppStrings.resultPosition,
          value: (detail.position ?? '').trim().isEmpty
              ? '—'
              : detail.position!.trim(),
        ),
    ];

    return Row(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(child: items[i]),
        ],
      ],
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFCBD5E1)),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        children: [
          Text(
            label.toUpperCase(),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.muted,
              fontWeight: FontWeight.w800,
              fontSize: 8.5,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.text,
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

class _MarksTable extends StatelessWidget {
  const _MarksTable({required this.detail});

  final ParentResultDetail detail;

  @override
  Widget build(BuildContext context) {
    final headers = detail.isPhase
        ? _phaseHeaders()
        : _examHeaders();
    final rows = detail.isPhase ? _phaseRows() : _examRows();
    if (rows.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Text(
          AppStrings.noResultSubjects,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.muted,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final minWidth = detail.isPhase
            ? 72.0 + 140 + (detail.maxTests.clamp(1, 8) * 88) + 140
            : 560.0;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: constraints.maxWidth > minWidth
                  ? constraints.maxWidth
                  : minWidth,
            ),
            child: Table(
              columnWidths: {
                0: const FixedColumnWidth(36),
                1: const FlexColumnWidth(1.6),
                for (var i = 2; i < headers.length; i++)
                  i: const FlexColumnWidth(1),
              },
              border: TableBorder.all(color: const Color(0xFF94A3B8), width: 1),
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              children: [
                TableRow(
                  decoration: const BoxDecoration(color: Color(0xFFE8EEF6)),
                  children: [
                    for (final header in headers) _HeaderCell(header),
                  ],
                ),
                for (var r = 0; r < rows.length; r++)
                  TableRow(
                    decoration: detail.isPhase &&
                            r < detail.subjectGroups.length &&
                            detail.subjectGroups[r].passed == false
                        ? const BoxDecoration(color: Color(0xFFFEF2F2))
                        : null,
                    children: [
                      for (var i = 0; i < rows[r].length; i++)
                        _BodyCell(rows[r][i], numeric: i != 1),
                    ],
                  ),
                if (detail.isPhase)
                  TableRow(
                    decoration: const BoxDecoration(color: Color(0xFFF8FAFF)),
                    children: [
                      for (var i = 0; i < _phaseFooter().length; i++)
                        _BodyCell(
                          _phaseFooter()[i],
                          numeric: i != 1,
                          bold: true,
                        ),
                    ],
                  )
                else
                  TableRow(
                    decoration: const BoxDecoration(color: Color(0xFFF8FAFF)),
                    children: _footerCells(_examFooter(), headers.length),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<String> _examHeaders() {
    return [
      '#',
      AppStrings.resultColSubject,
      AppStrings.resultColTotal,
      AppStrings.resultColObtained,
      AppStrings.resultColPercent,
      if (detail.usesGrading) AppStrings.resultColGrade,
      if (detail.usesPassing) AppStrings.resultColRemarks,
    ];
  }

  List<String> _phaseHeaders() {
    final tests = List<String>.generate(
      detail.maxTests,
      (index) => index < detail.testHeaders.length
          ? detail.testHeaders[index]
          : 'Test ${index + 1}',
    );
    return [
      '#',
      AppStrings.resultColSubject,
      ...tests,
      AppStrings.resultColPercent,
      AppStrings.resultColRemarks,
    ];
  }

  List<List<String>> _examRows() {
    return [
      for (var i = 0; i < detail.rows.length; i++)
        [
          '${i + 1}',
          detail.rows[i].subjectLabel,
          detail.rows[i].totalLabel,
          detail.rows[i].obtainedDisplay,
          detail.rows[i].percentageLabel,
          if (detail.usesGrading)
            (detail.rows[i].grade ?? '').trim().isEmpty
                ? '—'
                : detail.rows[i].grade!.trim(),
          if (detail.usesPassing) detail.rows[i].resultLabel,
        ],
    ];
  }

  List<List<String>> _phaseRows() {
    return [
      for (var i = 0; i < detail.subjectGroups.length; i++)
        [
          '${i + 1}',
          detail.subjectGroups[i].subjectLabel,
          for (var t = 0; t < detail.maxTests; t++)
            t < detail.subjectGroups[i].tests.length
                ? detail.subjectGroups[i].tests[t].displayScore
                : '—',
          detail.subjectGroups[i].averageLabel,
          detail.subjectGroups[i].remark(
            usesGrading: detail.usesGrading,
            usesPassing: detail.usesPassing,
          ),
        ],
    ];
  }

  List<String> _examFooter() {
    return [
      AppStrings.resultTotal,
      '',
      detail.totalStatLabel,
      detail.obtainedStatLabel,
      detail.percentageLabel,
      if (detail.usesGrading)
        (detail.grade ?? '').trim().isEmpty ? '—' : detail.grade!.trim(),
      if (detail.usesPassing) detail.resultLabel,
    ];
  }

  List<String> _phaseFooter() {
    return [
      '',
      AppStrings.resultTotal,
      for (var i = 0; i < detail.maxTests; i++) detail.testTotalLabel(i),
      detail.percentageLabel.replaceAll('%', ''),
      detail.usesGrading
          ? ((detail.grade ?? '').trim().isEmpty ? '—' : detail.grade!.trim())
          : (detail.usesPassing ? detail.resultLabel : '—'),
    ];
  }

  List<Widget> _footerCells(List<String> values, int count) {
    final cells = <Widget>[
      _BodyCell(
        values.first,
        numeric: false,
        bold: true,
      ),
      const SizedBox.shrink(),
    ];
    for (var i = 2; i < count; i++) {
      cells.add(
        _BodyCell(
          i < values.length && values[i].isNotEmpty ? values[i] : '—',
          numeric: true,
          bold: true,
        ),
      );
    }
    return cells;
  }
}

class _HeaderCell extends StatelessWidget {
  const _HeaderCell(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
      child: Text(
        label.toUpperCase(),
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Color(0xFF0F2744),
          fontWeight: FontWeight.w800,
          fontSize: 10,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

class _BodyCell extends StatelessWidget {
  const _BodyCell(
    this.text, {
    this.numeric = false,
    this.bold = false,
  });

  final String text;
  final bool numeric;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
      child: Text(
        text,
        textAlign: numeric ? TextAlign.center : TextAlign.left,
        style: TextStyle(
          color: AppColors.text,
          fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _GradeRemarks extends StatelessWidget {
  const _GradeRemarks({required this.value});

  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFF94A3B8)),
      ),
      child: Row(
        children: [
          Container(
            width: 92,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            color: const Color(0xFFE8EEF6),
            child: const Text(
              AppStrings.resultRemarks,
              style: TextStyle(
                color: Color(0xFF0F2744),
                fontWeight: FontWeight.w800,
                fontSize: 11,
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Text(
                value,
                style: const TextStyle(
                  color: AppColors.text,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Signatures extends StatelessWidget {
  const _Signatures();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(child: _SignLine(AppStrings.classTeacherSign)),
        Expanded(child: _SignLine(AppStrings.examControllerSign)),
        Expanded(child: _SignLine(AppStrings.principalSign)),
      ],
    );
  }
}

class _SignLine extends StatelessWidget {
  const _SignLine(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: [
          Container(height: 1, color: const Color(0xFF94A3B8)),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.muted,
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
