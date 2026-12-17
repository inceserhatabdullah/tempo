import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

/// Opens a wheel style time picker in a bottom sheet.
/// Returns null if the user cancels.
Future<TimeOfDay?> showAppTimePicker({
  required BuildContext context,
  required TimeOfDay initialTime,
}) {
  var selectedTime = initialTime;

  return showModalBottomSheet<TimeOfDay>(
    context: context,
    builder: (sheetContext) {
      final localizations = MaterialLocalizations.of(sheetContext);

      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(sheetContext),
                    child: Text(localizations.cancelButtonLabel),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(sheetContext, selectedTime),
                    child: Text(localizations.okButtonLabel),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 216,
              child: CupertinoTheme(
                data: CupertinoThemeData(
                  brightness: Theme.of(sheetContext).brightness,
                ),
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.time,
                  use24hFormat: MediaQuery.alwaysUse24HourFormatOf(
                    sheetContext,
                  ),
                  // Only the time part of this date is used.
                  initialDateTime: DateTime(
                    2000,
                    1,
                    1,
                    initialTime.hour,
                    initialTime.minute,
                  ),
                  onDateTimeChanged: (dateTime) =>
                      selectedTime = TimeOfDay.fromDateTime(dateTime),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}
