import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../core/tokens.dart';
import '../data/providers.dart';

enum StampLook { stamped, unvisited }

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
    final svg = ref.watch(stampSvgProvider((country: country, slug: slug, frame: slug == '_country' ? 'C' : frame)));
    final visited = look == StampLook.stamped;
    final paper = onPaper ?? !context.isDark;
    final ink = visited ? (paper ? InkColors.primary(region) : InkColors.dark(region)) : const Color(0xFFA3A8A4);
    final acc = visited ? StampaColors.inkRed : const Color(0xFFA3A8A4);
    String hex(Color c) => '#${c.toARGB32().toRadixString(16).substring(2).toUpperCase()}';
    return SizedBox.square(
      dimension: size,
      child: svg.when(
        data: (t) => Opacity(
          opacity: visited ? 1 : .35,
          child: SvgPicture.string(
            t.replaceAll('§INK§', hex(ink)).replaceAll('§ACC§', hex(acc)).replaceAll('§DATE§', visited && date != null ? stampDate(date!) : '· · ·'),
            fit: BoxFit.contain,
          ),
        ),
        loading: () => const SizedBox.shrink(),
        error: (e, _) => Icon(Icons.approval_outlined, color: ink),
      ),
    );
  }
}
