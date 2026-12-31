import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tempo/enums/habit_template.dart';
import 'package:tempo/extensions/habit_template_icon.dart';
import 'package:tempo/l10n/app_localizations.dart';
import 'package:tempo/models/habit.dart';
import 'package:tempo/notifiers/habit_notifiers.dart';
import 'package:tempo/providers/habit_providers.dart';
import 'package:tempo/theme/app_radius.dart';
import 'package:tempo/theme/app_spacing.dart';
import 'package:tempo/widgets/habit_template_title.dart';
import 'package:tempo/widgets/show_app_time_picker.dart';

class AddHabitSheet extends ConsumerStatefulWidget {
  const AddHabitSheet({super.key, this.habit});

  final Habit? habit;

  @override
  ConsumerState<AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends ConsumerState<AddHabitSheet> {
  final _titleController = TextEditingController();

  TimeOfDay _reminderTime = const TimeOfDay(hour: 21, minute: 0);
  HabitTemplate? _selectedTemplate;

  List<int> targetDays = const [1, 2, 3, 4, 5, 6, 7];

  bool get _isEditing => widget.habit != null;
  bool get _isTemplateHabit => widget.habit?.templateKey != null;

  int get _reminderMinutes => _reminderTime.hour * 60 + _reminderTime.minute;

  static const int _initialTemplateCount = 5;

  List<HabitTemplate> get _initialTemplates =>
      HabitTemplate.values.take(_initialTemplateCount).toList();

  List<HabitTemplate> get _remainingTemplates =>
      HabitTemplate.values.skip(_initialTemplateCount).toList();

  @override
  void initState() {
    super.initState();

    final habit = widget.habit;
    if (habit == null) return;

    _titleController.text = habit.title;

    _reminderTime = TimeOfDay(
      hour: habit.reminderMinutes ~/ 60,
      minute: habit.reminderMinutes % 60,
    );

    if (habit.templateKey != null) {
      _selectedTemplate = HabitTemplate.values.byName(habit.templateKey!);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();

    if (title.isEmpty) return;

    final habit = widget.habit;

    if (habit != null) {
      await ref
          .read(habitProviderNotifier.notifier)
          .updateHabit(habit, title: title, reminderMinutes: _reminderMinutes);
    } else {
      await ref
          .read(habitProviderNotifier.notifier)
          .addHabit(
            title: title,
            targetDays: targetDays,
            reminderMinutes: _reminderMinutes,
            templateKey: _selectedTemplate?.name,
          );
    }

    if (mounted) Navigator.of(context).pop();
  }

  void _selectTemplate(HabitTemplate template) {
    setState(() {
      _selectedTemplate = template;
      _titleController.text = AppLocalizations.of(context)
          .templateTitle(template);
    });
  }

  Future<void> _pickReminderTime() async {
    final picked = await showAppTimePicker(
      context: context,
      initialTime: _reminderTime,
    );

    if (picked == null || !mounted) return;

    setState(() => _reminderTime = picked);
  }

  void _showMoreTemplates(Set<String> usedKeys) {
    final templates = _remainingTemplates;

    if (templates.isEmpty) return;

    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (sheetContext) {
        final colors = Theme.of(sheetContext).colorScheme;

        return Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.md,
            AppSpacing.xl,
            AppSpacing.xl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.outlineVariant,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: templates.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 2.8,
                ),
                itemBuilder: (context, index) {
                  final template = templates[index];
                  final isUsed = usedKeys.contains(template.name);

                  return _buildTemplateTile(
                    context,
                    template: template,
                    isUsed: isUsed,
                    onTap: isUsed
                        ? null
                        : () {
                            Navigator.pop(sheetContext);
                            _selectTemplate(template);
                          },
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context);

    final usedKeys =
        ref
            .watch(activeHabitsProvider)
            .mapOrNull()
            ?.map((habit) => habit.templateKey)
            .whereType<String>()
            .toSet() ??
        <String>{};

    final currentTemplate = _selectedTemplate;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      clipBehavior: Clip.antiAlias,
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
                if (!_isEditing || !_isTemplateHabit) ...[
                  TextField(
                    controller: _titleController,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _save(),
                    decoration: InputDecoration(
                      hintText: l10n.addHabitTitle,
                      filled: true,
                      fillColor: colors.surfaceContainerLow,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        borderSide: BorderSide(
                          color: colors.primary,
                          width: 1.2,
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                        vertical: AppSpacing.lg,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                ],
                if (!_isEditing) ...[
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _initialTemplates.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 2.8,
                        ),
                    itemBuilder: (context, index) {
                      final template = _initialTemplates[index];

                      return _buildTemplateTile(
                        context,
                        template: template,
                        isUsed: usedKeys.contains(template.name),
                        onTap: usedKeys.contains(template.name)
                            ? null
                            : () => _selectTemplate(template),
                      );
                    },
                  ),
                  if (_remainingTemplates.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.md),
                    Center(
                      child: TextButton.icon(
                        onPressed: () => _showMoreTemplates(usedKeys),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: Text(
                          l10n.moreHabits,
                          style: theme.textTheme.labelLarge,
                        ),
                      ),
                    ),
                  ],
                ],
                if (_isEditing && _isTemplateHabit && currentTemplate != null)
                  _buildSelectedTemplate(context, currentTemplate),
                const SizedBox(height: AppSpacing.xl),
                Row(
                  children: [
                    IconButton(
                      onPressed: _pickReminderTime,
                      tooltip: l10n.reminderTimeLabel,
                      style: IconButton.styleFrom(
                        backgroundColor: colors.surfaceContainerLow,
                        foregroundColor: colors.primary,
                        fixedSize: const Size(52, 52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                      ),
                      icon: const Icon(Icons.alarm_rounded, size: 25),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Text(
                      _reminderTime.format(context),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxl),
                FilledButton(
                  onPressed: _save,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(54),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                  ),
                  child: Text(l10n.saveButton),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedTemplate(BuildContext context, HabitTemplate template) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      children: [
        Icon(template.icon, color: colors.primary, size: 26),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Text(
            AppLocalizations.of(context).templateTitle(template),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTemplateTile(
    BuildContext context, {
    required HabitTemplate template,
    required bool isUsed,
    required VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isSelected = _selectedTemplate == template;

    return Material(
      color: isSelected ? colors.primaryContainer : colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Opacity(
          opacity: isUsed ? 0.35 : 1,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm + AppSpacing.xs / 2,
            ),
            child: Row(
              children: [
                Icon(
                  template.icon,
                  size: 21,
                  color: isSelected
                      ? colors.onPrimaryContainer
                      : colors.primary,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    AppLocalizations.of(context).templateTitle(template),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: isSelected
                          ? colors.onPrimaryContainer
                          : colors.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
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
