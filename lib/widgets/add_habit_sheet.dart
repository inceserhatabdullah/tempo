import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tempo/enums/habit_template.dart';
import 'package:tempo/l10n/app_localizations.dart';
import 'package:tempo/providers/habit_provider.dart';
import 'package:tempo/models/habit.dart';
import 'package:tempo/widgets/habit_template_title.dart';

class AddHabitSheet extends ConsumerStatefulWidget {
  const AddHabitSheet({super.key});

  @override
  ConsumerState<AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends ConsumerState<AddHabitSheet> {
  final _titleController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _save() {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;

    ref
        .read(habitProvider.notifier)
        .addHabit(title: title, targetDays: targetDays);
    Navigator.of(context).pop();
  }

  void _addTemplate(HabitTemplate template, String title) {
    ref
        .read(habitProvider.notifier)
        .addHabit(
          title: title,
          targetDays: targetDays,
          templateKey: template.name,
        );

    Navigator.of(context).pop();
  }

  List<int> get targetDays => const [1, 2, 3, 4, 5, 6, 7];

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final usedKeys = ref
        .watch(habitProvider)
        .habits
        .where((habit) => !habit.isArchived)
        .map((habit) => habit.templateKey)
        .toSet();

    return Padding(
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
              localizations.addHabitTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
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
            TextField(
              controller: _titleController,
              autofocus: true,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _save(),
              decoration: InputDecoration(
                labelText: localizations.habitNameLabel,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: _save, child: Text(localizations.saveButton)),
          ],
        ),
      ),
    );
  }
}
