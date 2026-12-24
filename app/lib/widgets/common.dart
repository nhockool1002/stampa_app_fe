import 'dart:io';
import 'dart:math';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme.dart';
import '../core/tokens.dart';
import '../data/api/api_client.dart';
import '../data/providers.dart';
import 'skeleton.dart';

/// Khoá cache ảnh: bỏ chữ ký của URL presigned (đổi sau mỗi lần gọi API) để không tải lại cùng một ảnh.
String imageCacheKey(String url) {
  final u = Uri.parse(url);
  return '${u.host}${u.path}';
}

/// Ảnh giả (mock) — gradient + đường đồi theo seed, có chế độ đen trắng cho nơi "Chưa đến".
class PhotoBox extends StatelessWidget {
  const PhotoBox({super.key, required this.seed, this.label, this.radius = Radii.tile, this.grayscale = false, this.aspectRatio, this.height, this.width, this.path, this.url});
  final int seed;

  /// Ảnh thật: tệp trên máy ([path]) được ưu tiên hơn ảnh trên server ([url]). Không có / tải lỗi = ảnh giữ chỗ theo seed.
  final String? path, url;
  final String? label;
  final double radius;
  final bool grayscale;
  final double? aspectRatio, height, width;

  static const _palettes = [
    [Color(0xFF2E5E4E), Color(0xFF9CC5A1), Color(0xFFF2D7A6)],
    [Color(0xFF1D4E6B), Color(0xFF6FA8C9), Color(0xFFF4E1B8)],
    [Color(0xFF5B3A6B), Color(0xFFD98C7A), Color(0xFFF6D3A2)],
    [Color(0xFF3C5A2E), Color(0xFFB7C97A), Color(0xFFEAD9A0)],
    [Color(0xFF263B5E), Color(0xFF8E7BB8), Color(0xFFF1C59A)],
    [Color(0xFF6B3E2E), Color(0xFFD9A066), Color(0xFFF5E3B5)],
  ];

  @override
  Widget build(BuildContext context) {
    final p = _palettes[seed.abs() % _palettes.length];
    Widget box = ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: CustomPaint(
        painter: _HillsPainter(p, seed),
        child: Stack(fit: StackFit.expand, children: [
          if (path != null)
            Image.file(File(path!), fit: BoxFit.cover, cacheWidth: 800, errorBuilder: (_, _, _) => const SizedBox.expand())
          else if (url != null)
            CachedNetworkImage(
              imageUrl: ApiConfig.assetUrl(url!),
              cacheKey: imageCacheKey(url!),
              fit: BoxFit.cover,
              memCacheWidth: 1000,
              placeholder: (_, _) => const Skeleton(child: SkelBox(height: double.infinity, radius: 0)),
              errorWidget: (_, _, _) => const SizedBox.expand(), // lộ ảnh giữ chỗ phía sau
            ),
          if (label != null)
            Align(
              alignment: Alignment.bottomLeft,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Text(label!, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600, shadows: [Shadow(blurRadius: 6)])),
              ),
            ),
        ]),
      ),
    );
    if (grayscale) {
      box = ColorFiltered(colorFilter: const ColorFilter.matrix([.33, .59, .11, 0, 0, .33, .59, .11, 0, 0, .33, .59, .11, 0, 0, 0, 0, 0, 1, 0]), child: box);
    }
    if (aspectRatio != null) box = AspectRatio(aspectRatio: aspectRatio!, child: box);
    if (height != null || width != null) box = SizedBox(height: height, width: width, child: box);
    return box;
  }
}

class _HillsPainter extends CustomPainter {
  _HillsPainter(this.p, this.seed);
  final List<Color> p;
  final int seed;
  @override
  void paint(Canvas c, Size s) {
    final r = Random(seed);
    c.drawRect(Offset.zero & s, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [p[2], p[1]]).createShader(Offset.zero & s));
    c.drawCircle(Offset(s.width * (.2 + r.nextDouble() * .6), s.height * .28), s.shortestSide * .09, Paint()..color = Colors.white.withValues(alpha: .7));
    for (var layer = 0; layer < 3; layer++) {
      final path = Path()..moveTo(0, s.height);
      final base = s.height * (.55 + layer * .14);
      for (var x = 0.0; x <= s.width + 20; x += s.width / 6) {
        path.lineTo(x, base - r.nextDouble() * s.height * .22);
      }
      path
        ..lineTo(s.width, s.height)
        ..close();
      c.drawPath(path, Paint()..color = Color.lerp(p[1], p[0], .35 + layer * .3)!);
    }
  }

  @override
  bool shouldRepaint(_HillsPainter o) => o.seed != seed;
}

class Avatar extends StatelessWidget {
  const Avatar({super.key, required this.seed, this.name = '', this.size = 40, this.url});
  final String? url; // avatar_url của server
  final int seed;
  final String name;
  final double size;
  @override
  Widget build(BuildContext context) {
    const colors = [Color(0xFF7DAAD6), Color(0xFF86C798), Color(0xFFD6BE76), Color(0xFFDF9B74), Color(0xFFCFA0A2), Color(0xFFB19CD9), Color(0xFF76C7C0), Color(0xFFE38F8B)];
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: colors[seed.abs() % colors.length],
      foregroundImage: url == null ? null : CachedNetworkImageProvider(ApiConfig.assetUrl(url!), cacheKey: imageCacheKey(url!), maxWidth: 256),
      onForegroundImageError: url == null ? null : (_, _) {}, // lỗi tải → hiện chữ cái đầu
      child: Text(name.isEmpty ? '?' : name.characters.first.toUpperCase(),
          style: TextStyle(color: const Color(0xFF181C19), fontWeight: FontWeight.w700, fontSize: size * .4)),
    );
  }
}

/// Stat Tile §4.2 — số lớn tabular + nhãn ngắn ≤ 3 từ.
class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.value, required this.label, required this.icon, this.highlight = false});
  final String value, label;
  final IconData icon;
  final bool highlight;
  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    return Container(
      padding: const EdgeInsets.all(Space.lg),
      decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(Radii.tile), border: Border.all(color: c.borderSubtle)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Align(alignment: Alignment.topRight, child: Icon(icon, size: 18, color: c.textSecondary)),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(value, style: context.tt.displayMedium?.copyWith(color: highlight ? c.brandAccent : c.textPrimary)),
        ),
        const SizedBox(height: 2),
        Text(label, style: context.tt.labelMedium?.copyWith(color: c.textSecondary)),
      ]),
    );
  }
}

/// Bộ chuyển dạng viên thuốc (Segmented Pill) — VD Việt Nam | Thế giới, 2 ngày | 3–4 ngày | 5+ ngày.
class PillSegment<T> extends StatelessWidget {
  const PillSegment({super.key, required this.values, required this.labels, required this.selected, required this.onChanged});
  final List<T> values;
  final List<String> labels;
  final T selected;
  final ValueChanged<T> onChanged;
  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: c.surfaceElevated, borderRadius: BorderRadius.circular(Radii.pill)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < values.length; i++)
          GestureDetector(
            onTap: () => onChanged(values[i]),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              constraints: const BoxConstraints(minHeight: 36),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(color: values[i] == selected ? StampaColors.forestStamp : Colors.transparent, borderRadius: BorderRadius.circular(Radii.pill)),
              child: Text(labels[i],
                  style: context.tt.labelMedium?.copyWith(color: values[i] == selected ? const Color(0xFFF2F2EE) : c.textSecondary, fontWeight: FontWeight.w600)),
            ),
          ),
      ]),
    );
  }
}

/// Topic Chip §4.5
class TopicChip extends StatelessWidget {
  const TopicChip({super.key, required this.label, required this.color, this.icon = Icons.place_outlined, this.selected = false, this.onTap});
  final String label;
  final Color color;
  final IconData icon;
  final bool selected;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    return Material(
      color: selected ? StampaColors.forestStamp : c.surface,
      shape: StadiumBorder(side: BorderSide(color: selected ? StampaColors.forestStamp : c.borderSubtle)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 16, color: selected ? const Color(0xFFF2F2EE) : color),
            const SizedBox(width: 6),
            Text(label, style: context.tt.labelMedium?.copyWith(color: selected ? const Color(0xFFF2F2EE) : c.textPrimary)),
          ]),
        ),
      ),
    );
  }
}

IconData placeTypeIcon(String code) => switch (code) {
      'pass' => Icons.route_outlined,
      'lighthouse' => Icons.light_outlined,
      'island' => Icons.waves_outlined,
      'peak' => Icons.landscape_outlined,
      'waterfall' => Icons.water_drop_outlined,
      'cave' => Icons.dark_mode_outlined,
      'extreme' => Icons.flag_outlined,
      'lake' => Icons.water_outlined,
      'border' => Icons.fence_outlined,
      'beach' => Icons.beach_access_outlined,
      _ => Icons.place_outlined,
    };

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.action, this.onAction});
  final String title;
  final String? action;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(Space.screen, Space.xxl, Space.screen, Space.md),
        child: Row(children: [
          Expanded(child: Text(title, style: context.tt.headlineMedium)),
          if (action != null) TextButton(onPressed: onAction, child: Text(action!)),
        ]),
      );
}

/// Banner Offline §SCR-20 — nền surface.elevated, không dùng màu đỏ.
class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(offlineProvider)) return const SizedBox.shrink();
    final c = context.sc;
    return Material(
      color: c.surfaceElevated,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.screen, vertical: 8),
          child: Row(children: [
            Icon(Icons.cloud_off_outlined, size: 18, color: c.textSecondary),
            const SizedBox(width: 8),
            Expanded(child: Text('Không có sóng? Không sao, hành trình vẫn được lưu.', style: context.tt.labelMedium)),
          ]),
        ),
      ),
    );
  }
}

/// Hiển thị AsyncValue gọn: loading / lỗi / dữ liệu.
/// Hiển thị AsyncValue: đang tải → skeleton (luôn có, theo yêu cầu), lỗi → thẻ lỗi có nút Thử lại.
class AsyncView<T> extends StatelessWidget {
  const AsyncView(this.value, {super.key, required this.builder, this.skeleton, this.onRetry});
  final AsyncValue<T> value;
  final Widget Function(T data) builder;

  /// Bố cục giả đúng hình nội dung thật; mặc định [SkeletonPage].
  final Widget? skeleton;
  final VoidCallback? onRetry;
  @override
  Widget build(BuildContext context) => value.when(
        skipLoadingOnRefresh: true,
        data: builder,
        loading: () => skeleton ?? const SkeletonPage(),
        error: (e, _) => ErrorState(error: e, onRetry: onRetry),
      );
}

/// Trạng thái lỗi thân thiện (mất mạng / lỗi máy chủ) — không dùng màu đỏ gây lo lắng.
class ErrorState extends StatelessWidget {
  const ErrorState({super.key, required this.error, this.onRetry});
  final Object error;
  final VoidCallback? onRetry;
  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    final net = error is ApiException && (error as ApiException).isNetwork;
    final auth = error is ApiException && (error as ApiException).isAuth;
    final msg = error is ApiException ? (error as ApiException).message : 'Đã có lỗi xảy ra.';
    return Padding(
      padding: const EdgeInsets.all(Space.xxxl),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(auth ? Icons.badge_outlined : (net ? Icons.cloud_off_outlined : Icons.error_outline), size: 40, color: c.textSecondary),
        const SizedBox(height: Space.md),
        Text(auth ? 'Tạo hộ chiếu để tiếp tục' : (net ? 'Không có sóng? Không sao.' : 'Chưa tải được dữ liệu'), style: context.tt.titleMedium, textAlign: TextAlign.center),
        const SizedBox(height: 4),
        Text(msg, style: context.tt.bodyMedium?.copyWith(color: c.textSecondary), textAlign: TextAlign.center),
        if (auth) ...[
          const SizedBox(height: Space.lg),
          FilledButton.icon(onPressed: () => GoRouter.of(context).push('/login'), icon: const Icon(Icons.login), label: const Text('Đăng nhập')),
        ] else if (onRetry != null) ...[const SizedBox(height: Space.lg), OutlinedButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh), label: const Text('Thử lại'))],
      ]),
    );
  }
}

/// Empty State §SCR-20
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.title, this.message, this.cta, this.onCta, this.icon = Icons.menu_book_outlined});
  final String title;
  final String? message, cta;
  final VoidCallback? onCta;
  final IconData icon;
  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    return Padding(
      padding: const EdgeInsets.all(Space.xxxl),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 140,
          height: 170,
          decoration: BoxDecoration(
            color: StampaColors.paper,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: StampaColors.forestStamp.withValues(alpha: .25), width: 1.5),
          ),
          child: Icon(icon, size: 48, color: StampaColors.forestStamp.withValues(alpha: .35)),
        ),
        const SizedBox(height: Space.xl),
        Text(title, textAlign: TextAlign.center, style: context.tt.titleMedium),
        if (message != null) ...[const SizedBox(height: 6), Text(message!, textAlign: TextAlign.center, style: context.tt.bodyMedium?.copyWith(color: c.textSecondary))],
        if (cta != null) ...[const SizedBox(height: Space.xl), FilledButton(onPressed: onCta, child: Text(cta!))],
      ]),
    );
  }
}

/// Nút ăn mừng ink-red — tối đa 1 chỗ / màn hình (§4.10).
class CelebrateButton extends StatelessWidget {
  const CelebrateButton({super.key, required this.label, required this.onPressed, this.icon});
  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => FilledButton.icon(
        style: FilledButton.styleFrom(backgroundColor: StampaColors.inkRed, foregroundColor: Colors.white),
        onPressed: onPressed,
        icon: Icon(icon ?? Icons.ios_share, size: 20),
        label: Text(label),
      );
}
