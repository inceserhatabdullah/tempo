import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:tempo/l10n/app_localizations.dart';
import 'package:tempo/theme/app_radius.dart';
import 'package:tempo/theme/app_spacing.dart';

class CircularDurationPicker extends StatefulWidget {
  const CircularDurationPicker({
    super.key,
    required this.initialMinutes,
    required this.title,
    required this.minimumMinutes,
    this.maximumMinutes = 1440,
    this.stepMinutes = 5,
  }) : assert(minimumMinutes >= 0),
       assert(maximumMinutes > minimumMinutes),
       assert(stepMinutes > 0);

  final int initialMinutes;
  final String title;
  final int minimumMinutes;
  final int maximumMinutes;
  final int stepMinutes;

  static Future<int?> show({
    required BuildContext context,
    required int initialMinutes,
    required String title,
    required int minimumMinutes,
    int maximumMinutes = 1440,
    int stepMinutes = 5,
  }) {
    return showDialog<int>(
      context: context,
      builder: (dialogContext) {
        final colors = Theme.of(dialogContext).colorScheme;

        return Dialog(
          backgroundColor: colors.surface,
          insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.xl),
          ),
          child: CircularDurationPicker(
            initialMinutes: initialMinutes,
            title: title,
            minimumMinutes: minimumMinutes,
            maximumMinutes: maximumMinutes,
            stepMinutes: stepMinutes,
          ),
        );
      },
    );
  }

  @override
  State<CircularDurationPicker> createState() => _CircularDurationPickerState();
}

class _CircularDurationPickerState extends State<CircularDurationPicker> {
  late int _minutes;

  @override
  void initState() {
    super.initState();
    _minutes = _snap(widget.initialMinutes);
  }

  int _snap(int value) {
    final clamped = value.clamp(widget.minimumMinutes, widget.maximumMinutes);

    final steps = ((clamped - widget.minimumMinutes) / widget.stepMinutes)
        .round();

    return (widget.minimumMinutes + steps * widget.stepMinutes).clamp(
      widget.minimumMinutes,
      widget.maximumMinutes,
    );
  }

  void _updateFromPosition(Offset localPosition, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final delta = localPosition - center;

    final distance = delta.distance;
    final radius = math.min(size.width, size.height) / 2;

    if (distance < radius * 0.48) return;

    var angle = math.atan2(delta.dy, delta.dx) + math.pi / 2;
    angle %= math.pi * 2;

    if (angle < 0) angle += math.pi * 2;

    final progress = angle / (math.pi * 2);
    final range = widget.maximumMinutes - widget.minimumMinutes;

    final rawValue = widget.minimumMinutes + progress * range;
    final nextValue = _snap(rawValue.round());

    if (nextValue != _minutes) {
      setState(() => _minutes = nextValue);
    }
  }

  void _adjustDuration(int direction) {
    final nextValue = _snap(_minutes + direction * widget.stepMinutes);

    if (nextValue != _minutes) {
      setState(() => _minutes = nextValue);
    }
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

    final range = widget.maximumMinutes - widget.minimumMinutes;
    final progress = (_minutes - widget.minimumMinutes) / range;

    final formattedDuration = _formatDuration(l10n, _minutes);

    return Padding(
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
          const SizedBox(height: 28),
          Semantics(
            slider: true,
            label: widget.title,
            value: formattedDuration,
            increasedValue: _formatDuration(
              l10n,
              _snap(_minutes + widget.stepMinutes),
            ),
            decreasedValue: _formatDuration(
              l10n,
              _snap(_minutes - widget.stepMinutes),
            ),
            onIncrease: () => _adjustDuration(1),
            onDecrease: () => _adjustDuration(-1),
            child: ExcludeSemantics(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final diameter = math.min(constraints.maxWidth, 260.0);

                  return SizedBox(
                    width: diameter,
                    height: diameter,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onPanStart: (details) => _updateFromPosition(
                        details.localPosition,
                        Size(diameter, diameter),
                      ),
                      onPanUpdate: (details) => _updateFromPosition(
                        details.localPosition,
                        Size(diameter, diameter),
                      ),
                      onTapDown: (details) => _updateFromPosition(
                        details.localPosition,
                        Size(diameter, diameter),
                      ),
                      child: CustomPaint(
                        painter: _CircularDurationPainter(
                          progress: progress,
                          primaryColor: colors.primary,
                          trackColor: colors.outlineVariant.withValues(
                            alpha: 0.65,
                          ),
                          thumbColor: colors.primary,
                          thumbCenterColor: colors.onPrimary,
                          faceColor: colors.surfaceContainerLow,
                          textColor: colors.onSurfaceVariant,
                        ),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.access_time_rounded,
                                size: 27,
                                color: colors.primary,
                              ),
                              const SizedBox(height: AppSpacing.sm + 4),
                              Text(
                                formattedDuration,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: colors.onSurface,
                                  letterSpacing: -0.6,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 28),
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
                _formatDuration(l10n, widget.maximumMinutes),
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
                  onPressed: () => Navigator.of(context).pop(_minutes),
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
    );
  }
}

class _CircularDurationPainter extends CustomPainter {
  const _CircularDurationPainter({
    required this.progress,
    required this.primaryColor,
    required this.trackColor,
    required this.thumbColor,
    required this.thumbCenterColor,
    required this.faceColor,
    required this.textColor,
  });

  final double progress;
  final Color primaryColor;
  final Color trackColor;
  final Color thumbColor;
  final Color thumbCenterColor;
  final Color faceColor;
  final Color textColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 16;

    const startAngle = -math.pi / 2;
    const strokeWidth = 17.0;

    final sweepAngle = math.pi * 2 * progress;

    canvas.drawCircle(center, radius - 13, Paint()..color = faceColor);

    canvas.drawCircle(
      center,
      radius + 8,
      Paint()
        ..color = trackColor.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    final progressPaint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      progressPaint,
    );

    for (int i = 0; i < 60; i++) {
      final angle = startAngle + (math.pi * 2 * i / 60);
      final isMajor = i % 5 == 0;

      final outerRadius = radius - 27;
      final innerRadius = outerRadius - (isMajor ? 9 : 4);

      final start = Offset(
        center.dx + innerRadius * math.cos(angle),
        center.dy + innerRadius * math.sin(angle),
      );

      final end = Offset(
        center.dx + outerRadius * math.cos(angle),
        center.dy + outerRadius * math.sin(angle),
      );

      canvas.drawLine(
        start,
        end,
        Paint()
          ..color = textColor.withValues(alpha: isMajor ? 0.65 : 0.22)
          ..strokeWidth = isMajor ? 2 : 1
          ..strokeCap = StrokeCap.round,
      );
    }

    final thumbAngle = startAngle + sweepAngle;

    final thumbPosition = Offset(
      center.dx + radius * math.cos(thumbAngle),
      center.dy + radius * math.sin(thumbAngle),
    );

    canvas.drawCircle(
      thumbPosition,
      16,
      Paint()..color = primaryColor.withValues(alpha: 0.18),
    );

    canvas.drawCircle(
      thumbPosition,
      11,
      Paint()
        ..color = thumbColor
        ..style = PaintingStyle.fill,
    );

    canvas.drawCircle(thumbPosition, 5, Paint()..color = thumbCenterColor);
  }

  @override
  bool shouldRepaint(covariant _CircularDurationPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.thumbColor != thumbColor ||
        oldDelegate.thumbCenterColor != thumbCenterColor ||
        oldDelegate.faceColor != faceColor ||
        oldDelegate.textColor != textColor;
  }
}
