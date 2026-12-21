import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/network/api_exception.dart';
import '../../models/auth_session.dart';
import '../../models/teacher_special_task.dart';
import '../../services/teacher_special_task_service.dart';
import '../widgets/pull_to_refresh.dart';
import 'special_task_style.dart';

class TeacherSpecialTaskDetailView extends StatefulWidget {
  const TeacherSpecialTaskDetailView({
    super.key,
    required this.session,
    required this.taskId,
    required this.service,
  });

  final AuthSession session;
  final int taskId;
  final TeacherSpecialTaskService service;

  @override
  State<TeacherSpecialTaskDetailView> createState() =>
      _TeacherSpecialTaskDetailViewState();
}

class _TeacherSpecialTaskDetailViewState extends State<TeacherSpecialTaskDetailView> {
  final _commentController = TextEditingController();
  final _noteController = TextEditingController();
  TeacherSpecialTask? _task;
  bool _loading = true;
  bool _saving = false;
  bool _changed = false;
  String? _error;
  String _status = 'pending';

  static const _statusChoices = [
    ('pending', 'Pending', Icons.schedule_rounded),
    ('in_progress', 'In progress', Icons.timelapse_rounded),
    ('completed', 'Completed', Icons.check_circle_outline_rounded),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _commentController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = _task == null;
      _error = null;
    });
    try {
      final task = await widget.service.show(widget.session, widget.taskId);
      if (!mounted) return;
      setState(() {
        _task = task;
        _status = task.status;
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to load this task.';
        _loading = false;
      });
    }
  }

  Future<void> _saveStatus() async {
    setState(() => _saving = true);
    try {
      final task = await widget.service.updateStatus(
        widget.session,
        taskId: widget.taskId,
        status: _status,
        note: _noteController.text,
      );
      if (!mounted) return;
      setState(() {
        _task = task;
        _changed = true;
        _saving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Status updated')),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  Future<void> _postComment() async {
    final body = _commentController.text.trim();
    if (body.isEmpty) return;
    setState(() => _saving = true);
    try {
      final task = await widget.service.comment(
        widget.session,
        taskId: widget.taskId,
        body: body,
      );
      if (!mounted) return;
      _commentController.clear();
      setState(() {
        _task = task;
        _changed = true;
        _saving = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final task = _task;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        Navigator.of(context).pop(_changed);
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: const Text(AppStrings.specialTasks)),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? PullToRefresh(
                    onRefresh: _load,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(28, 72, 28, 24),
                      children: [
                        const Icon(Icons.wifi_off_rounded, size: 42, color: AppColors.muted),
                        const SizedBox(height: 14),
                        Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.text, height: 1.4),
                        ),
                      ],
                    ),
                  )
                : task == null
                    ? const SizedBox.shrink()
                    : Column(
                        children: [
                          Expanded(
                            child: PullToRefresh(
                              onRefresh: _load,
                              child: ListView(
                                physics: const AlwaysScrollableScrollPhysics(),
                                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                                children: [
                                  _Header(task: task),
                                  if ((task.description ?? '').trim().isNotEmpty) ...[
                                    const SizedBox(height: 12),
                                    SpecialTaskCard(
                                      child: Text(
                                        task.description!.trim(),
                                        style: const TextStyle(
                                          color: AppColors.text,
                                          fontSize: 15,
                                          height: 1.45,
                                        ),
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 12),
                                  _DetailsCard(task: task),
                                  if (task.canUpdateStatus) ...[
                                    const SizedBox(height: 12),
                                    _StatusEditor(
                                      status: _status,
                                      saving: _saving,
                                      noteController: _noteController,
                                      onStatus: (value) => setState(() => _status = value),
                                      onSave: _saveStatus,
                                    ),
                                  ],
                                  const SizedBox(height: 18),
                                  Row(
                                    children: [
                                      const Text(
                                        AppStrings.specialTaskComments,
                                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        '${task.comments.length}',
                                        style: const TextStyle(
                                          color: AppColors.muted,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  if (task.comments.isEmpty)
                                    const SpecialTaskCard(
                                      child: Text(
                                        'No comments yet.',
                                        style: TextStyle(color: AppColors.muted),
                                      ),
                                    )
                                  else
                                    for (final comment in task.comments)
                                      Padding(
                                        padding: const EdgeInsets.only(bottom: 10),
                                        child: _CommentBubble(comment: comment),
                                      ),
                                ],
                              ),
                            ),
                          ),
                          _CommentComposer(
                            controller: _commentController,
                            enabled: !_saving,
                            onSend: _postComment,
                          ),
                        ],
                      ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.task});

  final TeacherSpecialTask task;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            SpecialTaskStatusPill(status: task.status, label: task.statusLabel),
            if (task.isOverdue) const SpecialTaskStatusPill(status: 'overdue', label: 'Overdue'),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          task.title,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppColors.text,
            height: 1.2,
          ),
        ),
      ],
    );
  }
}

class _DetailsCard extends StatelessWidget {
  const _DetailsCard({required this.task});

  final TeacherSpecialTask task;

  @override
  Widget build(BuildContext context) {
    final people = task.assignees.where((person) => person.name.trim().isNotEmpty).toList();
    return SpecialTaskCard(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: [
          _DetailRow(
            icon: Icons.event_rounded,
            label: AppStrings.specialTaskDue,
            value: specialTaskDateLabel(task.dueDate, empty: '—'),
          ),
          _DetailRow(
            icon: Icons.person_outline_rounded,
            label: AppStrings.specialTaskAssignedBy,
            value: (task.assignedBy ?? '').trim().isEmpty ? '—' : task.assignedBy!.trim(),
          ),
          if (people.isEmpty)
            _DetailRow(
              icon: Icons.groups_outlined,
              label: AppStrings.specialTaskTeam,
              value: task.assigneeSummary.isEmpty ? '—' : task.assigneeSummary,
            )
          else
            _PeopleRow(people: people),
          if (task.teamLead.trim().isNotEmpty)
            _DetailRow(
              icon: Icons.star_outline_rounded,
              label: AppStrings.specialTaskLead,
              value: task.teamLead,
            ),
          if ((task.completionNote ?? '').trim().isNotEmpty)
            _DetailRow(
              icon: Icons.notes_rounded,
              label: AppStrings.specialTaskNote,
              value: task.completionNote!.trim(),
            ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.navy),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.text, height: 1.3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PeopleRow extends StatelessWidget {
  const _PeopleRow({required this.people});

  final List<SpecialTaskPerson> people;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.groups_outlined, size: 20, color: AppColors.navy),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  AppStrings.specialTaskTeam,
                  style: TextStyle(color: AppColors.muted, fontSize: 12),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final person in people)
                      Container(
                        padding: const EdgeInsets.fromLTRB(4, 4, 10, 4),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _Initial(name: person.name, radius: 12),
                            const SizedBox(width: 6),
                            Text(
                              person.isTeamLead ? '${person.name} · Lead' : person.name,
                              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusEditor extends StatelessWidget {
  const _StatusEditor({
    required this.status,
    required this.saving,
    required this.noteController,
    required this.onStatus,
    required this.onSave,
  });

  final String status;
  final bool saving;
  final TextEditingController noteController;
  final ValueChanged<String> onStatus;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return SpecialTaskCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            AppStrings.specialTaskUpdateStatus,
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (var i = 0; i < _TeacherSpecialTaskDetailViewState._statusChoices.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: _StatusChoice(
                    label: _TeacherSpecialTaskDetailViewState._statusChoices[i].$2,
                    icon: _TeacherSpecialTaskDetailViewState._statusChoices[i].$3,
                    selected: status == _TeacherSpecialTaskDetailViewState._statusChoices[i].$1,
                    enabled: !saving,
                    onTap: () => onStatus(_TeacherSpecialTaskDetailViewState._statusChoices[i].$1),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: noteController,
            enabled: !saving,
            maxLines: 2,
            decoration: const InputDecoration(
              hintText: AppStrings.specialTaskNote,
              filled: true,
              fillColor: AppColors.background,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: saving ? null : onSave,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.navy,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(saving ? 'Saving…' : AppStrings.specialTaskUpdateStatus),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusChoice extends StatelessWidget {
  const _StatusChoice({
    required this.label,
    required this.icon,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.navy : AppColors.muted;
    return Material(
      color: selected ? AppColors.highlightSoft : AppColors.background,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: selected ? AppColors.navy : AppColors.border),
          ),
          child: Column(
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(height: 4),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CommentBubble extends StatelessWidget {
  const _CommentBubble({required this.comment, this.nested = false});

  final SpecialTaskComment comment;
  final bool nested;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: nested ? 28 : 0),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Initial(name: comment.author),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(16),
                      bottomLeft: Radius.circular(16),
                      bottomRight: Radius.circular(16),
                    ),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              comment.author,
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                            ),
                          ),
                          if (comment.createdAt != null)
                            Text(
                              specialTaskDateLabel(comment.createdAt!.toIso8601String()),
                              style: const TextStyle(color: AppColors.muted, fontSize: 11),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(comment.body, style: const TextStyle(height: 1.35)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          for (final reply in comment.replies) ...[
            const SizedBox(height: 8),
            _CommentBubble(comment: reply, nested: true),
          ],
        ],
      ),
    );
  }
}

class _CommentComposer extends StatelessWidget {
  const _CommentComposer({
    required this.controller,
    required this.enabled,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool enabled;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  enabled: enabled,
                  minLines: 1,
                  maxLines: 4,
                  textInputAction: TextInputAction.send,
                  onSubmitted: enabled ? (_) => onSend() : null,
                  decoration: InputDecoration(
                    hintText: AppStrings.specialTaskCommentHint,
                    filled: true,
                    fillColor: AppColors.background,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(22),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(22),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              IconButton.filled(
                onPressed: enabled ? onSend : null,
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.navy,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: AppColors.border,
                ),
                tooltip: AppStrings.specialTaskPost,
                icon: const Icon(Icons.send_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Initial extends StatelessWidget {
  const _Initial({required this.name, this.radius = 16});

  final String name;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final trimmed = name.trim();
    final letter = trimmed.isEmpty ? '?' : trimmed[0].toUpperCase();
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.highlightSoft,
      child: Text(
        letter,
        style: TextStyle(
          color: AppColors.navy,
          fontWeight: FontWeight.w800,
          fontSize: radius * 0.85,
        ),
      ),
    );
  }
}
