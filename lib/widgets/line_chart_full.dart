import 'package:cts_frontend_user/models/latest_assessment.dart';
import 'package:flutter/material.dart';

class ResultFullLineChart extends StatefulWidget {
  final List<LatestAssessment> results;

  const ResultFullLineChart({super.key, required this.results});

  @override
  State<ResultFullLineChart> createState() => _ResultFullLineChartState();
}

class _ResultFullLineChartState extends State<ResultFullLineChart> {
  final ScrollController _scrollController = ScrollController();

  static const int visibleCount = 4;
  static const double yAxisWidth = 36;
  static const double rightPadding = 18;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToLatest();
    });
  }

  @override
  void didUpdateWidget(covariant ResultFullLineChart oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.results.length != widget.results.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToLatest();
      });
    }
  }

  void _scrollToLatest() {
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final allPoints = widget.results.asMap().entries.map((entry) {
      final index = entry.key;
      final item = entry.value;

      return ResultPoint(
        attempt: index + 1,
        time: item.time,
        score: (item.score ?? 0).toDouble(),
        order: index,
      );
    }).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final visiblePlotWidth = constraints.maxWidth - yAxisWidth;

        final pointGap = (visiblePlotWidth - rightPadding) / (visibleCount - 1);

        final chartWidth = allPoints.length <= visibleCount
            ? visiblePlotWidth
            : pointGap * (allPoints.length - 1) + rightPadding;

        return Row(
          children: [
            SizedBox(
              width: yAxisWidth,
              height: constraints.maxHeight,
              child: CustomPaint(painter: ResultYAxisPainter()),
            ),
            Expanded(
              child: ClipRect(
                child: SingleChildScrollView(
                  controller: _scrollController,
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: SizedBox(
                    width: chartWidth,
                    height: constraints.maxHeight,
                    child: CustomPaint(
                      painter: ResultChartPainter(
                        points: allPoints,
                        pointGap: pointGap,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class ResultPoint {
  final int attempt;
  final String time;
  final double score;
  final int order;

  ResultPoint({
    required this.attempt,
    required this.time,
    required this.score,
    required this.order,
  });
}

class ResultYAxisPainter extends CustomPainter {
  static const double topPadding = 28;
  static const double bottomPadding = 44;

  @override
  void paint(Canvas canvas, Size size) {
    final chartHeight = size.height - topPadding - bottomPadding;

    final axisPaint = Paint()
      ..color = Colors.grey.withOpacity(0.35)
      ..strokeWidth = 1;

    final yMarks = [0, 20, 40, 60, 80, 100];

    for (final value in yMarks) {
      final y = topPadding + chartHeight * (1 - value / 100);

      _drawText(
        canvas,
        text: value.toString(),
        offset: Offset(4, y - 7),
        color: Colors.grey,
        fontSize: 9,
        fontWeight: FontWeight.w500,
      );
    }

    canvas.drawLine(
      Offset(size.width - 1, topPadding),
      Offset(size.width - 1, topPadding + chartHeight),
      axisPaint,
    );
  }

  void _drawText(
    Canvas canvas, {
    required String text,
    required Offset offset,
    required Color color,
    required double fontSize,
    FontWeight fontWeight = FontWeight.normal,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: fontWeight,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant ResultYAxisPainter oldDelegate) => false;
}

class ResultChartPainter extends CustomPainter {
  final List<ResultPoint> points;
  final double pointGap;

  ResultChartPainter({required this.points, required this.pointGap});

  static const double topPadding = 28;
  static const double bottomPadding = 44;
  static const double rightPadding = 18;

  String riskLabel(double score) {
    if (score <= 19) return 'Bình thường';
    if (score <= 38) return 'Nhẹ';
    if (score <= 57) return 'Trung bình';
    if (score <= 76) return 'Nặng';
    return 'Rất nặng';
  }

  Color riskColor(double score) {
    if (score <= 19) return const Color(0xFF35C96E);
    if (score <= 38) return const Color(0xFFFFC107);
    if (score <= 57) return const Color(0xFFFF9800);
    if (score <= 76) return const Color(0xFFE53935);
    return const Color(0xFF795548);
  }

  String formatDate(String value) {
    final clean = value.trim();

    if (clean.isEmpty) return "";

    final datePart = clean.split(" ").first;

    return datePart.replaceAll("-", "/");
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    final chartHeight = size.height - topPadding - bottomPadding;
    final chartWidth = size.width - rightPadding;

    final axisPaint = Paint()
      ..color = Colors.grey.withOpacity(0.35)
      ..strokeWidth = 1;

    final gridPaint = Paint()
      ..color = Colors.grey.withOpacity(0.18)
      ..strokeWidth = 1;

    final yMarks = [0, 20, 40, 60, 80, 100];

    for (final value in yMarks) {
      final y = topPadding + chartHeight * (1 - value / 100);

      canvas.drawLine(Offset(0, y), Offset(chartWidth, y), gridPaint);
    }

    canvas.drawLine(
      Offset(0, topPadding + chartHeight),
      Offset(chartWidth, topPadding + chartHeight),
      axisPaint,
    );

    final offsets = <Offset>[];

    for (int i = 0; i < points.length; i++) {
      final point = points[i];

      final x = points.length == 1 ? chartWidth / 2 : pointGap * i;

      final safeScore = point.score.clamp(0, 100);
      final y = topPadding + chartHeight * (1 - safeScore / 100);

      offsets.add(Offset(x, y));
    }

    for (int i = 0; i < offsets.length - 1; i++) {
      final linePaint = Paint()
        ..color = const Color(0xFF35C96E)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round;

      canvas.drawLine(offsets[i], offsets[i + 1], linePaint);
    }

    for (int i = 0; i < points.length; i++) {
      final point = points[i];
      final offset = offsets[i];
      final color = riskColor(point.score);

      final circlePaint = Paint()..color = color;

      final borderPaint = Paint()
        ..color = Colors.white
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke;

      canvas.drawCircle(offset, 7, circlePaint);
      canvas.drawCircle(offset, 7, borderPaint);

      _drawCenteredText(
        canvas,
        text: riskLabel(point.score),
        centerX: offset.dx,
        y: offset.dy - 22,
        maxWidth: size.width,
        color: color,
        fontSize: 9,
        fontWeight: FontWeight.bold,
      );

      _drawCenteredText(
        canvas,
        text: 'Lần ${point.attempt}',
        centerX: offset.dx,
        y: topPadding + chartHeight + 8,
        maxWidth: size.width,
        color: const Color(0xFF5B6472),
        fontSize: 11,
        fontWeight: FontWeight.bold,
      );

      _drawCenteredText(
        canvas,
        text: formatDate(point.time),
        centerX: offset.dx,
        y: topPadding + chartHeight + 24,
        maxWidth: size.width,
        color: const Color(0xFF8A94A6),
        fontSize: 11,
        fontWeight: FontWeight.w500,
      );
    }
  }

  void _drawCenteredText(
    Canvas canvas, {
    required String text,
    required double centerX,
    required double y,
    required double maxWidth,
    required Color color,
    required double fontSize,
    FontWeight fontWeight = FontWeight.normal,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: fontWeight,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();

    double x = centerX - painter.width / 2;

    if (x < 0) x = 0;
    if (x + painter.width > maxWidth) {
      x = maxWidth - painter.width;
    }

    painter.paint(canvas, Offset(x, y));
  }

  @override
  bool shouldRepaint(covariant ResultChartPainter oldDelegate) {
    return oldDelegate.points != points || oldDelegate.pointGap != pointGap;
  }
}
