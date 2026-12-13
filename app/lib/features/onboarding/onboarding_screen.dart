import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../data/models.dart';
import '../../widgets/route_map.dart';
import '../../widgets/stamp_view.dart';

/// SCR-01 — Splash & Onboarding: splash ngắn, rồi 3 slide trượt ngang.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _page = PageController();
  int _index = 0;
  bool _splash = false; // splash hoạt cảnh đã tách ra /splash (features/splash)
  Timer? _splashTimer;

  static const _count = 3;

  @override
  void initState() {
    super.initState();
    _splashTimer = Timer(const Duration(milliseconds: 1400), () {
      if (mounted) setState(() => _splash = false);
    });
  }

  @override
  void dispose() {
    _splashTimer?.cancel();
    _page.dispose();
    super.dispose();
  }

  void _next() {
    if (_index < _count - 1) {
      if (MediaQuery.disableAnimationsOf(context)) {
        _page.jumpToPage(_index + 1);
      } else {
        _page.nextPage(duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
      }
    } else {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    return Scaffold(
      backgroundColor: context.sc.canvas,
      body: Stack(children: [
        if (!context.isDark) const Positioned.fill(child: _PaperDots()),
        AnimatedSwitcher(
          duration: Duration(milliseconds: reduce ? 150 : 450),
          child: _splash
              ? GestureDetector(key: const ValueKey('splash'), onTap: () => setState(() => _splash = false), child: const _Splash())
              : _slides(context),
        ),
      ]),
    );
  }

  Widget _slides(BuildContext context) {
    final c = context.sc;
    final last = _index == _count - 1;
    return SafeArea(
      key: const ValueKey('slides'),
      child: Column(children: [
        // Thanh trên: logo nhỏ + "Bỏ qua" ở góc phải
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(Space.screen, Space.sm, Space.sm, 0),
          child: Row(children: [
            const _MiniLogo(size: 28),
            const SizedBox(width: Space.sm),
            Text('Stampa', style: context.tt.titleMedium),
            const Spacer(),
            TextButton(
              style: TextButton.styleFrom(minimumSize: const Size(64, 44), foregroundColor: c.textSecondary),
              onPressed: () => context.go('/login'),
              child: const Text('Bỏ qua'),
            ),
          ]),
        ),
        Expanded(
          child: PageView(
            controller: _page,
            onPageChanged: (i) => setState(() => _index = i),
            children: const [_SlidePassport(), _SlideTracking(), _SlidePrivacy()],
          ),
        ),
        _Dots(count: _count, index: _index),
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.screen, Space.xl, Space.screen, Space.lg),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(onPressed: _next, child: Text(last ? 'Bắt đầu' : 'Tiếp tục')),
          ),
        ),
      ]),
    );
  }
}

// ---------------------------------------------------------------- Splash

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    return SizedBox.expand(
      child: Center(
        child: Semantics(
          label: 'Stampa — Your E-Passport Memories',
          child: ExcludeSemantics(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const _MiniLogo(size: 96),
              const SizedBox(height: Space.xl),
              Text('Stampa', style: context.tt.displayMedium),
              const SizedBox(height: Space.xs),
              Text('Your E-Passport Memories', style: context.tt.labelMedium?.copyWith(color: c.textSecondary, letterSpacing: 1.2)),
            ]),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Slides

class _SlideFrame extends StatelessWidget {
  const _SlideFrame({required this.art, required this.title, required this.body, this.extra});
  final Widget art;
  final String title, body;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    return LayoutBuilder(builder: (context, box) {
      return SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: Space.screen),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const SizedBox(height: Space.lg),
            SizedBox(height: (box.maxHeight * .48).clamp(200.0, 320.0), width: double.infinity, child: art),
            const SizedBox(height: Space.xxl),
            Semantics(header: true, child: Text(title, textAlign: TextAlign.center, style: context.tt.headlineLarge)),
            const SizedBox(height: Space.md),
            Text(body, textAlign: TextAlign.center, style: context.tt.bodyLarge?.copyWith(color: c.textSecondary)),
            if (extra != null) ...[const SizedBox(height: Space.lg), extra!],
            const SizedBox(height: Space.lg),
          ]),
        ),
      );
    });
  }
}

/// Slide 1 — con dấu rơi xuống trang giấy hộ chiếu.
class _SlidePassport extends StatelessWidget {
  const _SlidePassport();

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    final reduce = MediaQuery.disableAnimationsOf(context);
    final dark = context.isDark;
    return _SlideFrame(
      title: 'Đi đâu cũng có dấu.',
      body: 'Mỗi tỉnh, mỗi quốc gia bạn đặt chân đến sẽ được đóng một con dấu lên cuốn hộ chiếu số của riêng bạn.',
      art: Center(
        child: AspectRatio(
          aspectRatio: .78,
          child: Container(
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(Radii.tile),
              border: Border.all(color: c.borderSubtle),
            ),
            child: Stack(children: [
              Positioned.fill(child: CustomPaint(painter: _PageLinesPainter(c.borderSubtle))),
              Positioned(
                left: Space.lg,
                top: Space.md,
                child: Text('VISAS · THỊ THỰC', style: context.tt.labelSmall?.copyWith(color: c.textSecondary, letterSpacing: 1.5)),
              ),
              Positioned(
                right: Space.md,
                bottom: Space.md,
                child: Text('03', style: context.tt.labelSmall?.copyWith(color: c.textSecondary)),
              ),
              Center(
                child: Semantics(
                  label: 'Con dấu Lâm Đồng, ngày 17 tháng 2 năm 2026',
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: Duration(milliseconds: reduce ? 150 : 600),
                    curve: reduce ? Curves.linear : Curves.easeOutBack,
                    builder: (context, t, child) => Opacity(
                      opacity: t.clamp(0.0, 1.0),
                      child: reduce ? child : Transform.scale(scale: 1.6 - .6 * t, child: Transform.rotate(angle: -.12 * t, child: child)),
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: dark ? [BoxShadow(color: c.brandAccent.withValues(alpha: .28), blurRadius: 36, spreadRadius: 2)] : null,
                      ),
                      child: StampView(country: 'VN', slug: 'lam-dong', frame: 'C', region: 'SEA', date: DateTime(2026, 2, 17), size: 160),
                    ),
                  ),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Slide 2 — tuyến đường mint-trail chạy trên bản đồ + cụm ảnh tròn.
class _SlideTracking extends StatelessWidget {
  const _SlideTracking();

  static const _route = [
    LatLng(11.5480, 107.8070),
    LatLng(11.6050, 107.9100),
    LatLng(11.7020, 108.0400),
    LatLng(11.7800, 108.1900),
    LatLng(11.8500, 108.3000),
    LatLng(11.9050, 108.3900),
    LatLng(11.9404, 108.4583),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    final reduce = MediaQuery.disableAnimationsOf(context);
    return _SlideFrame(
      title: 'Tự động ghi lại mọi cung đường.',
      body: 'Bật ghi hành trình rồi cất máy vào túi. Stampa vẽ tuyến đường, gom ảnh theo điểm dừng và tự đóng dấu khi bạn qua tỉnh mới.',
      art: Semantics(
        label: 'Bản đồ minh hoạ tuyến đường Bảo Lộc – Đà Lạt với hai cụm ảnh',
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(border: Border.all(color: c.borderSubtle), borderRadius: BorderRadius.circular(Radii.card)),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: reduce ? 1 : 0, end: 1),
            duration: const Duration(milliseconds: 1600),
            curve: Curves.easeInOut,
            builder: (context, p, _) => RouteMap(
              routes: const [_route],
              progress: p,
              padding: 44,
              clusters: const [
                (pos: LatLng(11.5480, 107.8070), count: 6, seed: 3),
                (pos: LatLng(11.9404, 108.4583), count: 14, seed: 1),
              ],
            ),
          ),
        ),
      ),
      extra: const Wrap(spacing: Space.sm, runSpacing: Space.sm, alignment: WrapAlignment.center, children: [
        _InfoPill(icon: Icons.route_outlined, label: '612,4 km'),
        _InfoPill(icon: Icons.photo_library_outlined, label: '20 ảnh'),
        _InfoPill(icon: Icons.approval_outlined, label: '+1 con dấu'),
      ]),
    );
  }
}

/// Slide 3 — quyền vị trí & riêng tư (giải thích TRƯỚC khi hệ thống hỏi "Always").
class _SlidePrivacy extends StatelessWidget {
  const _SlidePrivacy();

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    return _SlideFrame(
      title: 'Vị trí của bạn, quyền của bạn.',
      body: 'Để tự ghi hành trình cả khi tắt màn hình, Stampa sẽ xin quyền vị trí "Luôn cho phép". Dữ liệu đó được bảo vệ như sau:',
      art: Center(
        child: AspectRatio(
          aspectRatio: 1,
          child: CustomPaint(
            painter: _HomeZonePainter(accent: c.brandAccent, line: c.borderSubtle, land: c.mapLand),
            child: Center(
              child: Semantics(
                label: 'Vùng ẩn quanh nhà, bán kính 1 km — tuyến đường bị cắt khi đi vào vùng này',
                child: ExcludeSemantics(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(color: c.surface, shape: BoxShape.circle, border: Border.all(color: c.brandAccent, width: 2)),
                      child: Icon(Icons.home_outlined, color: c.brandAccent),
                    ),
                    const SizedBox(height: Space.sm),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: c.surfaceElevated, borderRadius: BorderRadius.circular(Radii.pill)),
                      child: Text('Vùng ẩn · 1 km', style: context.tt.labelMedium),
                    ),
                  ]),
                ),
              ),
            ),
          ),
        ),
      ),
      extra: const Column(children: [
        _Bullet(icon: Icons.phonelink_lock_outlined, text: 'Kiểm tra tỉnh / quốc gia ngay trên máy — vẫn hoạt động khi không có sóng (offline-first).'),
        _Bullet(icon: Icons.shield_outlined, text: 'Tự động ẩn vùng quanh nhà khỏi mọi tuyến đường công khai.'),
        _Bullet(icon: Icons.tune, text: 'Đổi bán kính, độ trễ đăng hoặc thu hồi quyền bất cứ lúc nào trong Cài đặt.'),
      ]),
    );
  }
}

// ---------------------------------------------------------------- Parts

class _Bullet extends StatelessWidget {
  const _Bullet({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.md),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 20, color: context.sc.brandAccent),
        const SizedBox(width: Space.md),
        Expanded(child: Text(text, style: context.tt.bodyMedium)),
      ]),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: c.surfaceElevated, borderRadius: BorderRadius.circular(Radii.pill), border: Border.all(color: c.borderSubtle)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 16, color: c.brandAccent),
        const SizedBox(width: 6),
        Text(label, style: context.tt.labelMedium?.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
      ]),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index});
  final int count, index;

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    final reduce = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: 'Trang ${index + 1} trên $count',
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: Duration(milliseconds: reduce ? 0 : 200),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: i == index ? 24 : 8,
            height: 8,
            decoration: BoxDecoration(color: i == index ? c.brandAccent : c.unvisited, borderRadius: BorderRadius.circular(Radii.pill)),
          ),
      ]),
    );
  }
}

/// Logo con dấu tròn (splash & thanh trên).
class _MiniLogo extends StatelessWidget {
  const _MiniLogo({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _LogoPainter(context.sc.brandAccent));
}

class _LogoPainter extends CustomPainter {
  _LogoPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size s) {
    final r = s.width / 2;
    final o = Offset(r, r);
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..color = color;
    canvas.drawCircle(o, r * .94, ring..strokeWidth = r * .1);
    canvas.drawCircle(o, r * .7, ring..strokeWidth = r * .04);
    final dot = Paint()..color = color;
    for (var i = 0; i < 24; i++) {
      canvas.drawCircle(o + Offset.fromDirection(i * math.pi * 2 / 24, r * .81), r * .028, dot);
    }
    final tp = TextPainter(
      text: TextSpan(text: 'S', style: TextStyle(color: color, fontSize: r * .9, fontWeight: FontWeight.w800)),
      textDirection: TextDirection.ltr,
    )..layout();
    canvas
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(-.18);
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LogoPainter o) => o.color != color;
}

/// Hoa văn chấm mờ kiểu giấy hộ chiếu thật (chỉ ở Light).
class _PaperDots extends StatelessWidget {
  const _PaperDots();

  @override
  Widget build(BuildContext context) => IgnorePointer(child: CustomPaint(painter: _DotsPainter(context.sc.textPrimary.withValues(alpha: .06))));
}

class _DotsPainter extends CustomPainter {
  _DotsPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()..color = color;
    const step = 16.0;
    for (var y = 0.0; y < s.height; y += step) {
      final shift = (y ~/ step).isEven ? 0.0 : step / 2;
      for (var x = shift; x < s.width; x += step) {
        canvas.drawCircle(Offset(x, y), 1.1, p);
      }
    }
  }

  @override
  bool shouldRepaint(_DotsPainter o) => o.color != color;
}

/// Đường lượn guilloche mờ trên trang hộ chiếu.
class _PageLinesPainter extends CustomPainter {
  _PageLinesPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final seg = s.width / 8;
    for (var i = 0; i < 9; i++) {
      final y = s.height * (.12 + i * .1);
      final path = Path()..moveTo(0, y);
      for (var k = 0; k < 8; k++) {
        path.quadraticBezierTo(k * seg + seg / 2, y + (k.isEven ? 6 : -6), (k + 1) * seg, y);
      }
      canvas.drawPath(path, p);
    }
  }

  @override
  bool shouldRepaint(_PageLinesPainter o) => o.color != color;
}

/// Minh hoạ vùng ẩn quanh nhà: tuyến đường bị cắt ở mép vùng.
class _HomeZonePainter extends CustomPainter {
  _HomeZonePainter({required this.accent, required this.line, required this.land});
  final Color accent, line, land;

  @override
  void paint(Canvas canvas, Size s) {
    final o = s.center(Offset.zero);
    final r = s.shortestSide / 2;
    canvas
      ..save()
      ..clipPath(Path()..addOval(Rect.fromCircle(center: o, radius: r * .98)));
    canvas.drawCircle(o, r, Paint()..color = land);
    final grid = Paint()
      ..color = line
      ..strokeWidth = 1;
    for (var i = 1; i < 6; i++) {
      canvas.drawLine(Offset(o.dx - r, o.dy - r + i * r / 3), Offset(o.dx + r, o.dy - r + i * r / 3), grid);
      canvas.drawLine(Offset(o.dx - r + i * r / 3, o.dy - r), Offset(o.dx - r + i * r / 3, o.dy + r), grid);
    }
    canvas.drawCircle(o, r * .62, Paint()..color = accent.withValues(alpha: .14));
    final dash = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (var i = 0; i < 36; i += 2) {
      canvas.drawArc(Rect.fromCircle(center: o, radius: r * .62), i * math.pi / 18, math.pi / 18, false, dash);
    }
    final route = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 4;
    canvas.drawLine(Offset(o.dx + r, o.dy - r * .22), Offset(o.dx + r * .68, o.dy - r * .12), route);
    canvas.drawLine(Offset(o.dx - r * .68, o.dy + r * .2), Offset(o.dx - r, o.dy + r * .36), route);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HomeZonePainter o) => o.accent != accent || o.land != land || o.line != line;
}
