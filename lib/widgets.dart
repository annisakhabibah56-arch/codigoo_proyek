import 'package:flutter/material.dart' hide Text;
import 'i18n.dart';
import 'theme.dart';

/// Ikon robot Codigoo.
class RobotIcon extends StatelessWidget {
  final double size;
  const RobotIcon({super.key, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 0,
            child: Container(
              width: size * 0.12,
              height: size * 0.2,
              decoration: BoxDecoration(
                color: kBlue,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          Positioned(
            top: size * 0.14,
            child: Container(
              width: size,
              height: size * 0.82,
              decoration: BoxDecoration(
                color: kBlue,
                borderRadius: BorderRadius.circular(size * 0.3),
              ),
              child: Center(
                child: Container(
                  width: size * 0.7,
                  height: size * 0.5,
                  decoration: BoxDecoration(
                    color: kNavy,
                    borderRadius: BorderRadius.circular(size * 0.2),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Container(
                        width: size * 0.12,
                        height: size * 0.12,
                        decoration: const BoxDecoration(
                          color: Color(0xFF7EE7FF),
                          shape: BoxShape.circle,
                        ),
                      ),
                      Container(
                        width: size * 0.12,
                        height: size * 0.12,
                        decoration: const BoxDecoration(
                          color: Color(0xFF7EE7FF),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CodigooLogo extends StatelessWidget {
  final double size;
  final bool tagline;
  const CodigooLogo({super.key, this.size = 40, this.tagline = true});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        RobotIcon(size: size),
        const SizedBox(width: 10),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RichText(
              text: TextSpan(
                style: TextStyle(
                  fontSize: size * 0.65,
                  fontWeight: FontWeight.w900,
                  height: 1,
                ),
                children: const [
                  TextSpan(text: 'Codi', style: TextStyle(color: kBlue)),
                  TextSpan(text: 'goo', style: TextStyle(color: kOrange)),
                ],
              ),
            ),
            if (tagline)
              Text(
                'Learn to Code, Shape Your Future',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: muted(context),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Ikon dino kecil (dekorasi).
class DinoIcon extends StatelessWidget {
  final double size;
  final Color color;
  const DinoIcon({super.key, this.size = 48, this.color = const Color(0xFF1B4FB8)});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size(size, size), painter: _DinoIconPainter(color));
  }
}

class _DinoIconPainter extends CustomPainter {
  final Color color;
  _DinoIconPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 48;
    final p = Paint()..color = color;
    void r(double x, double y, double w, double h, double rad) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x * s, y * s, w * s, h * s),
          Radius.circular(rad * s),
        ),
        p,
      );
    }

    r(12, 18, 24, 18, 6);
    r(22, 6, 20, 16, 6);
    r(2, 24, 14, 8, 4);
    r(16, 34, 6, 10, 2);
    r(28, 34, 6, 10, 2);
    r(32, 26, 8, 4, 2);
    canvas.drawCircle(Offset(36 * s, 13 * s), 2.5 * s, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _DinoIconPainter old) => old.color != color;
}

class CCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color? color;
  const CCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(18);
    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: const [
          BoxShadow(color: Color(0x141F6FEB), blurRadius: 20, offset: Offset(0, 8)),
        ],
      ),
      child: Material(
        color: color ?? surfaceC(context),
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(color: lineC(context)),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class ProgressBar extends StatelessWidget {
  final double value;
  const ProgressBar(this.value, {super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: LinearProgressIndicator(
        value: value.clamp(0.0, 1.0),
        minHeight: 9,
        backgroundColor: lineC(context),
        valueColor: const AlwaysStoppedAnimation<Color>(kBlue),
      ),
    );
  }
}

class Tag extends StatelessWidget {
  final String text;
  final String kind; // ok | warn | lock
  const Tag(this.text, {super.key, this.kind = 'ok'});

  @override
  Widget build(BuildContext context) {
    Color bg, fg;
    switch (kind) {
      case 'warn':
        bg = const Color(0xFFFFE9CC);
        fg = const Color(0xFFC76A00);
        break;
      case 'lock':
        bg = softC(context);
        fg = muted(context);
        break;
      default:
        bg = const Color(0xFFDCF7E9);
        fg = const Color(0xFF13894F);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
      child: Text(text, style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w800)),
    );
  }
}

/// Grid responsif: kolom otomatis berkurang di layar sempit.
class RGrid extends StatelessWidget {
  final int cols;
  final List<Widget> children;
  final double gap;
  const RGrid({super.key, required this.cols, required this.children, this.gap = 16});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (ctx, box) {
      int n = cols;
      if (box.maxWidth < 560) {
        n = 1;
      } else if (box.maxWidth < 900 && cols > 2) {
        n = 2;
      }
      final w = (box.maxWidth - gap * (n - 1)) / n;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [for (final ch in children) SizedBox(width: w, child: ch)],
      );
    });
  }
}

class PageTitle extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;
  const PageTitle(this.title, {super.key, this.subtitle, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
                if (subtitle != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(subtitle!, style: TextStyle(color: muted(context), fontWeight: FontWeight.w600)),
                  ),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class ActionCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String sub;
  final VoidCallback onTap;
  const ActionCard({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.sub,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return CCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                Text(sub, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: muted(context), fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CodeBlock extends StatelessWidget {
  final String code;
  const CodeBlock(this.code, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: const Color(0xFF0D1B3D), borderRadius: BorderRadius.circular(12)),
      child: SelectableText(
        code,
        style: const TextStyle(fontFamily: 'monospace', color: Color(0xFFCFE3FF), height: 1.6, fontSize: 13),
      ),
    );
  }
}

void showToast(BuildContext context, String msg) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(msg, style: const TextStyle(fontWeight: FontWeight.w700)),
      behavior: SnackBarBehavior.floating,
      backgroundColor: kNavy,
      duration: const Duration(milliseconds: 1800),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99)),
      width: 320,
    ));
}

typedef Go = void Function(String page, [String? arg]);

class Loading extends StatelessWidget {
  final String text;
  const Loading({super.key, this.text = 'Loading...'});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(40),
        child: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 12),
            Text(text, style: TextStyle(color: muted(context))),
          ]),
        ),
      );
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String text;
  const EmptyState(this.text, {super.key, this.icon = Icons.inbox_rounded});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(32),
        child: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 44, color: muted(context)),
            const SizedBox(height: 10),
            Text(text, textAlign: TextAlign.center, style: TextStyle(color: muted(context), fontWeight: FontWeight.w700)),
          ]),
        ),
      );
}

class StatTile extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const StatTile(this.label, this.value, this.icon, this.color, {super.key});
  @override
  Widget build(BuildContext context) => CCard(
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: TextStyle(color: muted(context), fontSize: 12, fontWeight: FontWeight.w700)),
              Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            ]),
          ),
        ]),
      );
}
