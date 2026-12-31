import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tempo/l10n/app_localizations.dart';
import 'package:tempo/models/plan_item.dart';
import 'package:tempo/notifiers/plan_notifiers.dart';
import 'package:tempo/theme/app_radius.dart';
import 'package:tempo/theme/app_spacing.dart';
import 'package:tempo/widgets/circular_duration_picker.dart';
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

  String _formatDuration(AppLocalizations l10n, int minutes) {
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;

    if (hours == 0) {
      return l10n.durationMinutesOnly(remainingMinutes);
    }

    if (remainingMinutes == 0) {
      return l10n.durationHoursOnly(hours);
    }

    return l10n.durationHoursMinutes(hours, remainingMinutes);
  }

  Future<void> _pickTime() async {
    final picked = await showAppTimePicker(
      context: context,
      initialTime: _startTime ?? TimeOfDay.now(),
    );

    if (picked == null || !mounted) return;

    setState(() => _startTime = picked);
  }

  Future<void> _pickCustomDuration() async {
    final l10n = AppLocalizations.of(context);

    final result = await CircularDurationPicker.show(
      context: context,
      initialMinutes: _durationMinutes,
      title: l10n.planDurationLabel,
      minimumMinutes: 5,
    );

    if (result == null || !mounted) return;

    setState(() => _durationMinutes = result);
  }

  Future<void> _pickCustomReminder() async {
    final l10n = AppLocalizations.of(context);

    final result = await CircularDurationPicker.show(
      context: context,
      initialMinutes:
          _reminderOffsetMinutes != null && _reminderOffsetMinutes! > 0
          ? _reminderOffsetMinutes!
          : 15,
      title: l10n.planReminderLabel,
      minimumMinutes: 5,
    );

    if (result == null || !mounted) return;

    setState(() => _reminderOffsetMinutes = result);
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
    final radius = isTitle ? AppRadius.lg : AppRadius.md;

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
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide(
            color: colors.primary.withValues(alpha: 0.7),
            width: 1.2,
          ),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: isTitle ? AppSpacing.lg : 11,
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
          const SizedBox(width: AppSpacing.md),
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

  Widget _buildSectionLabel(
    BuildContext context, {
    required IconData icon,
    required String label,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      children: [
        Icon(icon, size: 19, color: colors.onSurfaceVariant),
        const SizedBox(width: 10),
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurface,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildDurationOptions(BuildContext context, AppLocalizations l10n) {
    const presets = [15, 30, 60, 120];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionLabel(
          context,
          icon: Icons.timelapse_rounded,
          label: l10n.planDurationLabel,
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final minutes in presets)
              _OptionChip(
                label: l10n.planMinutes(minutes),
                selected: _durationMinutes == minutes,
                onTap: () {
                  setState(() => _durationMinutes = minutes);
                },
              ),
            _OptionChip(
              label: l10n.planDurationCustom,
              selected: !presets.contains(_durationMinutes),
              icon: Icons.tune_rounded,
              onTap: _pickCustomDuration,
            ),
          ],
        ),
        if (!presets.contains(_durationMinutes)) ...[
          const SizedBox(height: 10),
          _SelectedValue(
            value: _formatDuration(l10n, _durationMinutes),
            onTap: _pickCustomDuration,
          ),
        ],
      ],
    );
  }

  Widget _buildReminderOptions(BuildContext context, AppLocalizations l10n) {
    const presets = [5, 15, 30];

    final isCustom =
        _reminderOffsetMinutes != null &&
        _reminderOffsetMinutes != 0 &&
        !presets.contains(_reminderOffsetMinutes);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionLabel(
          context,
          icon: Icons.notifications_none_rounded,
          label: l10n.planReminderLabel,
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            _OptionChip(
              label: l10n.planReminderOff,
              selected: _reminderOffsetMinutes == null,
              onTap: () {
                setState(() => _reminderOffsetMinutes = null);
              },
            ),
            _OptionChip(
              label: l10n.planReminderAtStart,
              selected: _reminderOffsetMinutes == 0,
              onTap: () {
                setState(() => _reminderOffsetMinutes = 0);
              },
            ),
            for (final minutes in presets)
              _OptionChip(
                label: l10n.planMinutesBefore(minutes),
                selected: _reminderOffsetMinutes == minutes,
                onTap: () {
                  setState(() => _reminderOffsetMinutes = minutes);
                },
              ),
            _OptionChip(
              label: l10n.planReminderCustom,
              selected: isCustom,
              icon: Icons.tune_rounded,
              onTap: _pickCustomReminder,
            ),
          ],
        ),
        if (isCustom) ...[
          const SizedBox(height: 10),
          _SelectedValue(
            value: l10n.durationBefore(
              _formatDuration(l10n, _reminderOffsetMinutes!),
            ),
            onTap: _pickCustomReminder,
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);

    final height = math.min(MediaQuery.sizeOf(context).height * 0.78, 620.0);

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: double.infinity,
        height: height,
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(
                  left: AppSpacing.sm,
                  top: AppSpacing.sm,
                ),
                child: IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  icon: const Icon(Icons.close_rounded),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.sm,
                  AppSpacing.xl,
                  AppSpacing.xl,
                ),
                children: [
                  _buildInput(
                    context: context,
                    controller: _titleController,
                    hint: l10n.planTitleLabel,
                    isTitle: true,
                  ),
                  const SizedBox(height: AppSpacing.md),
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
                    const SizedBox(height: 20),
                    _buildDurationOptions(context, l10n),
                    const SizedBox(height: 18),
                    Divider(
                      height: 1,
                      color: colors.outlineVariant.withValues(alpha: 0.5),
                    ),
                    const SizedBox(height: AppSpacing.md + 4),
                    _buildReminderOptions(context, l10n),
                    const SizedBox(height: AppSpacing.md + 4),
                    Divider(
                      height: 1,
                      color: colors.outlineVariant.withValues(alpha: 0.5),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  FilledButton(
                    onPressed: _isSaving ? null : _save,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(54),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.lg),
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

class _OptionChip extends StatelessWidget {
  const _OptionChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Material(
      color: selected ? colors.primaryContainer : colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 16,
                  color: selected
                      ? colors.onPrimaryContainer
                      : colors.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: selected
                      ? colors.onPrimaryContainer
                      : colors.onSurfaceVariant,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SelectedValue extends StatelessWidget {
  const _SelectedValue({required this.value, required this.onTap});

  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Material(
      color: colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Icon(Icons.schedule_rounded, size: 18, color: colors.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  value,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.onSurface,
                  ),
                ),
              ),
              Icon(
                Icons.edit_rounded,
                size: 16,
                color: colors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CircularDurationDialog extends StatefulWidget {
  const _CircularDurationDialog({
    required this.initialMinutes,
    required this.title,
    required this.minimumMinutes,
  });

  final int initialMinutes;
  final String title;
  final int minimumMinutes;

  @override
  State<_CircularDurationDialog> createState() =>
      _CircularDurationDialogState();
}

class _CircularDurationDialogState extends State<_CircularDurationDialog> {
  late double _minutes;

  static const int _maximumMinutes = 1440;
  static const int _step = 5;

  @override
  void initState() {
    super.initState();

    _minutes = widget.initialMinutes
        .clamp(widget.minimumMinutes, _maximumMinutes)
        .toDouble();
  }

  String _formatDuration(AppLocalizations l10n, int minutes) {
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;

    if (hours == 0) {
      return l10n.durationMinutesOnly(remainingMinutes);
    }

    if (remainingMinutes == 0) {
      return l10n.durationHoursOnly(hours);
    }

    return l10n.durationHoursMinutes(hours, remainingMinutes);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context);

    final selectedMinutes = _minutes.round();
    final progress = selectedMinutes / _maximumMinutes;

    return Dialog(
      backgroundColor: colors.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.xl,
          AppSpacing.xl,
          20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                widget.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colors.onSurface,
                ),
              ),
            ),
            const SizedBox(height: 26),
            SizedBox(
              width: 190,
              height: 190,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox.expand(
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 9,
                      strokeCap: StrokeCap.round,
                      backgroundColor: colors.surfaceContainerHighest,
                      valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        size: 22,
                        color: colors.onSurfaceVariant,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _formatDuration(l10n, selectedMinutes),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colors.onSurface,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 7,
                activeTrackColor: colors.primary,
                inactiveTrackColor: colors.surfaceContainerHighest,
                thumbColor: colors.primary,
                overlayColor: colors.primary.withValues(alpha: 0.12),
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
              ),
              child: Slider(
                value: _minutes,
                min: widget.minimumMinutes.toDouble(),
                max: _maximumMinutes.toDouble(),
                divisions: (_maximumMinutes - widget.minimumMinutes) ~/ _step,
                onChanged: (value) {
                  setState(() {
                    _minutes = (value / _step).round() * _step.toDouble();
                  });
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatDuration(l10n, widget.minimumMinutes),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                Text(
                  _formatDuration(l10n, _maximumMinutes),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                    ),
                    child: Text(
                      MaterialLocalizations.of(context).cancelButtonLabel,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      Navigator.of(context).pop(selectedMinutes);
                    },
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                    ),
                    child: Text(l10n.durationApply),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
