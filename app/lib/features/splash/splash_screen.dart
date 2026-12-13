import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../data/providers.dart';

/// Splash có hoạt cảnh — nối tiếp màn khởi động native (cùng nền, cùng logo, cùng vị trí):
/// 1. Con dấu "đóng" xuống: phóng nhẹ rồi nén lại, vòng răng cưa xoay, chấm mực ink-red lan ra.
/// 2. Logo trượt lên, tên "Stampa" hiện ra với hiệu ứng kim loại + vệt sáng quét ngang.
/// 3. Tagline giãn chữ hiện dần → vào Onboarding (lần đầu) hoặc Hộ chiếu.
/// Tôn trọng Giảm chuyển động: chỉ fade 150 ms.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});
  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with TickerProviderStateMixin {
  late final AnimationController _main = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600));
  late final AnimationController _spin = AnimationController(vsync: this, duration: const Duration(seconds: 6))..repeat();
  bool _hapticDone = false, _left = false;

  @override
  void initState() {
    super.initState();
    _main.addListener(() {
      if (!_hapticDone && _main.value > .2) {
        _hapticDone = true;
        HapticFeedback.mediumImpact();
      }
    });
    _main.forward().whenComplete(_next);
  }

  Future<void> _next() async {
    if (_left || !mounted) return;
    _left = true;
    final onboarded = await ref.read(offlineStoreProvider).kvGet('onboarded') == '1';
    if (mounted) context.go(onboarded ? '/passport' : '/onboarding');
  }

  @override
  void dispose() {
    _main.dispose();
    _spin.dispose();
    super.dispose();
  }

  double _iv(double t, double a, double b, [Curve c = Curves.easeOutCubic]) => c.transform(((t - a) / (b - a)).clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) {
    final dark = context.isDark;
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce && _main.duration != const Duration(milliseconds: 900)) {
      _main.duration = const Duration(milliseconds: 900);
    }
    final ring = dark ? StampaColors.mintTrail : StampaColors.forestStamp;
    final pin = dark ? const Color(0xFFF2F2EE) : StampaColors.forestStamp;
    return Scaffold(
      backgroundColor: dark ? StampaColors.nightAtlas : StampaColors.paper,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _next, // chạm để bỏ qua
        child: AnimatedBuilder(
          animation: Listenable.merge([_main, _spin]),
          builder: (context, _) {
            final t = _main.value;
            // Đóng dấu: 0–0.2 nhấc lên & phóng to, 0.2–0.32 ấn xuống (nảy), sau đó trượt lên
            final press = reduce ? 1.0 : (t < .2 ? 1 + .14 * _iv(t, 0, .2, Curves.easeOut) : 1.14 - .14 * _iv(t, .2, .34, Curves.elasticOut));
            final lift = reduce ? 0.0 : _iv(t, .4, .62, Curves.easeInOutCubic);
            final inkR = reduce ? 0.0 : _iv(t, .2, .55, Curves.easeOut);
            final nameT = reduce ? 1.0 : _iv(t, .5, .72);
            final shine = reduce ? -1.0 : _iv(t, .62, 1.0, Curves.easeInOut);
            final tagT = reduce ? 1.0 : _iv(t, .72, .9);
            final fade = reduce ? _iv(t, 0, .17, Curves.linear) : 1.0;
            const mark = 192.0; // = kích thước logo ở màn native (768px @4x)
            return Opacity(
              opacity: fade,
              child: Center(
                child: Transform.translate(
                  offset: Offset(0, -56 * lift),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    SizedBox.square(
                      dimension: mark,
                      child: Stack(alignment: Alignment.center, children: [
                        // vết mực loang khi đóng dấu
                        if (inkR > 0 && inkR < 1)
                          Container(
                            width: mark * (.5 + .9 * inkR),
                            height: mark * (.5 + .9 * inkR),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: StampaColors.inkRed.withValues(alpha: (1 - inkR) * .45), width: 2 + 6 * (1 - inkR)),
                            ),
                          ),
                        Transform.scale(
                          scale: press,
                          child: CustomPaint(
                            size: const Size.square(mark),
                            painter: _MarkPainter(ring: ring, pin: pin, spin: reduce ? 0 : _spin.value * 2 * pi, dotPop: reduce ? 1 : _iv(t, .22, .42, Curves.elasticOut)),
                          ),
                        ),
                      ]),
                    ),
                    SizedBox(height: 8 + 8 * nameT),
                    Opacity(
                      opacity: nameT,
                      child: Transform.translate(offset: Offset(0, 14 * (1 - nameT)), child: _MetallicName(shine: shine, dark: dark)),
                    ),
                    const SizedBox(height: 6),
                    Opacity(
                      opacity: tagT,
                      child: Text(
                        'YOUR E-PASSPORT MEMORIES',
                        style: TextStyle(
                          fontFamily: AppTheme.font,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2 + 2.2 * tagT,
                          color: ring,
                        ),
                      ),
                    ),
                  ]),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Logo con dấu (vòng răng cưa + ghim bản đồ + chấm mực) — vẽ theo viewBox 120×120 của app icon.
class _MarkPainter extends CustomPainter {
  _MarkPainter({required this.ring, required this.pin, required this.spin, required this.dotPop});
  final Color ring, pin;
  final double spin, dotPop;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 120;
    canvas.scale(k);
    // Vòng nét đứt xoay chậm
    canvas.save();
    canvas.translate(60, 60);
    canvas.rotate(spin);
    final ringPaint = Paint()
      ..color = ring
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.6;
    const r = 42.0, dash = 7.0, gap = 4.0;
    final circ = 2 * pi * r;
    for (double d = 0; d < circ; d += dash + gap) {
      canvas.drawArc(Rect.fromCircle(center: Offset.zero, radius: r), d / r, dash / r, false, ringPaint);
    }
    canvas.restore();
    // Ghim bản đồ
    final p = Path()
      ..moveTo(60, 32)
      ..cubicTo(49.507, 32, 41, 40.507, 41, 51)
      ..cubicTo(41, 65.25, 60, 85, 60, 85)
      ..cubicTo(60, 85, 79, 65.25, 79, 51)
      ..cubicTo(79, 40.507, 70.493, 32, 60, 32)
      ..close();
    canvas.drawPath(p, Paint()
      ..color = pin
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.4
      ..strokeJoin = StrokeJoin.round);
    // Chấm mực ink-red bật ra
    canvas.drawCircle(const Offset(60, 51), 7.5 * dotPop.clamp(0.0, 1.3), Paint()..color = StampaColors.inkRed);
  }

  @override
  bool shouldRepaint(_MarkPainter o) => o.spin != spin || o.dotPop != dotPop || o.ring != ring;
}

/// Chữ "Stampa" ánh kim: nền gradient dọc kiểu chrome (có đường chân trời phản chiếu) + vệt sáng quét ngang.
class _MetallicName extends StatelessWidget {
  const _MetallicName({required this.shine, required this.dark});
  final double shine; // 0 → 1: vị trí vệt sáng; < 0 = không quét
  final bool dark;

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(fontFamily: AppTheme.font, fontSize: 52, fontWeight: FontWeight.w800, letterSpacing: -1.4, height: 1.1, color: Colors.white);
    final base = dark
        ? const [Color(0xFFFFFFFF), Color(0xFFDDE5E0), Color(0xFF9AA79F), Color(0xFF6F7C75), Color(0xFFE9F2EC), Color(0xFFB4C1B9)]
        : const [Color(0xFF4E8A6B), Color(0xFF2B6448), Color(0xFF173B29), Color(0xFF0E2519), Color(0xFF3F7A5C), Color(0xFF1F4D36)];
    const stops = [0.0, .28, .5, .52, .78, 1.0];
    return Stack(children: [
      // bóng nổi nhẹ
      Transform.translate(
        offset: const Offset(0, 2),
        child: Text('Stampa', style: style.copyWith(color: (dark ? Colors.black : const Color(0xFF0E2519)).withValues(alpha: .35))),
      ),
      ShaderMask(
        blendMode: BlendMode.srcIn,
        shaderCallback: (b) => LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: base, stops: stops).createShader(b),
        child: const Text('Stampa', style: style),
      ),
      if (shine >= 0 && shine < 1)
        ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (b) {
            final x = -1.4 + 2.8 * shine;
            return LinearGradient(
              begin: Alignment(x - .35, -1),
              end: Alignment(x + .35, 1),
              colors: [Colors.white.withValues(alpha: 0), Colors.white.withValues(alpha: dark ? .95 : .75), Colors.white.withValues(alpha: 0)],
              stops: const [0, .5, 1],
            ).createShader(b);
          },
          child: const Text('Stampa', style: style),
        ),
    ]);
  }
}
