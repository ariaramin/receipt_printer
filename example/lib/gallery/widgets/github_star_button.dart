import 'package:flutter/material.dart';

import '../services/github_stars_service.dart';

class GitHubIconPainter extends CustomPainter {
  const GitHubIconPainter({this.color = Colors.white});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final scaleX = size.width / 16.0;
    final scaleY = size.height / 16.0;

    canvas.scale(scaleX, scaleY);

    // Official 16x16 GitHub Octocat / Mark Path
    final path = Path()
      ..moveTo(8, 0)
      ..cubicTo(3.58, 0, 0, 3.58, 0, 8)
      ..cubicTo(0, 11.54, 1.92, 14.62, 4.58, 15.5)
      ..cubicTo(4.98, 15.58, 5.12, 15.32, 5.12, 15.1)
      ..cubicTo(5.12, 14.92, 5.12, 14.36, 5.12, 13.68)
      ..cubicTo(3.12, 14.12, 2.7, 12.72, 2.7, 12.72)
      ..cubicTo(2.38, 11.9, 1.92, 11.68, 1.92, 11.68)
      ..cubicTo(1.26, 11.24, 1.98, 11.24, 1.98, 11.24)
      ..cubicTo(2.7, 11.3, 3.08, 12, 3.08, 12)
      ..cubicTo(3.72, 13.1, 4.76, 12.78, 5.18, 12.6)
      ..cubicTo(5.24, 12.14, 5.42, 11.82, 5.62, 11.64)
      ..cubicTo(4.02, 11.46, 2.34, 10.84, 2.34, 8.08)
      ..cubicTo(2.34, 7.3, 2.62, 6.66, 3.08, 6.16)
      ..cubicTo(3, 5.98, 2.76, 5.24, 3.16, 4.26)
      ..cubicTo(3.16, 4.26, 3.76, 4.06, 5.12, 4.98)
      ..cubicTo(5.68, 4.82, 6.28, 4.74, 6.88, 4.74)
      ..cubicTo(7.48, 4.74, 8.08, 4.82, 8.64, 4.98)
      ..cubicTo(10, 4.06, 10.6, 4.26, 10.6, 4.26)
      ..cubicTo(11, 5.24, 10.76, 5.98, 10.68, 6.16)
      ..cubicTo(11.14, 6.66, 11.42, 7.3, 11.42, 8.08)
      ..cubicTo(11.42, 10.86, 9.74, 11.46, 8.14, 11.64)
      ..cubicTo(8.4, 11.86, 8.64, 12.32, 8.64, 13.02)
      ..cubicTo(8.64, 14.04, 8.64, 14.86, 8.64, 15.1)
      ..cubicTo(8.64, 15.32, 8.78, 15.6, 9.18, 15.5)
      ..cubicTo(11.84, 14.62, 13.76, 11.54, 13.76, 8)
      ..cubicTo(13.76, 3.58, 10.18, 0, 5.76, 0)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(GitHubIconPainter oldDelegate) =>
      oldDelegate.color != color;
}

class GitHubStarButton extends StatefulWidget {
  const GitHubStarButton({
    required this.onTap,
    this.compact = false,
    super.key,
  });

  final VoidCallback onTap;
  final bool compact;

  @override
  State<GitHubStarButton> createState() => _GitHubStarButtonState();
}

class _GitHubStarButtonState extends State<GitHubStarButton> {
  @override
  void initState() {
    super.initState();
    GitHubStarsService.instance.fetchStars();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int?>(
      valueListenable: GitHubStarsService.instance.stars,
      builder: (context, starCount, _) {
        final countText = starCount != null
            ? GitHubStarsService.format(starCount)
            : null;

        return Tooltip(
          message: 'Star receipt_printer on GitHub',
          child: Material(
            color: const Color(0xff181717),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
              side: const BorderSide(color: Color(0xff30363d)),
            ),
            child: InkWell(
              onTap: widget.onTap,
              borderRadius: BorderRadius.circular(6),
              hoverColor: Colors.white.withValues(alpha: 0.1),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: widget.compact ? 8 : 11,
                  vertical: widget.compact ? 6 : 7,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomPaint(
                      size: const Size(14, 14),
                      painter: const GitHubIconPainter(color: Colors.white),
                    ),
                    if (!widget.compact) ...[
                      const SizedBox(width: 7),
                      const Text(
                        'GitHub',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                    const SizedBox(width: 7),
                    const Icon(
                      Icons.star_rounded,
                      size: 14,
                      color: Color(0xffeab308),
                    ),
                    if (countText != null) ...[
                      const SizedBox(width: 3),
                      Text(
                        countText,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
