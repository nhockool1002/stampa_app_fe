import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/byte_limit.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../data/trip_actions.dart' show serverTripId;
import 'comment_actions.dart';
import '../../widgets/common.dart';
import '../../widgets/skeleton.dart';
import '../../widgets/stamp_view.dart';
import '../../widgets/trip_card.dart';

/// SCR-15 — Hoạt động & Bảng tin Cộng đồng (Tab gốc): Cộng đồng | Thông báo.
class ActivityScreen extends ConsumerStatefulWidget {
  const ActivityScreen({super.key});

  @override
  ConsumerState<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends ConsumerState<ActivityScreen> {
  /// Trạng thái đã đọc cục bộ (mock — chưa có API MARK_READ).
  final Set<String> _readIds = {};

  bool _isRead(AppNotification n) => n.read || _readIds.contains(n.id);

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    final notifs = ref.watch(notificationsProvider);
    final unread = notifs.value?.where((n) => !_isRead(n)).length ?? 0;
    final me = ref.watch(meProvider).value;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: Space.screen,
          title: Text('Hoạt động', style: context.tt.headlineLarge),
          actions: [
            Semantics(
              button: true,
              label: 'Hồ sơ của tôi',
              excludeSemantics: true,
              child: InkResponse(
                onTap: () => context.push('/profile'),
                radius: 26,
                child: SizedBox.square(
                  dimension: 48,
                  child: Center(child: Avatar(seed: me?.avatarSeed ?? 3, url: me?.avatarUrl, name: me?.displayName ?? '', size: 36)),
                ),
              ),
            ),
            const SizedBox(width: Space.md),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(48),
            child: Align(
              alignment: Alignment.centerLeft,
              child: TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                padding: const EdgeInsets.symmetric(horizontal: Space.screen - 12),
                labelColor: c.textPrimary,
                unselectedLabelColor: c.textSecondary,
                labelStyle: context.tt.titleMedium,
                unselectedLabelStyle: context.tt.titleMedium?.copyWith(fontWeight: FontWeight.w500),
                indicatorColor: c.brandAccent,
                indicatorWeight: 3,
                indicatorSize: TabBarIndicatorSize.label,
                dividerColor: c.borderSubtle,
                tabs: [
                  const Tab(text: 'Cộng đồng'),
                  Tab(
                    child: Semantics(
                      label: unread > 0 ? 'Thông báo, $unread chưa đọc' : 'Thông báo',
                      excludeSemantics: true,
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Text('Thông báo'),
                        if (unread > 0) ...[const SizedBox(width: 6), _CountBadge(unread)],
                      ]),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        body: TabBarView(children: [
          const _CommunityTab(),
          _NotificationsTab(
            isRead: _isRead,
            onRead: (id) {
              setState(() => _readIds.add(id));
              markNotificationsRead(ref, [id]);
            },
            onReadAll: (ids) {
              setState(() => _readIds.addAll(ids));
              markNotificationsRead(ref, ids.toList(), all: true);
            },
          ),
        ]),
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge(this.count);
  final int count;
  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    return Container(
      constraints: const BoxConstraints(minWidth: 20),
      height: 20,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      alignment: Alignment.center,
      decoration: BoxDecoration(color: c.brandAccent, borderRadius: BorderRadius.circular(Radii.pill)),
      child: Text('$count', style: context.tt.labelSmall?.copyWith(color: c.canvas, fontFeatures: const [FontFeature.tabularFigures()])),
    );
  }
}

// ---------------------------------------------------------------- Cộng đồng

class _CommunityTab extends ConsumerWidget {
  const _CommunityTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feed = ref.watch(feedProvider);
    return RefreshIndicator(
      onRefresh: () => ref.refresh(feedProvider.future),
      child: ListView(
        padding: const EdgeInsets.only(bottom: Space.xxxl),
        children: [
          const OfflineBanner(),
          const _ComingSoonRow(),
          AsyncView(
            skeleton: const SkeletonFeed(),
            onRetry: () => ref.invalidate(feedProvider),
            feed,
            builder: (items) => items.isEmpty
                ? EmptyState(
                    icon: Icons.people_outline,
                    title: 'Bảng tin đang trống',
                    message: 'Theo dõi vài người bạn đồng hành để xem hành trình của họ ở đây.',
                    cta: 'Khám phá hành trình',
                    onCta: () => context.go('/explore'),
                  )
                : Column(children: [for (final f in items) _FeedEntry(item: f)]),
          ),
        ],
      ),
    );
  }
}

/// Thẻ Giai đoạn 2: "Chuyến đi nhóm đang diễn ra" & "Thử thách theo mùa" — hiển thị dạng Sắp ra mắt.
class _ComingSoonRow extends StatelessWidget {
  const _ComingSoonRow();
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 148,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(Space.screen, Space.lg, Space.screen, Space.sm),
        children: const [
          _ComingSoonCard(
            icon: Icons.groups_outlined,
            title: 'Chuyến đi nhóm đang diễn ra',
            body: 'Chia sẻ vị trí trực tiếp cho cả đoàn xe máy.',
            regionColor: RegionColors.teal,
          ),
          SizedBox(width: Space.md),
          _ComingSoonCard(
            icon: Icons.emoji_events_outlined,
            title: 'Thử thách theo mùa',
            body: 'Gom dấu theo chủ đề mỗi mùa, nhận huy hiệu riêng.',
            regionColor: RegionColors.earthYellow,
          ),
        ],
      ),
    );
  }
}

class _ComingSoonCard extends StatelessWidget {
  const _ComingSoonCard({required this.icon, required this.title, required this.body, required this.regionColor});
  final IconData icon;
  final String title, body;
  final Color regionColor;
  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    return Semantics(
      label: '$title. Sắp ra mắt. $body',
      excludeSemantics: true,
      child: Container(
        width: 260,
        padding: const EdgeInsets.all(Space.lg),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(Radii.tile),
          border: Border.all(color: c.borderSubtle),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(color: regionColor.withValues(alpha: .18), shape: BoxShape.circle),
              child: Icon(icon, size: 18, color: context.isDark ? regionColor : c.textPrimary),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: c.surfaceElevated,
                borderRadius: BorderRadius.circular(Radii.pill),
                border: Border.all(color: c.borderSubtle),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.schedule, size: 12, color: c.textSecondary),
                const SizedBox(width: 4),
                Text('Sắp ra mắt', style: context.tt.labelSmall?.copyWith(color: c.textSecondary)),
              ]),
            ),
          ]),
          const SizedBox(height: Space.sm),
          Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.titleMedium),
          const SizedBox(height: 2),
          Text(body, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.tt.labelMedium?.copyWith(color: c.textSecondary)),
        ]),
      ),
    );
  }
}

class _FeedEntry extends ConsumerWidget {
  const _FeedEntry({required this.item});
  final FeedItem item;

  static const _myTrips = {'trp_dalat', 'trp_hagiang', 'trp_coast'};

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.sc;
    final f = item;
    void openAuthor() => context.push('/user/${f.authorId.isNotEmpty ? f.authorId : f.authorSeed}');
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.screen, Space.xl, Space.screen, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Header: tác giả (chạm → hồ sơ công khai) + con dấu mới nhận.
        Row(children: [
          Expanded(
            child: Semantics(
              button: true,
              label: 'Xem hồ sơ ${f.author}',
              excludeSemantics: true,
              child: InkWell(
                borderRadius: BorderRadius.circular(Radii.small),
                onTap: openAuthor,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Row(children: [
                    Avatar(seed: f.authorSeed, url: f.authorAvatar, name: f.author, size: 40),
                    const SizedBox(width: Space.md),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                        Text(f.author, style: context.tt.titleMedium),
                        Text(ago(f.publishedAt), style: context.tt.labelMedium?.copyWith(color: c.textSecondary)),
                      ]),
                    ),
                  ]),
                ),
              ),
            ),
          ),
          if (f.newStamps.isNotEmpty) _NewStampChip(slug: f.newStamps.first, place: f.place, extra: f.newStamps.length - 1),
        ]),
        const SizedBox(height: Space.md),
        TripCard(
          title: f.title,
          coverSeed: f.coverSeed,
          coverUrl: f.coverUrl,
          days: f.days,
          distanceKm: f.distanceKm,
          route: f.route,
          photos: f.photos,
          place: f.place,
          onTap: () {
            if (f.authorId.isNotEmpty || _myTrips.contains(f.tripId)) {
              context.push('/trip/${f.tripId}');
            } else {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(const SnackBar(content: Text('Bản demo chưa mở được hành trình của người khác.')));
            }
          },
        ),
        const SizedBox(height: Space.xs),
        Row(children: [
          _ActionButton(
            icon: f.likedByMe ? Icons.favorite : Icons.favorite_border,
            color: f.likedByMe ? c.brandAccent : c.textSecondary,
            label: fmtInt(f.likes),
            semantics: f.likedByMe ? 'Bỏ thích, ${fmtInt(f.likes)} lượt thích' : 'Thích, ${fmtInt(f.likes)} lượt thích',
            selected: f.likedByMe,
            onTap: () => ref.read(feedProvider.notifier).toggleLike(f.tripId),
          ),
          _ActionButton(
            icon: Icons.chat_bubble_outline,
            color: c.textSecondary,
            label: fmtInt(f.comments),
            semantics: 'Bình luận, ${fmtInt(f.comments)} bình luận',
            onTap: () => _showComments(context, f),
          ),
          const Spacer(),
          Text('${f.days} ngày • ${fmtInt(f.distanceKm)} km',
              style: context.tt.labelMedium?.copyWith(color: c.textSecondary, fontFeatures: const [FontFeature.tabularFigures()])),
        ]),
        const SizedBox(height: Space.sm),
        Divider(height: 1, color: c.borderSubtle),
      ]),
    );
  }
}

class _NewStampChip extends StatelessWidget {
  const _NewStampChip({required this.slug, required this.place, required this.extra});
  final String slug, place;
  final int extra;
  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    return Semantics(
      label: 'Con dấu mới: $place${extra > 0 ? ' và $extra dấu khác' : ''}',
      excludeSemantics: true,
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Column(crossAxisAlignment: CrossAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [
          Text('Dấu mới', style: context.tt.labelSmall?.copyWith(color: c.brandAccent)),
          Text(extra > 0 ? '$place +$extra' : place, style: context.tt.labelMedium?.copyWith(color: c.textSecondary)),
        ]),
        const SizedBox(width: Space.sm),
        Transform.rotate(angle: -.12, child: StampView(country: 'VN', slug: slug, size: 48)),
      ]),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.icon, required this.color, required this.label, required this.semantics, required this.onTap, this.selected = false});
  final IconData icon;
  final Color color;
  final String label, semantics;
  final VoidCallback onTap;
  final bool selected;
  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: semantics,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(Radii.pill),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44, minWidth: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.sm),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 6),
              Text(label, style: context.tt.labelMedium?.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
            ]),
          ),
        ),
      ),
    );
  }
}

/// ADD_TRIP_COMMENT — trả false nếu server từ chối (bình luận bị gỡ khỏi danh sách tạm).
Future<bool> postComment(WidgetRef ref, String tripId, String text) async {
  if (!ref.read(useApiProvider)) return true;
  try {
    final sid = await serverTripId(ref.read(offlineStoreProvider), tripId);
    if (sid == null) return false; // chuyến chưa đồng bộ lên server
    await ref.read(repoProvider).send('ADD_TRIP_COMMENT', {'trip_id': sid, 'text': text, 'client_comment_id': newClientId()});
    // Tải lại xong mới trả về: nơi gọi bỏ bình luận tạm, tránh hiện 2 lần.
    try {
      final _ = await ref.refresh(commentsProvider(tripId).future);
    } catch (_) {}
    return true;
  } catch (_) {
    return false;
  }
}

/// MARK_NOTIFICATIONS_READ — gửi nền, lỗi thì bỏ qua (lần tải sau server vẫn đúng).
void markNotificationsRead(WidgetRef ref, List<String> ids, {bool all = false}) {
  if (!ref.read(useApiProvider)) return;
  ref.read(repoProvider).send('MARK_NOTIFICATIONS_READ', all ? {'all': true} : {'notification_ids': ids}).catchError((_) => null);
}

void _showComments(BuildContext context, FeedItem item) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _CommentsSheet(item: item),
  );
}

class _CommentsSheet extends ConsumerStatefulWidget {
  const _CommentsSheet({required this.item});
  final FeedItem item;
  @override
  ConsumerState<_CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends ConsumerState<_CommentsSheet> {
  final _ctrl = TextEditingController();
  final List<Comment> _added = [];

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _send() {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    final me = ref.read(meProvider).value;
    final c = Comment('local_${_added.length}', me?.displayName ?? 'Bạn', me?.avatarSeed ?? 3, text, DateTime.now(), avatar: me?.avatarUrl);
    setState(() {
      _added.add(c);
      _ctrl.clear();
    });
    postComment(ref, widget.item.tripId, text).then((ok) {
      if (mounted && (!ok || ref.read(useApiProvider))) setState(() => _added.remove(c));
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    // Mock: chỉ trp_dalat có bình luận thật — các hành trình khác mượn danh sách mẫu.
    final own = ref.watch(commentsProvider(widget.item.tripId));
    final sample = ref.watch(commentsProvider('trp_dalat'));
    final AsyncValue<List<Comment>> value = (own.value?.isEmpty ?? false) && !ref.watch(useApiProvider) ? sample : own;
    final me = ref.watch(meProvider).value;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .75),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.screen, 0, Space.screen, Space.md),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Bình luận', style: context.tt.headlineMedium),
              Text(widget.item.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.labelMedium?.copyWith(color: c.textSecondary)),
            ]),
          ),
          Divider(height: 1, color: c.borderSubtle),
          Flexible(
            child: AsyncView(
              skeleton: const SkeletonList(count: 4, circle: true),
              value,
              builder: (list) {
                final all = [...list, ..._added];
                if (all.isEmpty) {
                  return const EmptyState(icon: Icons.chat_bubble_outline, title: 'Chưa có bình luận', message: 'Hãy là người đầu tiên hỏi đường!');
                }
                return ListView.separated(
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(horizontal: Space.screen, vertical: Space.lg),
                  itemCount: all.length,
                  separatorBuilder: (_, _) => const SizedBox(height: Space.lg),
                  itemBuilder: (_, i) {
                    final cm = all[i];
                    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Avatar(seed: cm.seed, url: cm.avatar, name: cm.author, size: 32),
                      const SizedBox(width: Space.md),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text.rich(TextSpan(children: [
                            TextSpan(text: cm.author, style: context.tt.labelMedium?.copyWith(fontWeight: FontWeight.w700)),
                            TextSpan(text: '  ${ago(cm.at)}', style: context.tt.labelMedium?.copyWith(color: c.textSecondary)),
                          ])),
                          const SizedBox(height: 2),
                          Text(cm.text, style: context.tt.bodyMedium),
                        ]),
                      ),
                      DeleteCommentButton(tripId: widget.item.tripId, comment: cm),
                    ]);
                  },
                );
              },
            ),
          ),
          Divider(height: 1, color: c.borderSubtle),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(Space.screen, Space.sm, Space.sm, Space.sm),
              child: Row(children: [
                Avatar(seed: me?.avatarSeed ?? 3, url: me?.avatarUrl, name: me?.displayName ?? '', size: 32),
                const SizedBox(width: Space.md),
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    minLines: 1,
                    maxLines: 4,
                    inputFormatters: const [ByteLimit(500)],
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    style: context.tt.bodyMedium,
                    decoration: InputDecoration(
                      hintText: 'Viết bình luận…',
                      hintStyle: context.tt.bodyMedium?.copyWith(color: c.textSecondary),
                      filled: true,
                      fillColor: c.surfaceElevated,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.md),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(Radii.card), borderSide: BorderSide.none),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Gửi bình luận',
                  onPressed: _send,
                  icon: Icon(Icons.send_rounded, color: c.brandAccent),
                ),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

// ---------------------------------------------------------------- Thông báo

class _NotificationsTab extends ConsumerWidget {
  const _NotificationsTab({required this.isRead, required this.onRead, required this.onReadAll});
  final bool Function(AppNotification) isRead;
  final ValueChanged<String> onRead;
  final ValueChanged<Iterable<String>> onReadAll;

  static IconData _icon(String type) => switch (type) {
        'like' => Icons.favorite,
        'comment' => Icons.chat_bubble,
        'follow' => Icons.person_add_alt_1,
        'milestone' => Icons.emoji_events_outlined,
        'stamp_reminder' => Icons.approval_outlined,
        _ => Icons.notifications_none,
      };

  static String _typeLabel(String type) => switch (type) {
        'like' => 'Lượt thích',
        'comment' => 'Bình luận',
        'follow' => 'Người theo dõi mới',
        'milestone' => 'Mốc thành tích',
        'stamp_reminder' => 'Nhắc đóng dấu',
        _ => 'Thông báo',
      };

  void _open(BuildContext context, AppNotification n) {
    onRead(n.id);
    switch (n.type) {
      case 'follow':
        context.push('/user/${n.seed}');
      case 'like' || 'comment':
        context.push('/trip/trp_dalat');
      case 'milestone':
        context.go('/passport');
      case 'stamp_reminder':
        context.push('/passport/stamps');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.sc;
    return AsyncView(
      skeleton: const SkeletonList(count: 6, circle: true),
      onRetry: () => ref.invalidate(notificationsProvider),
      ref.watch(notificationsProvider),
      builder: (items) {
        if (items.isEmpty) {
          return const EmptyState(icon: Icons.notifications_none, title: 'Chưa có thông báo', message: 'Lượt thích, bình luận và mốc thành tích sẽ hiện ở đây.');
        }
        final unread = items.where((n) => !isRead(n)).toList();
        return ListView(
          padding: const EdgeInsets.only(bottom: Space.xxxl),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.screen, Space.md, Space.sm, Space.xs),
              child: Row(children: [
                Expanded(
                  child: Text(unread.isEmpty ? 'Bạn đã xem hết' : '${unread.length} thông báo chưa đọc',
                      style: context.tt.labelMedium?.copyWith(color: c.textSecondary)),
                ),
                TextButton.icon(
                  onPressed: unread.isEmpty ? null : () => onReadAll(unread.map((n) => n.id)),
                  icon: const Icon(Icons.done_all, size: 18),
                  label: const Text('Đánh dấu đã đọc tất cả'),
                  style: TextButton.styleFrom(foregroundColor: c.brandAccent, minimumSize: const Size(44, 44)),
                ),
              ]),
            ),
            for (final n in items) _NotificationTile(n: n, read: isRead(n), icon: _icon(n.type), typeLabel: _typeLabel(n.type), onTap: () => _open(context, n)),
          ],
        );
      },
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.n, required this.read, required this.icon, required this.typeLabel, required this.onTap});
  final AppNotification n;
  final bool read;
  final IconData icon;
  final String typeLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    final hasActor = n.seed > 0;
    final actorName = n.text.split(' ').first;
    return Semantics(
      button: true,
      label: '${read ? '' : 'Chưa đọc. '}$typeLabel. ${n.text}. ${ago(n.at)}',
      excludeSemantics: true,
      child: Material(
        color: read ? Colors.transparent : c.brandAccent.withValues(alpha: context.isDark ? .06 : .05),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.screen, vertical: Space.md),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox.square(
                dimension: 44,
                child: Stack(clipBehavior: Clip.none, children: [
                  if (hasActor)
                    Avatar(seed: n.seed, url: n.avatar, name: actorName, size: 44)
                  else
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(color: c.surfaceElevated, shape: BoxShape.circle, border: Border.all(color: c.borderSubtle)),
                      child: Icon(icon, size: 22, color: c.brandAccent),
                    ),
                  if (hasActor)
                    Positioned(
                      right: -4,
                      bottom: -4,
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(color: c.surfaceElevated, shape: BoxShape.circle, border: Border.all(color: c.canvas, width: 2)),
                        child: Icon(icon, size: 12, color: c.brandAccent),
                      ),
                    ),
                ]),
              ),
              const SizedBox(width: Space.md),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(n.text, style: context.tt.bodyMedium?.copyWith(fontWeight: read ? FontWeight.w400 : FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text('$typeLabel • ${ago(n.at)}', style: context.tt.labelMedium?.copyWith(color: c.textSecondary)),
                ]),
              ),
              SizedBox(
                width: 20,
                child: read
                    ? null
                    : Padding(
                        padding: const EdgeInsets.only(top: 8, left: 8),
                        child: Container(width: 10, height: 10, decoration: BoxDecoration(color: c.brandAccent, shape: BoxShape.circle)),
                      ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
