import 'package:material_ui/material_ui.dart';

class HabitPath extends StatelessWidget {
  const HabitPath({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.itemExtent = 150,
    this.itemHeights,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final double itemExtent;
  final List<double>? itemHeights;

  @override
  Widget build(BuildContext context) {
    if (itemCount == 0) return const SizedBox.shrink();

    final heights = itemHeights ?? List<double>.filled(itemCount, itemExtent);

    final offsets = <double>[];
    var totalHeight = 0.0;

    for (final height in heights) {
      offsets.add(totalHeight);
      totalHeight += height;
    }

    return SizedBox(
      height: totalHeight,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _HabitPathPainter(
                heights: heights,
                offsets: offsets,
                edgeColor: Theme.of(context).colorScheme.outlineVariant,
                roadColor: Theme.of(context).colorScheme.surface,
                dashColor: Theme.of(context).colorScheme.outline,
              ),
            ),
          ),
          for (var index = 0; index < itemCount; index++)
            Positioned(
              top: offsets[index],
              left: 0,
              right: 0,
              height: heights[index],
              child: itemBuilder(context, index),
            ),
        ],
      ),
    );
  }
}

class _HabitPathPainter extends CustomPainter {
  const _HabitPathPainter({
    required this.heights,
    required this.offsets,
    required this.edgeColor,
    required this.roadColor,
    required this.dashColor,
  });

  final List<double> heights;
  final List<double> offsets;
  final Color edgeColor;
  final Color roadColor;
  final Color dashColor;

  double _xForIndex(double width, int index) {
    return width * (index.isEven ? 0.34 : 0.66);
  }

  Path _createPath(Size size) {
    final path = Path();

    double centerY(int index) {
      return offsets[index] + heights[index] / 2;
    }

    path.moveTo(_xForIndex(size.width, 0), centerY(0));

    for (var index = 0; index < heights.length - 1; index++) {
      final startX = _xForIndex(size.width, index);
      final endX = _xForIndex(size.width, index + 1);
      final startY = centerY(index);
      final endY = centerY(index + 1);
      final middleY = (startY + endY) / 2;

      path.cubicTo(startX, middleY, endX, middleY, endX, endY);
    }

    return path;
  }

  void _drawDashedPath(Canvas canvas, Path path, Paint paint) {
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;

      while (distance < metric.length) {
        final end = (distance + 8).clamp(0.0, metric.length);

        canvas.drawPath(metric.extractPath(distance, end), paint);

        distance += 15;
      }
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (heights.length < 2) return;

    final path = _createPath(size);

    canvas.drawPath(
      path,
      Paint()
        ..color = edgeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 38
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = roadColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 34
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    _drawDashedPath(
      canvas,
      path,
      Paint()
        ..color = dashColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _HabitPathPainter oldDelegate) {
    return oldDelegate.heights != heights ||
        oldDelegate.offsets != offsets ||
        oldDelegate.edgeColor != edgeColor ||
        oldDelegate.roadColor != roadColor ||
        oldDelegate.dashColor != dashColor;
  }
}
