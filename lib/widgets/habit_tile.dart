import 'package:material_ui/material_ui.dart';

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
  });

  final String title;
  final int index;
  final int currentStreak;
  final bool isCompletedToday;
  final VoidCallback onCompletionToggled;
  final bool isReadOnly;
  final TimeOfDay? reminderTime;
  final VoidCallback onTitleTapped;

  @override
  State<HabitTile> createState() => _HabitTileState();
}

class _HabitTileState extends State<HabitTile> {
  static const List<IconData> _icons = [
    Icons.water_drop_rounded,
    Icons.menu_book_rounded,
    Icons.directions_run_rounded,
    Icons.self_improvement_rounded,
    Icons.fitness_center_rounded,
    Icons.restaurant_rounded,
  ];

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
    final colors = Theme.of(context).colorScheme;
    final isCompleted = widget.isCompletedToday;

    return Material(
      color: colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: widget.onTitleTapped,
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isCompleted
                  ? colors.primary.withValues(alpha: 0.35)
                  : colors.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          child: Row(
            children: [
              _buildHabitIcon(colors),
              const SizedBox(width: 14),
              Expanded(child: _buildHabitDetails(colors)),
              const SizedBox(width: 12),
              _buildCompletionButton(colors),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHabitIcon(ColorScheme colors) {
    final icon = _icons[widget.index % _icons.length];

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: _iconBackground(colors),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(icon, size: 25, color: _iconForeground(colors)),
    );
  }

  Widget _buildHabitDetails(ColorScheme colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: colors.onSurface,
            decoration: widget.isCompletedToday
                ? TextDecoration.lineThrough
                : null,
            decorationColor: colors.onSurfaceVariant,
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
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: colors.onSurfaceVariant),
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
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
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

  Widget _buildCompletionButton(ColorScheme colors) {
    final isCompleted = widget.isCompletedToday;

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
              color: isCompleted ? colors.primary : Colors.transparent,
              border: Border.all(
                color: isCompleted ? colors.primary : colors.outline,
                width: 1.8,
              ),
            ),
            child: isCompleted
                ? Icon(Icons.check_rounded, size: 19, color: colors.onPrimary)
                : null,
          ),
        ),
      ),
    );
  }
}
