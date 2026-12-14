import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:task_manager/core/theme/app_theme.dart';
import 'package:task_manager/features/tasks/domain/entities/task.dart';
import 'package:task_manager/features/tasks/presentation/cubit/task_cubit.dart';

class TaskFormPage extends StatefulWidget {
  const TaskFormPage({this.task, super.key});

  final Task? task;

  static Route<void> route({Task? task}) =>
      MaterialPageRoute(builder: (_) => TaskFormPage(task: task));

  @override
  State<TaskFormPage> createState() => _TaskFormPageState();
}

class _TaskFormPageState extends State<TaskFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _dueFieldKey = GlobalKey<FormFieldState<DateTime>>();
  late final _titleCtrl = TextEditingController(text: widget.task?.title);
  late final _descCtrl = TextEditingController(text: widget.task?.description);
  late TaskPriority _priority = widget.task?.priority ?? TaskPriority.medium;
  late DateTime? _dueDate = widget.task?.dueDate;
  bool _saving = false;

  bool get _isEditing => widget.task != null;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate(FormFieldState<DateTime> field) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final cur = _dueDate;
    final firstDate = cur != null && cur.isBefore(today) ? cur : today;
    final picked = await showDatePicker(
      context: context,
      initialDate: cur ?? today,
      firstDate: firstDate,
      lastDate: DateTime(today.year + 10),
    );
    if (picked == null || !mounted) return;
    _setDueDate(picked, field);
  }

  void _setDueDate(DateTime date, [FormFieldState<DateTime>? field]) {
    setState(() => _dueDate = date);
    (field ?? _dueFieldKey.currentState)?.didChange(date);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final cubit = context.read<TaskCubit>();
    final existing = widget.task;
    final saved = existing == null
        ? await cubit.addTask(
            title: _titleCtrl.text,
            description: _descCtrl.text,
            priority: _priority,
            dueDate: _dueDate!,
          )
        : await cubit.updateTask(
            existing.copyWith(
              title: _titleCtrl.text,
              description: _descCtrl.text,
              priority: _priority,
              dueDate: _dueDate,
            ),
          );

    if (!mounted) return;
    if (saved) {
      Navigator.of(context).pop();
    } else {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final today = DateUtils.dateOnly(DateTime.now());
    final tomorrow = today.add(const Duration(days: 1));
    final nextWeek = today.add(const Duration(days: 7));

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(_isEditing ? 'Edit Task' : 'New Task'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2),
          child: _saving
              ? LinearProgressIndicator(
                  backgroundColor: cs.primaryContainer,
                  valueColor: AlwaysStoppedAnimation(cs.primary),
                )
              : const SizedBox(height: 2),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                // ── Task details card ──────────────────────────────────
                _FormSectionCard(
                  icon: Icons.edit_note_rounded,
                  title: 'Task Details',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _Label('Title', required: true),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _titleCtrl,
                        maxLength: 100,
                        textCapitalization: TextCapitalization.sentences,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          hintText: 'e.g. Finish quarterly report',
                          counterText: '',
                        ),
                        validator: (v) => v == null || v.trim().isEmpty
                            ? 'Title is required'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      const _Label('Description'),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _descCtrl,
                        maxLines: 4,
                        maxLength: 500,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          hintText: 'Add more details…',
                          alignLabelWithHint: true,
                          counterText: '',
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // ── Priority & schedule card ───────────────────────────
                _FormSectionCard(
                  icon: Icons.tune_rounded,
                  title: 'Priority & Schedule',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _Label('Priority'),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          for (final p in TaskPriority.values) ...[
                            Expanded(
                              child: _PriorityTile(
                                priority: p,
                                selected: _priority == p,
                                onTap: () => setState(() => _priority = p),
                              ),
                            ),
                            if (p != TaskPriority.values.last)
                              const SizedBox(width: 8),
                          ],
                        ],
                      ),
                      const SizedBox(height: 20),
                      const _Label('Due Date', required: true),
                      const SizedBox(height: 6),
                      FormField<DateTime>(
                        key: _dueFieldKey,
                        initialValue: _dueDate,
                        validator: (v) =>
                            v == null ? 'Due date is required' : null,
                        builder: (field) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () => _pickDate(field),
                                borderRadius: BorderRadius.circular(14),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 14,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context)
                                        .inputDecorationTheme
                                        .fillColor,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      width: field.hasError ? 1.5 : 1,
                                      color: field.hasError
                                          ? cs.error
                                          : _dueDate != null
                                              ? cs.primary
                                                  .withValues(alpha: 0.55)
                                              : AppTheme.surfaceBorder(context),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.calendar_month_rounded,
                                        size: 20,
                                        color: field.hasError
                                            ? cs.error
                                            : _dueDate != null
                                                ? cs.primary
                                                : cs.onSurfaceVariant,
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        _dueDate == null
                                            ? 'Select a date'
                                            : DateFormat.yMMMMd()
                                                .format(_dueDate!),
                                        style: tt.bodyMedium?.copyWith(
                                          fontWeight: _dueDate != null
                                              ? FontWeight.w600
                                              : FontWeight.w400,
                                          color: _dueDate == null
                                              ? cs.onSurfaceVariant
                                                  .withValues(alpha: 0.65)
                                              : field.hasError
                                                  ? cs.error
                                                  : cs.onSurface,
                                        ),
                                      ),
                                      const Spacer(),
                                      Icon(
                                        Icons.arrow_drop_down_rounded,
                                        size: 22,
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            if (field.hasError)
                              Padding(
                                padding:
                                    const EdgeInsets.only(top: 6, left: 14),
                                child: Text(
                                  field.errorText!,
                                  style:
                                      tt.bodySmall?.copyWith(color: cs.error),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          _QuickDateChip(
                            label: 'Today',
                            selected: _dueDate != null &&
                                DateUtils.isSameDay(_dueDate, today),
                            onTap: () => _setDueDate(today),
                          ),
                          _QuickDateChip(
                            label: 'Tomorrow',
                            selected: _dueDate != null &&
                                DateUtils.isSameDay(_dueDate, tomorrow),
                            onTap: () => _setDueDate(tomorrow),
                          ),
                          _QuickDateChip(
                            label: 'Next week',
                            selected: _dueDate != null &&
                                DateUtils.isSameDay(_dueDate, nextWeek),
                            onTap: () => _setDueDate(nextWeek),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppTheme.cardSurface(context),
          border: Border(
            top: BorderSide(color: AppTheme.surfaceBorder(context)),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: _saving
                        ? SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: cs.onPrimary,
                            ),
                          )
                        : Icon(
                            _isEditing
                                ? Icons.save_rounded
                                : Icons.add_circle_outline_rounded,
                          ),
                    label: Text(
                      _saving
                          ? 'Saving…'
                          : _isEditing
                              ? 'Save Changes'
                              : 'Create Task',
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FormSectionCard extends StatelessWidget {
  const _FormSectionCard({
    required this.icon,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardSurface(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.surfaceBorder(context)),
        boxShadow: isDark
            ? const []
            : [
                BoxShadow(
                  color: cs.shadow.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: cs.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 15, color: cs.onPrimaryContainer),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: tt.labelMedium?.copyWith(
                  color: cs.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _QuickDateChip extends StatelessWidget {
  const _QuickDateChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: selected
                ? cs.primaryContainer
                : cs.surfaceContainerHighest.withValues(alpha: 0.65),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? cs.primary : AppTheme.surfaceBorder(context),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? cs.onPrimaryContainer : cs.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

// ── Field label ──────────────────────────────────────────────────────────────
class _Label extends StatelessWidget {
  const _Label(this.text, {this.required = false});
  final String text;
  final bool required;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Text(
          text,
          style: Theme.of(context)
              .textTheme
              .labelLarge
              ?.copyWith(color: cs.onSurface),
        ),
        if (required) ...[
          const SizedBox(width: 3),
          Text(
            '*',
            style: TextStyle(
              color: cs.error,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ],
    );
  }
}

// ── Priority tile ────────────────────────────────────────────────────────────
class _PriorityTile extends StatelessWidget {
  const _PriorityTile({
    required this.priority,
    required this.selected,
    required this.onTap,
  });
  final TaskPriority priority;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;

    final (Color fg, Color bg, IconData icon) = switch (priority) {
      TaskPriority.low => (
          AppTheme.priorityLow,
          isDark ? AppTheme.priorityLowBgDark : AppTheme.priorityLowBg,
          Icons.arrow_downward_rounded,
        ),
      TaskPriority.medium => (
          AppTheme.priorityMedium,
          isDark ? AppTheme.priorityMediumBgDark : AppTheme.priorityMediumBg,
          Icons.remove_rounded,
        ),
      TaskPriority.high => (
          AppTheme.priorityHigh,
          isDark ? AppTheme.priorityHighBgDark : AppTheme.priorityHighBg,
          Icons.arrow_upward_rounded,
        ),
    };

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: selected
                ? (isDark ? fg.withValues(alpha: 0.18) : bg)
                : cs.surfaceContainerHighest.withValues(alpha: 0.65),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? fg : AppTheme.surfaceBorder(context),
              width: selected ? 2 : 1,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: fg.withValues(alpha: 0.18),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : [],
          ),
          child: Column(
            children: [
              Icon(icon, size: 22, color: selected ? fg : cs.onSurfaceVariant),
              const SizedBox(height: 5),
              Text(
                priority.label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? fg : cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
