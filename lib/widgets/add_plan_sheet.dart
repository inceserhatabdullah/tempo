import 'dart:math' as math;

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
  ConsumerState<AddPlanSheet> createState() => _AddPlanSheetState();
}

class _AddPlanSheetState extends ConsumerState<AddPlanSheet> {
  final _titleController = TextEditingController();
  final _noteController = TextEditingController();

  TimeOfDay? _startTime;
  int _durationMinutes = 30;
  int? _reminderOffsetMinutes;

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    final plan = widget.initialPlan;
    if (plan == null) return;

    _titleController.text = plan.title;
    _noteController.text = plan.note ?? '';

    if (plan.startMinutes != null) {
      _startTime = TimeOfDay(
        hour: plan.startMinutes! ~/ 60,
        minute: plan.startMinutes! % 60,
      );
    }

    _durationMinutes = plan.durationMinutes;
    _reminderOffsetMinutes = plan.reminderOffsetMinutes;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showAppTimePicker(
      context: context,
      initialTime: _startTime ?? TimeOfDay.now(),
    );

    if (picked == null || !mounted) return;

    setState(() => _startTime = picked);
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();

    if (title.isEmpty || _isSaving) return;

    setState(() => _isSaving = true);

    final note = _noteController.text.trim();
    final existingPlan = widget.initialPlan;
    final now = DateTime.now();

    final plan = PlanItem(
      id: existingPlan?.id ?? const Uuid().v4(),
      title: title,
      note: note.isEmpty ? null : note,
      dateKey: widget.dateKey,
      startMinutes: _startTime == null
          ? null
          : _startTime!.hour * 60 + _startTime!.minute,
      durationMinutes: _durationMinutes,
      reminderOffsetMinutes: _startTime == null ? null : _reminderOffsetMinutes,
      isDone: existingPlan?.isDone ?? false,
      createdAt: existingPlan?.createdAt ?? now,
      updatedAt: now,
    );

    try {
      final notifier = ref.read(planProviderNotifier.notifier);

      if (existingPlan == null) {
        await notifier.addPlan(plan);
      } else {
        await notifier.updatePlan(plan);
      }

      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;

      setState(() => _isSaving = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).errorGeneric)),
      );
    }
  }

  Widget _buildInput({
    required BuildContext context,
    required TextEditingController controller,
    required String hint,
    required bool isTitle,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return TextField(
      controller: controller,
      textCapitalization: TextCapitalization.sentences,
      textInputAction: isTitle ? TextInputAction.next : TextInputAction.newline,
      maxLines: isTitle ? 1 : 2,
      minLines: 1,
      style: isTitle
          ? theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: colors.onSurface,
            )
          : theme.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: isTitle
            ? theme.textTheme.titleMedium?.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              )
            : theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
        filled: true,
        fillColor: colors.surfaceContainerLow,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(isTitle ? 16 : 12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(isTitle ? 16 : 12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(isTitle ? 16 : 12),
          borderSide: BorderSide(
            color: colors.primary.withValues(alpha: 0.7),
            width: 1.2,
          ),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 16,
          vertical: isTitle ? 16 : 11,
        ),
      ),
    );
  }

  Widget _buildTimeSection(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      children: [
        IconButton(
          onPressed: _pickTime,
          tooltip: l10n.planPickTime,
          style: IconButton.styleFrom(
            backgroundColor: colors.surfaceContainerLow,
            foregroundColor: colors.primary,
            fixedSize: const Size(48, 48),
          ),
          icon: const Icon(Icons.schedule_rounded, size: 23),
        ),
        if (_startTime != null) ...[
          const SizedBox(width: 12),
          Text(
            _startTime!.format(context),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () {
              setState(() {
                _startTime = null;
                _reminderOffsetMinutes = null;
              });
            },
            tooltip: l10n.planClearTime,
            visualDensity: VisualDensity.compact,
            icon: Icon(
              Icons.close_rounded,
              color: colors.onSurfaceVariant,
              size: 19,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDropdownRow({
    required BuildContext context,
    required IconData icon,
    required String label,
    required Widget dropdown,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      children: [
        Icon(icon, size: 19, color: colors.onSurfaceVariant),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        dropdown,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context);

    final height = math.min(MediaQuery.sizeOf(context).height * 0.78, 620.0);

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: colors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: double.infinity,
        height: height,
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: 8, top: 8),
                child: IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  icon: const Icon(Icons.close_rounded),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                children: [
                  _buildInput(
                    context: context,
                    controller: _titleController,
                    hint: l10n.planTitleLabel,
                    isTitle: true,
                  ),
                  const SizedBox(height: 12),
                  _buildInput(
                    context: context,
                    controller: _noteController,
                    hint: l10n.planNoteLabel,
                    isTitle: false,
                  ),
                  const SizedBox(height: 22),
                  Divider(
                    height: 1,
                    color: colors.outlineVariant.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 14),
                  _buildTimeSection(context, l10n),
                  if (_startTime != null) ...[
                    const SizedBox(height: 14),
                    Divider(
                      height: 1,
                      color: colors.outlineVariant.withValues(alpha: 0.5),
                    ),
                    const SizedBox(height: 12),
                    _buildDropdownRow(
                      context: context,
                      icon: Icons.timelapse_rounded,
                      label: l10n.planDurationLabel,
                      dropdown: DropdownButton<int>(
                        value: _durationMinutes,
                        underline: const SizedBox.shrink(),
                        borderRadius: BorderRadius.circular(14),
                        items: [
                          for (final minutes in const [15, 30, 60, 120])
                            DropdownMenuItem(
                              value: minutes,
                              child: Text(l10n.planMinutes(minutes)),
                            ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _durationMinutes = value);
                          }
                        },
                      ),
                    ),
                    Divider(
                      height: 1,
                      color: colors.outlineVariant.withValues(alpha: 0.5),
                    ),
                    const SizedBox(height: 12),
                    _buildDropdownRow(
                      context: context,
                      icon: Icons.notifications_none_rounded,
                      label: l10n.planReminderLabel,
                      dropdown: DropdownButton<int?>(
                        value: _reminderOffsetMinutes,
                        underline: const SizedBox.shrink(),
                        borderRadius: BorderRadius.circular(14),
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
                        onChanged: (value) {
                          setState(() => _reminderOffsetMinutes = value);
                        },
                      ),
                    ),
                    Divider(
                      height: 1,
                      color: colors.outlineVariant.withValues(alpha: 0.5),
                    ),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _isSaving ? null : _save,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(54),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l10n.planSave),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
