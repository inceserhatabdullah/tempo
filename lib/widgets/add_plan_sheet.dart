import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tempo/l10n/app_localizations.dart';
import 'package:tempo/models/plan_item.dart';
import 'package:tempo/notifiers/plan_notifiers.dart';
import 'package:tempo/widgets/show_app_time_picker.dart';
import 'package:uuid/uuid.dart';

class AddPlanSheet extends ConsumerStatefulWidget {
  const AddPlanSheet({super.key, required this.dateKey, this.initialPlan});
  final String dateKey;
  final PlanItem? initialPlan;

  @override
  ConsumerState<AddPlanSheet> createState() => _AddPlanSheet();
}

class _AddPlanSheet extends ConsumerState<AddPlanSheet> {
  final _titleController = TextEditingController();
  final _noteController = TextEditingController();
  TimeOfDay? _startTime;
  int _durationMinutes = 30;
  int? _reminderOffsetMinutes;

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();

    final plan = widget.initialPlan;
    if (plan == null) return;

    _titleController.text = plan.title;
    _noteController.text = plan.note ?? '';
    final startMinutes = plan.startMinutes;
    if (startMinutes != null) {
      _startTime = TimeOfDay(
        hour: startMinutes ~/ 60,
        minute: startMinutes % 60,
      );
    }

    _durationMinutes = plan.durationMinutes;
    _reminderOffsetMinutes = plan.reminderOffsetMinutes;
  }

  Future<void> _delete() async {
    final plan = widget.initialPlan!;
    final notifier = ref.read(planProviderNotifier.notifier);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);

    await notifier.removePlan(plan.id);
    navigator.pop();
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.planDeleted),
        persist: false,
        action: SnackBarAction(
          label: l10n.planUndo,
          onPressed: () => notifier.restorePlan(plan),
        ),
      ),
    );
  }

  Future<void> _pickTime() async {
    final picked = await showAppTimePicker(
      context: context,
      initialTime: _startTime ?? TimeOfDay.now(),
    );

    if (picked != null && mounted) {
      setState(() {
        _startTime = picked;
      });
    }
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;

    final note = _noteController.text.trim();
    final startTime = _startTime;

    final existingPlan = widget.initialPlan;
    final now = DateTime.now();
    final plan = PlanItem(
      id: existingPlan?.id ?? const Uuid().v4(),
      title: title,
      note: note.isEmpty ? null : note,
      dateKey: widget.dateKey,
      startMinutes: startTime == null
          ? null
          : startTime.hour * 60 + startTime.minute,
      durationMinutes: _durationMinutes,
      // An all-day plan cannot have a reminder.
      reminderOffsetMinutes: startTime == null ? null : _reminderOffsetMinutes,
      isDone: existingPlan?.isDone ?? false,
      createdAt: existingPlan?.createdAt ?? now,
      updatedAt: now,
    );

    final notifier = ref.read(planProviderNotifier.notifier);
    final navigator = Navigator.of(context);

    if (existingPlan == null) {
      await notifier.addPlan(plan);
    } else {
      await notifier.updatePlan(plan);
    }

    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          TextField(
            controller: _titleController,
            autofocus: true,
            decoration: InputDecoration(labelText: l10n.planTitleLabel),
          ),
          TextField(
            controller: _noteController,
            decoration: InputDecoration(labelText: l10n.planNoteLabel),
          ),
          OutlinedButton.icon(
            icon: const Icon(Icons.schedule),
            label: Text(_startTime?.format(context) ?? l10n.planPickTime),
            onPressed: _pickTime,
          ),
          if (_startTime != null)
            TextButton(
              onPressed: () => setState(() {
                _startTime = null;
                _reminderOffsetMinutes = null;
              }),
              child: Text(l10n.planClearTime),
            ),
          if (_startTime != null)
            DropdownButtonFormField<int>(
              initialValue: _durationMinutes,
              decoration: InputDecoration(labelText: l10n.planDurationLabel),
              items: [
                for (final minutes in const [15, 30, 60, 120])
                  DropdownMenuItem(
                    value: minutes,
                    child: Text(l10n.planMinutes(minutes)),
                  ),
              ],
              onChanged: (value) => _durationMinutes = value ?? 30,
            ),

          if (_startTime != null)
            DropdownButtonFormField<int?>(
              initialValue: _reminderOffsetMinutes,
              decoration: InputDecoration(labelText: l10n.planReminderLabel),
              items: [
                DropdownMenuItem(
                  value: null,
                  child: Text(l10n.planReminderOff),
                ),
                DropdownMenuItem(
                  value: 0,
                  child: Text(l10n.planReminderAtStart),
                ),
                for (final minutes in const [5, 15, 30])
                  DropdownMenuItem(
                    value: minutes,
                    child: Text(l10n.planMinutesBefore(minutes)),
                  ),
              ],
              onChanged: (value) => _reminderOffsetMinutes = value,
            ),
          FilledButton(onPressed: _save, child: Text(l10n.planSave)),
          if (widget.initialPlan != null)
            TextButton.icon(
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline),
              label: Text(l10n.planDelete),
            ),
        ],
      ),
    );
  }
}
