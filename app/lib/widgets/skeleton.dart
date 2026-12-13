import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../core/tokens.dart';

/// Hiệu ứng shimmer cho trạng thái đang tải — một vệt sáng quét qua mọi [SkelBox] bên trong.
/// Tôn trọng Giảm chuyển động (chỉ hiện khối tĩnh).
class Skeleton extends StatefulWidget {
  const Skeleton({super.key, required this.child});
  final Widget child;
  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    final base = c.surfaceElevated;
    final hi = context.isDark ? const Color(0xFF323733) : const Color(0xFFF7F2E8);
    if (MediaQuery.disableAnimationsOf(context)) {
      return Semantics(label: 'Đang tải', child: _SkelColor(color: base, child: widget.child));
    }
    return Semantics(
      label: 'Đang tải',
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, child) => ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (r) => LinearGradient(
            begin: Alignment(-1.6 + 3.2 * _c.value, -.3),
            end: Alignment(-.6 + 3.2 * _c.value, .3),
            colors: [base, hi, base],
            stops: const [0, .5, 1],
          ).createShader(r),
          child: child,
        ),
        child: _SkelColor(color: base, child: widget.child),
      ),
    );
  }
}

class _SkelColor extends InheritedWidget {
  const _SkelColor({required this.color, required super.child});
  final Color color;
  static Color of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_SkelColor>()?.color ?? context.sc.surfaceElevated;
  @override
  bool updateShouldNotify(_SkelColor old) => old.color != color;
}

/// Một khối xám bo góc — dựng hình dạng của nội dung thật khi đang tải.
class SkelBox extends StatelessWidget {
  const SkelBox({super.key, this.width, this.height = 14, this.radius = 8, this.circle = false});
  const SkelBox.circle(double size, {super.key})
      : width = size,
        height = size,
        radius = 999,
        circle = true;
  final double? width;
  final double height, radius;
  final bool circle;
  @override
  Widget build(BuildContext context) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(color: _SkelColor.of(context), borderRadius: circle ? null : BorderRadius.circular(radius), shape: circle ? BoxShape.circle : BoxShape.rectangle),
      );
}

/// Dòng chữ giả (tiêu đề + 1–2 dòng mô tả).
class SkelLines extends StatelessWidget {
  const SkelLines({super.key, this.lines = 2, this.titleWidth = 160});
  final int lines;
  final double titleWidth;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        SkelBox(width: titleWidth, height: 16),
        for (var i = 0; i < lines; i++) ...[const SizedBox(height: 8), FractionallySizedBox(widthFactor: i == lines - 1 ? .6 : .9, child: const SkelBox(height: 12))],
      ]);
}

// ---------------------------------------------------------------- Bố cục dựng sẵn

/// Trang chung: tiêu đề + thẻ lớn + lưới 2×2 + danh sách.
class SkeletonPage extends StatelessWidget {
  const SkeletonPage({super.key, this.hero = true});
  final bool hero;
  @override
  Widget build(BuildContext context) => Skeleton(
        child: ListView(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.all(Space.screen),
          children: [
            if (hero) const SkelBox(height: 220, radius: Radii.card),
            const SizedBox(height: Space.lg),
            const Row(children: [Expanded(child: SkelBox(height: 96, radius: Radii.tile)), SizedBox(width: Space.md), Expanded(child: SkelBox(height: 96, radius: Radii.tile))]),
            const SizedBox(height: Space.md),
            const Row(children: [Expanded(child: SkelBox(height: 96, radius: Radii.tile)), SizedBox(width: Space.md), Expanded(child: SkelBox(height: 96, radius: Radii.tile))]),
            const SizedBox(height: Space.xxl),
            for (var i = 0; i < 3; i++) ...[const SkeletonRow(), const SizedBox(height: Space.lg)],
          ],
        ),
      );
}

/// Một dòng danh sách: ảnh vuông + 2 dòng chữ (Place Card, thông báo, bình luận…).
class SkeletonRow extends StatelessWidget {
  const SkeletonRow({super.key, this.leading = 56, this.circle = false});
  final double leading;
  final bool circle;
  @override
  Widget build(BuildContext context) => Row(children: [
        circle ? SkelBox.circle(leading) : SkelBox(width: leading, height: leading, radius: Radii.small),
        const SizedBox(width: Space.md),
        const Expanded(child: SkelLines()),
      ]);
}

/// Danh sách [count] dòng — đặt trong Skeleton.
class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key, this.count = 6, this.circle = false, this.padding = const EdgeInsets.all(Space.screen)});
  final int count;
  final bool circle;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) => Skeleton(
        child: Padding(
          padding: padding,
          child: Column(children: [for (var i = 0; i < count; i++) Padding(padding: const EdgeInsets.only(bottom: Space.lg), child: SkeletonRow(circle: circle))]),
        ),
      );
}

/// Thẻ hành trình (Trip Card) giả: ảnh 16:10 + tiêu đề + metadata.
class SkeletonTripCard extends StatelessWidget {
  const SkeletonTripCard({super.key, this.width});
  final double? width;
  @override
  Widget build(BuildContext context) => SizedBox(
        width: width,
        child: const Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          AspectRatio(aspectRatio: 16 / 10, child: SkelBox(radius: Radii.card)),
          SizedBox(height: Space.md),
          SkelLines(lines: 1, titleWidth: 200),
        ]),
      );
}

/// Danh sách Trip Card (bảng tin, hồ sơ).
class SkeletonFeed extends StatelessWidget {
  const SkeletonFeed({super.key, this.count = 3});
  final int count;
  @override
  Widget build(BuildContext context) => Skeleton(
        child: Padding(
          padding: const EdgeInsets.all(Space.screen),
          child: Column(children: [
            for (var i = 0; i < count; i++) ...[
              const Row(children: [SkelBox.circle(36), SizedBox(width: Space.md), SkelBox(width: 120)]),
              const SizedBox(height: Space.md),
              const SkeletonTripCard(),
              const SizedBox(height: Space.xxl),
            ],
          ]),
        ),
      );
}

/// Lưới con dấu 3 cột (SCR-04).
class SkeletonStampGrid extends StatelessWidget {
  const SkeletonStampGrid({super.key, this.count = 9, this.columns = 3});
  final int count, columns;
  @override
  Widget build(BuildContext context) => Skeleton(
        child: GridView.count(
          crossAxisCount: columns,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.all(Space.screen),
          mainAxisSpacing: Space.md,
          crossAxisSpacing: Space.md,
          childAspectRatio: .72,
          children: [
            for (var i = 0; i < count; i++)
              const Column(children: [AspectRatio(aspectRatio: 1, child: SkelBox.circle(200)), SizedBox(height: Space.sm), SkelBox(width: 70, height: 12), SizedBox(height: 6), SkelBox(width: 50, height: 10)]),
          ],
        ),
      );
}

/// Ô con dấu đang tải (hình tròn).
class SkeletonStamp extends StatelessWidget {
  const SkeletonStamp({super.key, this.size});
  final double? size;
  @override
  Widget build(BuildContext context) => Skeleton(child: SizedBox.square(dimension: size, child: const FittedBox(child: SkelBox.circle(100))));
}

/// Trang chi tiết: ảnh hero tràn viền + tiêu đề + chip thống kê + danh sách (điểm đến, địa điểm, hành trình).
class SkeletonDetail extends StatelessWidget {
  const SkeletonDetail({super.key, this.heroHeight = 280, this.rows = 3});
  final double heroHeight;
  final int rows;
  @override
  Widget build(BuildContext context) => Skeleton(
        child: ListView(physics: const NeverScrollableScrollPhysics(), padding: EdgeInsets.zero, children: [
          SkelBox(height: heroHeight, radius: 0),
          Padding(
            padding: const EdgeInsets.all(Space.screen),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SkelBox(width: 220, height: 26),
              const SizedBox(height: Space.sm),
              const SkelBox(width: 140, height: 14),
              const SizedBox(height: Space.xl),
              const Row(children: [
                Expanded(child: SkelBox(height: 64, radius: Radii.tile)),
                SizedBox(width: Space.md),
                Expanded(child: SkelBox(height: 64, radius: Radii.tile)),
                SizedBox(width: Space.md),
                Expanded(child: SkelBox(height: 64, radius: Radii.tile)),
              ]),
              const SizedBox(height: Space.xxl),
              for (var i = 0; i < rows; i++) ...[const SkeletonRow(), const SizedBox(height: Space.lg)],
            ]),
          ),
        ]),
      );
}

/// Hàng chip ngang (chủ đề / loại địa điểm).
class SkeletonChips extends StatelessWidget {
  const SkeletonChips({super.key, this.count = 5});
  final int count;
  @override
  Widget build(BuildContext context) => Skeleton(
        child: ListView(
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: Space.screen),
          children: [for (var i = 0; i < count; i++) Padding(padding: const EdgeInsets.only(right: Space.sm), child: SkelBox(width: 84 + (i % 3) * 18.0, height: 40, radius: 999))],
        ),
      );
}

/// Dải thẻ hành trình cuộn ngang (Khám phá › Nổi bật).
class SkeletonCarousel extends StatelessWidget {
  const SkeletonCarousel({super.key, this.itemWidth = 260});
  final double itemWidth;
  @override
  Widget build(BuildContext context) => Skeleton(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: Space.screen),
          child: Row(children: [for (var i = 0; i < 3; i++) Padding(padding: const EdgeInsets.only(right: Space.md), child: SkeletonTripCard(width: itemWidth))]),
        ),
      );
}

/// Khối bản đồ hộ chiếu (bản đồ chấm VN / thế giới).
class SkeletonMap extends StatelessWidget {
  const SkeletonMap({super.key, this.height = 340});
  final double height;
  @override
  Widget build(BuildContext context) => Skeleton(
        child: SizedBox(
          height: height,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.screen),
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const Expanded(flex: 3, child: SkelBox(radius: Radii.card)),
              const SizedBox(width: Space.md),
              Expanded(
                flex: 2,
                child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  for (var i = 0; i < 4; i++) ...[const SkelBox(width: 90, height: 12), const SizedBox(height: 8), const SkelBox(height: 8, radius: 4), const SizedBox(height: Space.lg)],
                ]),
              ),
            ]),
          ),
        ),
      );
}

/// Lưới thẻ thống kê 2×2 (Hộ chiếu).
class SkeletonStats extends StatelessWidget {
  const SkeletonStats({super.key, this.rows = 2});
  final int rows;
  @override
  Widget build(BuildContext context) => Skeleton(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.screen, vertical: Space.md),
          child: Column(children: [
            for (var i = 0; i < rows; i++) ...[
              const Row(children: [Expanded(child: SkelBox(height: 84, radius: Radii.tile)), SizedBox(width: Space.md), Expanded(child: SkelBox(height: 84, radius: Radii.tile))]),
              if (i < rows - 1) const SizedBox(height: Space.md),
            ],
          ]),
        ),
      );
}

/// Hồ sơ: avatar + tên + 3 số đếm + thẻ hộ chiếu mini + hành trình.
class SkeletonProfile extends StatelessWidget {
  const SkeletonProfile({super.key});
  @override
  Widget build(BuildContext context) => Skeleton(
        child: ListView(physics: const NeverScrollableScrollPhysics(), padding: const EdgeInsets.all(Space.screen), children: [
          const Row(children: [SkelBox.circle(80), SizedBox(width: Space.lg), Expanded(child: SkelLines(titleWidth: 150))]),
          const SizedBox(height: Space.xl),
          const Row(children: [Expanded(child: SkelBox(height: 48)), SizedBox(width: Space.md), Expanded(child: SkelBox(height: 48)), SizedBox(width: Space.md), Expanded(child: SkelBox(height: 48))]),
          const SizedBox(height: Space.xl),
          const SkelBox(height: 120, radius: Radii.card),
          const SizedBox(height: Space.xl),
          const SkeletonTripCard(),
        ]),
      );
}
