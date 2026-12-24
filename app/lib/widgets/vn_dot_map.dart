import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../core/tokens.dart';
import '../data/models.dart';
import '../data/province_set.dart';
import '../data/providers.dart';

/// Bản đồ phủ màu Hộ chiếu (SCR-03) dạng chấm: mỗi tỉnh một chấm tại tâm tỉnh, tô màu vùng nếu đã đóng dấu,
/// xám `state.unvisited` nếu chưa đến. Luôn hiển thị quần đảo Hoàng Sa & Trường Sa (bắt buộc ở chế độ Việt Nam).
class VnDotMap extends ConsumerWidget {
  const VnDotMap({super.key, required this.regions, required this.stamped, this.height = 260});
  final List<VnRegion> regions;
  final Set<String> stamped;
  final double height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.sc;
    final owner = archipelagoProvinces(ref.watch(appConfigProvider).value?.provinceSet ?? defaultProvinceSet);
    final islands = [(name: 'Hoàng Sa', lat: 16.5, lng: 112.0, prov: owner.hoangSa), (name: 'Trường Sa', lat: 9.9, lng: 114.0, prov: owner.truongSa)];
    return SizedBox(
      height: height,
      child: LayoutBuilder(builder: (context, box) {
        const minLat = 8.3, maxLat = 23.6, minLng = 102.0, maxLng = 114.8;
        final scale = (box.maxHeight - 16) / (maxLat - minLat);
        final w = (maxLng - minLng) * scale;
        final ox = (box.maxWidth - w) / 2;
        Offset p(double lat, double lng) => Offset(ox + (lng - minLng) * scale, 8 + (maxLat - lat) * scale);
        final dot = (scale * .62).clamp(6.0, 14.0);
        return Stack(children: [
          for (final r in regions)
            for (final pr in r.provinces)
              Positioned(
                left: p(pr.pos.lat, pr.pos.lng).dx - dot / 2,
                top: p(pr.pos.lat, pr.pos.lng).dy - dot / 2,
                child: Tooltip(
                  message: pr.slug,
                  child: Container(
                    width: dot,
                    height: dot,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: stamped.contains(pr.slug) ? RegionColors.forVnRegion(r.code).withValues(alpha: context.isDark ? .95 : .9) : c.unvisited,
                    ),
                  ),
                ),
              ),
          for (final i in islands)
            Positioned(
              left: p(i.lat, i.lng).dx - 24,
              top: p(i.lat, i.lng).dy - 6,
              child: Column(children: [
                Row(mainAxisSize: MainAxisSize.min, children: [
                  for (var k = 0; k < 4; k++)
                    Container(
                      margin: const EdgeInsets.all(1.5),
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: stamped.contains(i.prov) ? RegionColors.teal : c.unvisited),
                    ),
                ]),
                Text(i.name, style: TextStyle(fontSize: 9, color: c.textSecondary)),
              ]),
            ),
        ]);
      }),
    );
  }
}
