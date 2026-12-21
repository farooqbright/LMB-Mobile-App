import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/network/api_exception.dart';
import '../../models/auth_session.dart';
import '../../models/teacher_special_task.dart';
import '../../services/teacher_special_task_service.dart';
import '../widgets/pull_to_refresh.dart';
import 'special_task_style.dart';
import 'teacher_special_task_detail_view.dart';
import 'teacher_special_task_form_view.dart';

class TeacherSpecialTasksView extends StatefulWidget {
  const TeacherSpecialTasksView({
    super.key,
    required this.session,
    this.service,
  });

  final AuthSession session;
  final TeacherSpecialTaskService? service;

  @override
  State<TeacherSpecialTasksView> createState() => _TeacherSpecialTasksViewState();
}

class _TeacherSpecialTasksViewState extends State<TeacherSpecialTasksView> {
  late final TeacherSpecialTaskService _service =
      widget.service ?? TeacherSpecialTaskService();

  String _scope = 'to';
  String _status = '';
  bool _loading = true;
  String? _error;
  TeacherSpecialTaskList? _list;

  static const _statuses = [
    ('', 'All'),
    ('pending', 'Pending'),
    ('in_progress', 'In progress'),
    ('completed', 'Completed'),
    ('cancelled', 'Cancelled'),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = _list == null;
      _error = null;
    });
    try {
      final list = await _service.fetch(
        widget.session,
        scope: _scope,
        status: _status,
      );
      if (!mounted) return;
      setState(() {
        _list = list;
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
        _error = 'Unable to load special tasks. Please try again.';
        _loading = false;
      });
    }
  }

  Future<void> _open(TeacherSpecialTask task) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => TeacherSpecialTaskDetailView(
          session: widget.session,
          taskId: task.id,
          service: _service,
        ),
      ),
    );
    if (changed == true) _load();
  }

  Future<void> _assign() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => TeacherSpecialTaskFormView(
          session: widget.session,
          service: _service,
        ),
      ),
    );
    if (created == true) {
      setState(() => _scope = 'by');
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final list = _list;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text(AppStrings.specialTasks)),
      floatingActionButton: list?.canAssign == true
          ? FloatingActionButton(
              onPressed: _assign,
              backgroundColor: AppColors.navy,
              foregroundColor: Colors.white,
              tooltip: AppStrings.assignSpecialTask,
              child: const Icon(Icons.add_rounded),
            )
          : null,
      body: Column(
        children: [
          _ScopeBar(
            scope: _scope,
            toCount: list?.toCount ?? 0,
            byCount: list?.byCount ?? 0,
            onChanged: (scope) {
              setState(() => _scope = scope);
              _load();
            },
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                for (final item in _statuses)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _FilterPill(
                      label: item.$2,
                      selected: _status == item.$1,
                      onTap: () {
                        setState(() => _status = item.$1);
                        _load();
                      },
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: PullToRefresh(
              onRefresh: _load,
              child: _body(list),
            ),
          ),
        ],
      ),
    );
  }

  Widget _body(TeacherSpecialTaskList? list) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(28, 72, 28, 24),
        children: [
          const Icon(Icons.wifi_off_rounded, size: 42, color: AppColors.muted),
          const SizedBox(height: 14),
          Text(
            _error!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.text, fontSize: 15, height: 1.4),
          ),
          const SizedBox(height: 16),
          Center(
            child: FilledButton(
              onPressed: _load,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.navy,
                foregroundColor: Colors.white,
              ),
              child: const Text(AppStrings.retry),
            ),
          ),
        ],
      );
    }
    final tasks = list?.tasks ?? const <TeacherSpecialTask>[];
    if (tasks.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(28, 72, 28, 24),
        children: const [
          Icon(Icons.assignment_outlined, size: 48, color: AppColors.muted),
          SizedBox(height: 16),
          Text(
            AppStrings.specialTasksEmpty,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.text),
          ),
          SizedBox(height: 8),
          Text(
            AppStrings.specialTasksEmptyHint,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.muted, fontSize: 15, height: 1.45),
          ),
        ],
      );
    }
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
      itemCount: tasks.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final task = tasks[index];
        return _TaskCard(task: task, onTap: () => _open(task));
      },
    );
  }
}

class _ScopeBar extends StatelessWidget {
  const _ScopeBar({
    required this.scope,
    required this.toCount,
    required this.byCount,
    required this.onChanged,
  });

  final String scope;
  final int toCount;
  final int byCount;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Expanded(
              child: _ScopeButton(
                label: AppStrings.specialTasksToMe,
                count: toCount,
                selected: scope == 'to',
                onTap: () => onChanged('to'),
              ),
            ),
            Expanded(
              child: _ScopeButton(
                label: AppStrings.specialTasksByMe,
                count: byCount,
                selected: scope == 'by',
                onTap: () => onChanged('by'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScopeButton extends StatelessWidget {
  const _ScopeButton({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.navy : Colors.transparent,
      borderRadius: BorderRadius.circular(11),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          child: Text(
            '$label ($count)',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? Colors.white : AppColors.muted,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.highlightSoft : Colors.white,
      borderRadius: BorderRadius.circular(99),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(99),
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: selected ? AppColors.navy : AppColors.border),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? AppColors.navy : AppColors.text,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({required this.task, required this.onTap});

  final TeacherSpecialTask task;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = specialTaskStatusColor(task.isOverdue ? 'overdue' : task.status);
    final due = specialTaskDateLabel(task.dueDate);
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.assignment_turned_in_outlined, color: color, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              task.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                                color: AppColors.text,
                                height: 1.25,
                              ),
                            ),
                          ),
                          if (task.unreadComments > 0) ...[
                            const SizedBox(width: 8),
                            _UnreadBadge(count: task.unreadComments),
                          ],
                          Icon(Icons.chevron_right_rounded, color: AppColors.muted.withValues(alpha: 0.8)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          SpecialTaskStatusPill(status: task.status, label: task.statusLabel),
                          if (task.isOverdue)
                            const SpecialTaskStatusPill(status: 'overdue', label: 'Overdue'),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _MetaLine(icon: Icons.event_rounded, text: due),
                      if (task.assigneeSummary.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        _MetaLine(icon: Icons.people_alt_outlined, text: task.assigneeSummary),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MetaLine extends StatelessWidget {
  const _MetaLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 15, color: AppColors.muted),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.muted, fontSize: 13),
          ),
        ),
      ],
    );
  }
}

class _UnreadBadge extends StatelessWidget {
  const _UnreadBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.error,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.chat_bubble_rounded, size: 11, color: Colors.white),
          const SizedBox(width: 3),
          Text(
            '$count',
            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
