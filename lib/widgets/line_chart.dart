import 'package:flutter/material.dart';

class ResultLineChart extends StatelessWidget {
  final List<Map<int, Map<String, dynamic>>> results;

  const ResultLineChart({super.key, required this.results});

  @override
  Widget build(BuildContext context) {
    final allPoints = results.expand((item) {
      return item.entries.map((entry) {
        return ResultPoint(
          attempt: entry.key,
          time: entry.value['time'],
          score: (entry.value['score'] as num).toDouble(),
        );
      });
    }).toList()..sort((a, b) => a.attempt.compareTo(b.attempt));

    final points = allPoints.length > 4
        ? allPoints.sublist(allPoints.length - 4)
        : allPoints;

    return CustomPaint(painter: ResultChartPainter(points));
  }
}

class ResultPoint {
  final int attempt;
  final String time;
  final double score;

  ResultPoint({required this.attempt, required this.time, required this.score});
}

class ResultChartPainter extends CustomPainter {
  final List<ResultPoint> points;

  ResultChartPainter(this.points);

  String formatTime(String value) {
    final clean = value.trim();
    if (clean.isEmpty) return "";

    final parts = clean.split(" ");
    if (parts.length < 2) return "";

    final timeParts = parts.last.split(":");
    if (timeParts.length < 2) return "";

    return "${timeParts[0]}:${timeParts[1]}";
  }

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

  String formatDate(String date) {
    return date.replaceAll('-', '/');
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    const double topPadding = 0;
    const double bottomPadding = 44;
    const double leftPadding = 36;
    const double rightPadding = 18;

    final chartWidth = size.width - leftPadding - rightPadding;
    final chartHeight = size.height - topPadding - bottomPadding;

    final axisPaint = Paint()
      ..color = Colors.grey.withOpacity(0.35)
      ..strokeWidth = 1;

    final gridPaint = Paint()
      ..color = Colors.grey.withOpacity(0.18)
      ..strokeWidth = 1;

    // Vẽ mốc trục tung: score
    final yMarks = [0, 20, 40, 60, 80, 100];

    for (final value in yMarks) {
      final y = topPadding + chartHeight * (1 - value / 100);

      canvas.drawLine(
        Offset(leftPadding, y),
        Offset(size.width - rightPadding, y),
        gridPaint,
      );

      drawText(
        canvas,
        text: value.toString(),
        offset: Offset(4, y - 7),
        color: Colors.grey,
        fontSize: 9,
        fontWeight: FontWeight.w500,
      );
    }

    // Trục x và trục y
    canvas.drawLine(
      Offset(leftPadding, topPadding),
      Offset(leftPadding, topPadding + chartHeight),
      axisPaint,
    );

    canvas.drawLine(
      Offset(leftPadding, topPadding + chartHeight),
      Offset(size.width - rightPadding, topPadding + chartHeight),
      axisPaint,
    );

    final offsets = <Offset>[];

    for (int i = 0; i < points.length; i++) {
      final point = points[i];

      final x = points.length == 1
          ? leftPadding + chartWidth / 2
          : leftPadding + chartWidth * i / (points.length - 1);

      final safeScore = point.score.clamp(0, 100);
      final y = topPadding + chartHeight * (1 - safeScore / 100);

      offsets.add(Offset(x, y));
    }

    // Vẽ line, màu theo điểm kế tiếp
    for (int i = 0; i < offsets.length - 1; i++) {
      final linePaint = Paint()
        ..color = const Color(0xFF35C96E)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round;

      canvas.drawLine(offsets[i], offsets[i + 1], linePaint);
    }

    // Vẽ điểm, label nguy cơ, lần và ngày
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

      drawCenteredText(
        canvas,
        text: riskLabel(point.score),
        centerX: offset.dx + 8,
        y: offset.dy - 20,
        maxWidth: size.width,
        color: color,
        fontSize: 9,
        fontWeight: FontWeight.bold,
      );

      // drawCenteredText(
      //   canvas,
      //   text: 'Lần ${point.attempt}',
      //   centerX: offset.dx,
      //   y: topPadding + chartHeight + 8,
      //   maxWidth: size.width,
      //   color: const Color(0xFF5B6472),
      //   fontSize: 11,
      //   fontWeight: FontWeight.bold,
      // );

      drawCenteredText(
        canvas,
        text: formatDate(point.time),
        centerX: offset.dx,
        y: topPadding + chartHeight + 7,
        maxWidth: size.width,
        color: const Color(0xFF8A94A6),
        fontSize: 11,
        fontWeight: FontWeight.w500,
      );
    }
  }

  void drawText(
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

  void drawCenteredText(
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
    return oldDelegate.points != points;
  }
}
