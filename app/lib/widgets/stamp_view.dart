import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../core/tokens.dart';
import '../data/providers.dart';
import 'skeleton.dart';

enum StampLook { stamped, unvisited }

final _dateText = RegExp(r'(<text[^>]*id="stamp-date"[^>]*>)[^<]*');

/// Con dấu SVG từ bộ dấu Stampa. Template chứa §INK§ / §ACC§ / §DATE§ — thay theo khu vực & trạng thái.
/// [frame]: C (tròn) · R (chữ nhật) · O (oval) · G (bát giác). [slug] = '_country' cho dấu quốc gia.
class StampView extends ConsumerWidget {
  const StampView({super.key, required this.country, required this.slug, this.frame = 'C', this.region = 'SEA', this.look = StampLook.stamped, this.date, this.size, this.onPaper});

  final String country, slug, frame, region;
  final StampLook look;
  final DateTime? date;
  final double? size;

  /// true = con dấu nằm trên nền giấy #F4EFE4 (mực đậm như hộ chiếu thật). null = tự chọn: Dark Mode dùng biến thể mực sáng (dark) cho dễ đọc trên nền tối.
  final bool? onPaper;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final visited = look == StampLook.stamped;
    final paper = onPaper ?? !context.isDark;
    // Biến thể do client chọn (FRONTEND_STAMP_IMAGES_GUIDE): chưa đến → unvisited; đã đóng → dark trên nền tối, primary trên giấy.
    final variant = !visited ? 'unvisited' : (paper ? 'primary' : 'dark');
    final svg = ref.watch(stampSvgProvider((country: country, slug: slug, frame: slug == '_country' ? 'C' : frame, variant: variant)));
    final ink = visited ? (paper ? InkColors.primary(region) : InkColors.dark(region)) : const Color(0xFFA3A8A4);
    final acc = visited ? StampaColors.inkRed : const Color(0xFFA3A8A4);
    String hex(Color c) => '#${c.toARGB32().toRadixString(16).substring(2).toUpperCase()}';
    return SizedBox.square(
      dimension: size,
      child: svg.when(
        data: (t) {
          final when = visited && date != null ? stampDate(date!) : '· · ·';
          final code = t.template
              ? t.svg.replaceAll('§INK§', hex(ink)).replaceAll('§ACC§', hex(acc)).replaceAll('§DATE§', when)
              : t.svg.replaceFirstMapped(_dateText, (m) => '${m[1]}$when'); // SVG từ R2: thay ngày đóng mẫu bằng ngày thật
          return Opacity(opacity: visited ? 1 : (t.template ? .35 : .6), child: SvgPicture.string(code, fit: BoxFit.contain));
        },
        loading: () => SkeletonStamp(size: size),
        error: (e, _) => Icon(Icons.approval_outlined, color: ink),
      ),
    );
  }
}
