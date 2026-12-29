import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tempo/enums/habit_template.dart';
import 'package:tempo/l10n/app_localizations.dart';
import 'package:tempo/models/habit.dart';
import 'package:tempo/notifiers/habit_notifiers.dart';
import 'package:tempo/providers/habit_providers.dart';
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

  int get _reminderMinutes => _reminderTime.hour * 60 + _reminderTime.minute;

  bool get _isEditing => widget.habit != null;
  bool get _isTemplateHabit => widget.habit?.templateKey != null;

  List<int> targetDays = const [1, 2, 3, 4, 5, 6, 7];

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
  }

  Future<void> _save() {
    final title = _titleController.text.trim();
    if (title.isEmpty) return Future.value();

    final habit = widget.habit;
    return habit == null
        ? _addHabit(title: title)
        : _updateHabit(habit, title: title);
  }

  Future<void> _updateHabit(Habit habit, {required String title}) async {
    final notifier = ref.read(habitProviderNotifier.notifier);
    final navigator = Navigator.of(context);

    await notifier.updateHabit(
      habit,
      title: title,
      reminderMinutes: _reminderMinutes,
    );

    navigator.pop();
  }

  Future<void> _addTemplate(HabitTemplate template, String title) {
    return _addHabit(title: title, templateKey: template.name);
  }

  Future<void> _addHabit({required String title, String? templateKey}) async {
    final notifier = ref.read(habitProviderNotifier.notifier);
    final navigator = Navigator.of(context);

    await notifier.addHabit(
      title: title,
      targetDays: targetDays,
      reminderMinutes: _reminderMinutes,
      templateKey: templateKey,
    );

    navigator.pop();
  }

  Future<void> _pickReminderTime() async {
    final picked = await showAppTimePicker(
      context: context,
      initialTime: _reminderTime,
    );

    if (picked == null || !mounted) return;

    setState(() {
      _reminderTime = picked;
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final usedKeys = (ref.watch(activeHabitsProvider).value ?? const [])
        .map((habit) => habit.templateKey)
        .toSet();

    return Material(
      color: colors.surface,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _isEditing
                    ? localizations.editHabitTitle
                    : localizations.addHabitTitle,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 16),

              if (_isTemplateHabit) ...[
                Text(
                  localizations.templateTitle(
                    HabitTemplate.values.byName(widget.habit!.templateKey!),
                  ),
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
              ],

              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.schedule, color: colors.primary),
                title: Text(localizations.reminderTimeLabel),
                trailing: Text(
                  _reminderTime.format(context),
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: _pickReminderTime,
              ),
              const SizedBox(height: 16),

              if (!_isEditing) ...[
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final template in HabitTemplate.values)
                      ActionChip(
                        label: Text(localizations.templateTitle(template)),
                        onPressed: usedKeys.contains(template.name)
                            ? null
                            : () => _addTemplate(
                                template,
                                localizations.templateTitle(template),
                              ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
              ],

              if (!_isTemplateHabit) ...[
                TextField(
                  controller: _titleController,
                  autofocus: !_isEditing,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _save(),
                  decoration: InputDecoration(
                    labelText: localizations.habitNameLabel,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              FilledButton(
                onPressed: _save,
                child: Text(localizations.saveButton),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
