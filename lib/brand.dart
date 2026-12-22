import 'package:macocalc/material.dart';

const ink = Color(0xff101828),
    cyan = Color(0xff36d6c3),
    teal = Color(0xff14b8a6);

class Brand extends StatelessWidget {
  const Brand({super.key});
  @override
  Widget build(BuildContext context) => const FittedBox(
    fit: BoxFit.scaleDown,
    alignment: Alignment.centerLeft,
    child: Row(
      children: [
        CustomPaint(size: Size.square(48), painter: _Mark()),
        SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'MACOCALC',
              style: TextStyle(
                fontSize: 19,
                letterSpacing: 2,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              'BY MACO PRIME VENTURES LTD',
              style: TextStyle(
                fontSize: 9,
                letterSpacing: .55,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class _Mark extends CustomPainter {
  const _Mark();
  @override
  void paint(Canvas c, Size size) {
    c.scale(size.width / 108);
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 108, 108),
        const Radius.circular(28),
      ),
      Paint()..color = ink,
    );
    c.drawPath(
      Path()
        ..moveTo(24, 78)
        ..lineTo(24, 30)
        ..lineTo(34, 30)
        ..lineTo(54, 52)
        ..lineTo(74, 30)
        ..lineTo(84, 30)
        ..lineTo(84, 78)
        ..lineTo(73, 78)
        ..lineTo(73, 47)
        ..lineTo(54, 68)
        ..lineTo(35, 47)
        ..lineTo(35, 78)
        ..close(),
      Paint()..color = cyan,
    );
    for (final y in [28.0, 37.0]) {
      c.drawRect(Rect.fromLTWH(46, y, 16, 5), Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(_Mark old) => false;
}
