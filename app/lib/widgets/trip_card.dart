import 'package:material_ui/material_ui.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../core/tokens.dart';
import '../data/models.dart';
import 'common.dart';
import 'route_map.dart';

/// Trip Card §4.4 — header ảnh 16:10 (pill số ngày + tuyến mini), body tiêu đề + metadata, footer cộng đồng (tuỳ chọn).
class TripCard extends StatelessWidget {
  const TripCard({
    super.key,
    required this.title,
    required this.coverSeed,
    required this.days,
    required this.distanceKm,
    required this.route,
    this.photos,
    this.place,
    this.author,
    this.authorSeed = 0,
    this.coverUrl,
    this.authorAvatar,
    this.likes,
    this.comments,
    this.liked = false,
    this.onLike,
    this.onComment,
    this.onTap,
    this.width,
  });

  final String title;
  final String? coverUrl, authorAvatar;
  final int coverSeed, days;
  final double distanceKm;
  final List<LatLng> route;
  final int? photos, likes, comments;
  final String? place, author;
  final int authorSeed;
  final bool liked;
  final VoidCallback? onLike, onComment, onTap;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    final meta = ['${fmtInt(distanceKm)} km', if (photos != null) '$photos ảnh', ?place].join(' • ');
    return SizedBox(
      width: width,
      child: Material(
        color: c.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.card), side: BorderSide(color: c.borderSubtle)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            AspectRatio(
              aspectRatio: 16 / 10,
              child: Stack(fit: StackFit.expand, children: [
                PhotoBox(seed: coverSeed, url: coverUrl, radius: 0),
                Positioned(
                  left: 12,
                  top: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: Colors.black.withValues(alpha: .45), borderRadius: BorderRadius.circular(Radii.pill)),
                    child: Text('$days ngày', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                  ),
                ),
                Positioned(right: 10, bottom: 8, child: MiniRoute(route, color: Colors.white.withValues(alpha: .9))),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.all(Space.lg),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.tt.headlineMedium?.copyWith(fontSize: 19, height: 1.3)),
                const SizedBox(height: 6),
                Row(children: [
                  Icon(Icons.route_outlined, size: 16, color: c.textSecondary),
                  const SizedBox(width: 6),
                  Expanded(child: Text(meta, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.labelMedium?.copyWith(color: c.textSecondary))),
                ]),
                if (author != null) ...[
                  const SizedBox(height: Space.md),
                  Row(children: [
                    Avatar(seed: authorSeed, url: authorAvatar, name: author!, size: 28),
                    const SizedBox(width: 8),
                    Expanded(child: Text(author!, style: context.tt.labelMedium)),
                    if (likes != null)
                      TextButton.icon(
                        onPressed: onLike,
                        icon: Icon(liked ? Icons.favorite : Icons.favorite_border, size: 18, color: liked ? StampaColors.inkRed : c.textSecondary),
                        label: Text(fmtInt(likes!), style: context.tt.labelMedium),
                      ),
                    if (comments != null)
                      TextButton.icon(
                        onPressed: onComment,
                        icon: Icon(Icons.chat_bubble_outline, size: 18, color: c.textSecondary),
                        label: Text(fmtInt(comments!), style: context.tt.labelMedium),
                      ),
                  ]),
                ],
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
