import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/network/api_exception.dart';
import '../../models/auth_session.dart';
import '../../models/teacher_special_task.dart';
import '../../services/teacher_special_task_service.dart';
import 'special_task_style.dart';

class TeacherSpecialTaskFormView extends StatefulWidget {
  const TeacherSpecialTaskFormView({
    super.key,
    required this.session,
    required this.service,
  });

  final AuthSession session;
  final TeacherSpecialTaskService service;

  @override
  State<TeacherSpecialTaskFormView> createState() => _TeacherSpecialTaskFormViewState();
}

class _TeacherSpecialTaskFormViewState extends State<TeacherSpecialTaskFormView> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _searchController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  List<SpecialTaskAssigneeOption> _people = const [];
  final Set<String> _selected = {};
  String? _teamLead;
  DateTime? _dueDate;
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final people = await widget.service.assignees(widget.session);
      if (!mounted) return;
      setState(() {
        _people = people;
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _loading = false;
      });
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select at least one person.')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final due = _dueDate == null
          ? null
          : '${_dueDate!.year.toString().padLeft(4, '0')}-${_dueDate!.month.toString().padLeft(2, '0')}-${_dueDate!.day.toString().padLeft(2, '0')}';
      await widget.service.create(
        widget.session,
        title: _titleController.text,
        description: _descriptionController.text,
        dueDate: due,
        assignees: _selected.toList(),
        teamLead: _teamLead,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  void _toggle(SpecialTaskAssigneeOption person, bool selected) {
    setState(() {
      if (selected) {
        _selected.add(person.value);
      } else {
        _selected.remove(person.value);
        if (_teamLead == person.value) _teamLead = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();
    final visible = _people.where((person) {
      if (query.isEmpty) return true;
      return person.label.toLowerCase().contains(query) || person.name.toLowerCase().contains(query);
    }).toList();
    final selectedPeople = _people.where((person) => _selected.contains(person.value)).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text(AppStrings.assignSpecialTask)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                          children: [
                            const _SectionLabel('Task'),
                            const SizedBox(height: 8),
                            SpecialTaskCard(
                              child: Column(
                                children: [
                                  TextFormField(
                                    controller: _titleController,
                                    textCapitalization: TextCapitalization.sentences,
                                    validator: (value) => (value == null || value.trim().isEmpty)
                                        ? 'Title is required'
                                        : null,
                                    decoration: const InputDecoration(
                                      labelText: 'Title',
                                      hintText: 'What is this task?',
                                      prefixIcon: Icon(Icons.title_rounded),
                                      filled: true,
                                      fillColor: AppColors.background,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  TextFormField(
                                    controller: _descriptionController,
                                    textCapitalization: TextCapitalization.sentences,
                                    minLines: 3,
                                    maxLines: 5,
                                    decoration: const InputDecoration(
                                      labelText: 'Description',
                                      hintText: 'What needs to be done?',
                                      alignLabelWithHint: true,
                                      prefixIcon: Icon(Icons.notes_rounded),
                                      filled: true,
                                      fillColor: AppColors.background,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            const _SectionLabel(AppStrings.specialTaskDue),
                            const SizedBox(height: 8),
                            Material(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              child: InkWell(
                                onTap: _pickDate,
                                borderRadius: BorderRadius.circular(16),
                                child: Ink(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: AppColors.border),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            color: AppColors.highlightSoft,
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Icon(Icons.event_rounded, color: AppColors.navy),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              const Text(
                                                'Due date',
                                                style: TextStyle(color: AppColors.muted, fontSize: 12),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                _dueDate == null
                                                    ? 'Optional'
                                                    : specialTaskDateLabel(
                                                        '${_dueDate!.year.toString().padLeft(4, '0')}-'
                                                        '${_dueDate!.month.toString().padLeft(2, '0')}-'
                                                        '${_dueDate!.day.toString().padLeft(2, '0')}',
                                                      ),
                                                style: const TextStyle(fontWeight: FontWeight.w700),
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (_dueDate != null)
                                          IconButton(
                                            onPressed: () => setState(() => _dueDate = null),
                                            icon: const Icon(Icons.close_rounded, color: AppColors.muted),
                                          )
                                        else
                                          const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                const Expanded(child: _SectionLabel('Assign to')),
                                Text(
                                  '${_selected.length} selected',
                                  style: const TextStyle(
                                    color: AppColors.muted,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            if (_people.isEmpty)
                              const SpecialTaskCard(
                                child: Text(
                                  'No teachers or staff found for this branch.',
                                  style: TextStyle(color: AppColors.muted),
                                ),
                              )
                            else
                              SpecialTaskCard(
                                padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                                child: Column(
                                  children: [
                                    TextField(
                                      controller: _searchController,
                                      onChanged: (_) => setState(() {}),
                                      decoration: const InputDecoration(
                                        hintText: 'Search people',
                                        prefixIcon: Icon(Icons.search_rounded),
                                        filled: true,
                                        fillColor: AppColors.background,
                                        isDense: true,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    if (visible.isEmpty)
                                      const Padding(
                                        padding: EdgeInsets.symmetric(vertical: 16),
                                        child: Text(
                                          'No matching people.',
                                          style: TextStyle(color: AppColors.muted),
                                        ),
                                      )
                                    else
                                      for (final person in visible)
                                        _PersonTile(
                                          person: person,
                                          selected: _selected.contains(person.value),
                                          onChanged: (selected) => _toggle(person, selected),
                                        ),
                                  ],
                                ),
                              ),
                            if (selectedPeople.length > 1) ...[
                              const SizedBox(height: 16),
                              const _SectionLabel(AppStrings.specialTaskLead),
                              const SizedBox(height: 4),
                              const Text(
                                'One shared task. The lead updates the status for the team.',
                                style: TextStyle(color: AppColors.muted, fontSize: 13, height: 1.35),
                              ),
                              const SizedBox(height: 8),
                              SpecialTaskCard(
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                child: Column(
                                  children: [
                                    for (final person in selectedPeople)
                                      RadioListTile<String>(
                                        value: person.value,
                                        groupValue: _teamLead,
                                        activeColor: AppColors.navy,
                                        contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                                        title: Text(
                                          person.name,
                                          style: const TextStyle(fontWeight: FontWeight.w700),
                                        ),
                                        onChanged: (value) => setState(() => _teamLead = value),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      Material(
                        color: Colors.white,
                        elevation: 8,
                        child: SafeArea(
                          top: false,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                            child: SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                onPressed: _saving ? null : _save,
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.navy,
                                  foregroundColor: Colors.white,
                                  minimumSize: const Size.fromHeight(50),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                ),
                                icon: _saving
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                      )
                                    : const Icon(Icons.send_rounded),
                                label: Text(_saving ? 'Saving…' : AppStrings.assignSpecialTask),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.text),
    );
  }
}

class _PersonTile extends StatelessWidget {
  const _PersonTile({
    required this.person,
    required this.selected,
    required this.onChanged,
  });

  final SpecialTaskAssigneeOption person;
  final bool selected;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final trimmed = person.name.trim();
    final letter = trimmed.isEmpty ? '?' : trimmed[0].toUpperCase();
    return InkWell(
      onTap: () => onChanged(!selected),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: selected ? AppColors.navy : AppColors.highlightSoft,
              child: Text(
                letter,
                style: TextStyle(
                  color: selected ? Colors.white : AppColors.navy,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(person.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                  if (person.label.trim().isNotEmpty && person.label.trim() != person.name.trim())
                    Text(
                      person.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: AppColors.muted, fontSize: 12),
                    ),
                ],
              ),
            ),
            Icon(
              selected ? Icons.check_circle_rounded : Icons.circle_outlined,
              color: selected ? AppColors.navy : AppColors.border,
            ),
          ],
        ),
      ),
    );
  }
}
