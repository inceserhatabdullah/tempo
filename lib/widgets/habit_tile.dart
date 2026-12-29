import 'package:material_ui/material_ui.dart';
import 'package:tempo/theme/app_theme_extension.dart';
import 'package:tempo/theme/app_radius.dart';

class HabitTile extends StatefulWidget {
  const HabitTile({
    super.key,
    required this.title,
    required this.index,
    required this.currentStreak,
    required this.isCompletedToday,
    required this.onCompletionToggled,
    required this.isReadOnly,
    required this.reminderTime,
    required this.onTitleTapped,
    required this.icon,
  });

  final String title;
  final int index;
  final int currentStreak;
  final bool isCompletedToday;
  final VoidCallback onCompletionToggled;
  final bool isReadOnly;
  final TimeOfDay? reminderTime;
  final VoidCallback onTitleTapped;
  final IconData icon;

  @override
  State<HabitTile> createState() => _HabitTileState();
}

class _HabitTileState extends State<HabitTile> {
  Color _iconBackground(ColorScheme colors) {
    final backgrounds = [
      colors.primaryContainer,
      colors.secondaryContainer,
      colors.tertiaryContainer,
      colors.surfaceContainerHighest,
    ];

    return backgrounds[widget.index % backgrounds.length];
  }

  Color _iconForeground(ColorScheme colors) {
    final foregrounds = [
      colors.onPrimaryContainer,
      colors.onSecondaryContainer,
      colors.onTertiaryContainer,
      colors.onSurface,
    ];

    return foregrounds[widget.index % foregrounds.length];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final appColors = theme.extension<AppThemeExtension>()!;
    final isCompleted = widget.isCompletedToday;

    return Material(
      color: colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: InkWell(
        onTap: widget.onTitleTapped,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(
              color: isCompleted
                  ? appColors.calendarCompleted.withValues(alpha: 0.45)
                  : colors.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          child: Row(
            children: [
              _buildHabitIcon(colors),
              const SizedBox(width: 14),
              Expanded(child: _buildHabitDetails(colors)),
              const SizedBox(width: 12),
              _buildCompletionButton(colors, appColors),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHabitIcon(ColorScheme colors) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: _iconBackground(colors),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Icon(widget.icon, size: 25, color: _iconForeground(colors)),
    );
  }

  Widget _buildHabitDetails(ColorScheme colors) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: colors.onSurface,
          ),
        ),
        if (widget.reminderTime != null) ...[
          const SizedBox(height: 5),
          Row(
            children: [
              Icon(
                Icons.notifications_none_rounded,
                size: 15,
                color: colors.onSurfaceVariant,
              ),
              const SizedBox(width: 5),
              Text(
                widget.reminderTime!.format(context),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
        if (widget.currentStreak > 0) ...[
          const SizedBox(height: 5),
          Row(
            children: [
              Icon(
                Icons.local_fire_department_rounded,
                size: 15,
                color: colors.tertiary,
              ),
              const SizedBox(width: 4),
              Text(
                '${widget.currentStreak}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildCompletionButton(
    ColorScheme colors,
    AppThemeExtension appColors,
  ) {
    final isCompleted = widget.isCompletedToday;
    final completedColor = appColors.calendarCompleted;

    return Semantics(
      button: true,
      label: isCompleted ? 'Completed' : 'Mark as completed',
      child: IconButton(
        onPressed: widget.isReadOnly ? null : widget.onCompletionToggled,
        tooltip: isCompleted ? 'Completed' : 'Mark as completed',
        icon: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          transitionBuilder: (child, animation) {
            return ScaleTransition(scale: animation, child: child);
          },
          child: Container(
            key: ValueKey(isCompleted),
            width: 29,
            height: 29,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isCompleted ? completedColor : Colors.transparent,
              border: Border.all(
                color: isCompleted ? completedColor : colors.outline,
                width: 1.8,
              ),
            ),
            child: isCompleted
                ? Icon(
                    Icons.check_rounded,
                    size: 19,
                    color: appColors.calendarCompletedForeground,
                  )
                : null,
          ),
        ),
      ),
    );
  }
}
