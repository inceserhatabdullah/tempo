import 'package:material_ui/material_ui.dart';
import 'package:tempo/l10n/app_localizations.dart';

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
  final TimeOfDay reminderTime;
  final VoidCallback onTitleTapped;

  @override
  State<HabitTile> createState() => _HabitTileState();
}

class _HabitTileState extends State<HabitTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _growthController;

  bool get _nodeOnLeft => widget.index.isEven;

  @override
  void initState() {
    super.initState();

    _growthController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
      value: widget.isCompletedToday ? 1 : 0,
    );
  }

  @override
  void didUpdateWidget(covariant HabitTile oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.isCompletedToday != widget.isCompletedToday) {
      if (widget.isCompletedToday) {
        _growthController.forward(from: 0);
      } else {
        _growthController.reverse(from: 1);
      }
    }
  }

  @override
  void dispose() {
    _growthController.dispose();
    super.dispose();
  }

  Widget _buildText(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final titleStyle = theme.textTheme.titleMedium?.copyWith(
      fontSize: 16,
      height: 1.3,
      fontWeight: FontWeight.w600,
      color: widget.isCompletedToday
          ? colors.onSurfaceVariant
          : colors.onSurface,
      decoration: widget.isCompletedToday
          ? TextDecoration.lineThrough
          : TextDecoration.none,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: _nodeOnLeft
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.end,
      children: [
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: widget.onTitleTapped,
                child: Text(
                  widget.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: _nodeOnLeft ? TextAlign.start : TextAlign.end,
                  softWrap: true,
                  style: titleStyle,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.schedule, size: 13, color: colors.onSurfaceVariant),
            const SizedBox(width: 5),
            Text(
              widget.reminderTime.format(context),
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 12,
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildNode(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final localizations = AppLocalizations.of(context);

    final backgroundColor = widget.isCompletedToday
        ? colors.primaryContainer
        : colors.surface;

    final borderColor = widget.isCompletedToday
        ? colors.primary
        : colors.outlineVariant;

    final leafColor = widget.isCompletedToday
        ? colors.primary
        : colors.secondary;

    return Semantics(
      button: !widget.isReadOnly,
      label: widget.title,
      value: widget.isCompletedToday
          ? localizations.habitCompleted
          : localizations.habitNotCompleted,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.isReadOnly ? null : widget.onCompletionToggled,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: backgroundColor,
                border: Border.all(
                  color: borderColor,
                  width: widget.isCompletedToday ? 1.8 : 1.4,
                ),
              ),
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  AnimatedBuilder(
                    animation: _growthController,
                    builder: (context, child) {
                      return CustomPaint(
                        size: const Size(32, 32),
                        painter: _PlantPainter(
                          growthProgress: _growthController.value,
                          leafColor: leafColor,
                          stemColor: colors.onSurfaceVariant,
                        ),
                      );
                    },
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: IgnorePointer(
                      child: AnimatedScale(
                        scale: widget.isCompletedToday ? 1 : 0,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOutBack,
                        child: AnimatedOpacity(
                          opacity: widget.isCompletedToday ? 1 : 0,
                          duration: const Duration(milliseconds: 200),
                          child: Container(
                            width: 15,
                            height: 15,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: colors.primary,
                              border: Border.all(
                                color: colors.surface,
                                width: 1.5,
                              ),
                            ),
                            child: Icon(
                              Icons.check,
                              size: 10,
                              color: colors.onPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        const nodeSize = 48.0;
        const textGap = 20.0;

        final nodeCenterX = width * (_nodeOnLeft ? 0.34 : 0.66);

        final textLeft = _nodeOnLeft
            ? nodeCenterX + nodeSize / 2 + textGap
            : 8.0;

        final textRight = _nodeOnLeft
            ? 8.0
            : width - nodeCenterX + nodeSize / 2 + textGap;

        return SizedBox.expand(
          child: Stack(
            children: [
              Positioned(
                left: nodeCenterX - nodeSize / 2,
                top: 0,
                bottom: 0,
                width: nodeSize,
                child: Center(child: _buildNode(context)),
              ),
              Positioned(
                left: textLeft,
                right: textRight,
                top: 12,
                bottom: 12,
                child: Center(child: _buildText(context)),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PlantPainter extends CustomPainter {
  const _PlantPainter({
    required this.growthProgress,
    required this.leafColor,
    required this.stemColor,
  });

  final double growthProgress;
  final Color leafColor;
  final Color stemColor;

  void _drawLeaf(
    Canvas canvas, {
    required Offset center,
    required double angle,
    required double width,
    required double height,
    double growth = 1,
  }) {
    if (growth <= 0) return;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    canvas.scale(growth);

    final leaf = Path()
      ..moveTo(-width / 2, 0)
      ..cubicTo(
        -width * 0.15,
        -height * 0.7,
        width * 0.25,
        -height * 0.7,
        width / 2,
        0,
      )
      ..cubicTo(
        width * 0.2,
        height * 0.7,
        -width * 0.15,
        height * 0.7,
        -width / 2,
        0,
      )
      ..close();

    canvas.drawPath(
      leaf,
      Paint()
        ..color = leafColor.withValues(alpha: growth.clamp(0.0, 1.0))
        ..style = PaintingStyle.fill,
    );

    canvas.drawLine(
      Offset(-width * 0.35, 0),
      Offset(width * 0.35, 0),
      Paint()
        ..color = stemColor.withValues(alpha: 0.4 * growth.clamp(0.0, 1.0))
        ..strokeWidth = 0.65
        ..strokeCap = StrokeCap.round,
    );

    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final progress = growthProgress.clamp(0.0, 1.0);

    final stemPaint = Paint()
      ..color = stemColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    final stem = Path()
      ..moveTo(centerX, size.height - 3)
      ..cubicTo(
        centerX - 2,
        size.height * 0.72,
        centerX + 3,
        size.height * 0.42,
        centerX + 1,
        size.height * 0.17,
      );

    canvas.drawPath(stem, stemPaint);

    _drawLeaf(
      canvas,
      center: Offset(centerX - 5, size.height * 0.65),
      angle: 2.8,
      width: 13,
      height: 8,
    );

    _drawLeaf(
      canvas,
      center: Offset(centerX + 5, size.height * 0.46),
      angle: -0.5,
      width: 14,
      height: 8,
    );

    final upperLeafProgress = Curves.easeOutBack.transform(
      (progress / 0.65).clamp(0.0, 1.0),
    );

    _drawLeaf(
      canvas,
      center: Offset(centerX + 1, size.height * 0.2),
      angle: -1.1,
      width: 13,
      height: 8,
      growth: upperLeafProgress,
    );

    final lowerLeafProgress = Curves.easeOutBack.transform(
      ((progress - 0.3) / 0.7).clamp(0.0, 1.0),
    );

    _drawLeaf(
      canvas,
      center: Offset(centerX - 5, size.height * 0.36),
      angle: 2.8,
      width: 10,
      height: 6,
      growth: lowerLeafProgress,
    );

    canvas.drawLine(
      Offset(centerX - 8, size.height - 3),
      Offset(centerX + 8, size.height - 3),
      Paint()
        ..color = stemColor.withValues(alpha: .55)
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _PlantPainter oldDelegate) {
    return oldDelegate.growthProgress != growthProgress ||
        oldDelegate.leafColor != leafColor ||
        oldDelegate.stemColor != stemColor;
  }
}
