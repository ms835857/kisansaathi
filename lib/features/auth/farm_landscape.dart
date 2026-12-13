import 'package:flutter/material.dart';

import '../../core/farm_ui.dart';

class FarmLandscape extends StatelessWidget {
  const FarmLandscape({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 134,
    width: double.infinity,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: const CustomPaint(painter: _LandscapePainter()),
    ),
  );
}

class _LandscapePainter extends CustomPainter {
  const _LandscapePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..color = forest;
    canvas.drawRect(Offset.zero & size, fill);
    canvas.drawCircle(Offset(size.width * .78, 44), 26, fill..color = lime);
    canvas.drawOval(
      Rect.fromLTWH(-40, 50, size.width + 90, 130),
      fill..color = const Color(0xff45664d),
    );
    canvas.drawOval(
      Rect.fromLTWH(-50, 69, size.width + 110, 122),
      fill..color = const Color(0xff68835a),
    );
    canvas.drawOval(
      Rect.fromLTWH(36, 79, size.width + 65, 125),
      fill..color = const Color(0xff284d3c),
    );
    final furrow = Paint()
      ..color = const Color(0xff75956c)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var i = 0; i < 4; i++) {
      canvas.drawOval(
        Rect.fromLTWH(48, 88.0 + i * 13, size.width + 55, 70),
        furrow,
      );
    }
  }

  @override
  bool shouldRepaint(_LandscapePainter oldDelegate) => false;
}
