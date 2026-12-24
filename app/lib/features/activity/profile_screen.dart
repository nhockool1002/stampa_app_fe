import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/byte_limit.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../data/api/api_client.dart';
import '../../data/media/media_upload.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../widgets/common.dart';
import '../../widgets/skeleton.dart';
import '../../widgets/stamp_view.dart';
import '../../widgets/trip_card.dart';
import '../map/photo_picker.dart';

/// SCR-16 — Hồ sơ Cá nhân ([userId] == null) & Hồ sơ Công khai ([userId] = seed tác giả trong bảng tin).
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key, this.userId});
  final String? userId;

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

/// Dữ liệu hiển thị chung cho 2 chế độ.
class _ProfileView {
  const _ProfileView({
    required this.name,
    required this.username,
    required this.bio,
    required this.seed,
    required this.followers,
    required this.following,
    required this.vnStamped,
    required this.vnTotal,
    required this.countries,
    required this.distanceKm,
    this.isPro = false,
    this.userId = '',
    this.avatarUrl,
    this.trips,
  });
  final String userId;
  final String? avatarUrl;
  final List<FeedItem>? trips; // recent_trips của GET_PUBLIC_PROFILE; null = lấy từ bảng tin mẫu
  final String name, username, bio;
  final int seed, followers, following, vnStamped, vnTotal, countries, distanceKm;
  final bool isPro;
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _following = false;
  bool? _serverFollowing; // is_following từ GET_PUBLIC_PROFILE
  int _followDelta = 0;
  String? _name, _bio; // chỉnh sửa cục bộ (mock UPDATE_PROFILE)

  bool get _mine => widget.userId == null;

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(meProvider);
    final feed = ref.watch(feedProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(_mine ? 'Hồ sơ của tôi' : 'Hồ sơ'),
        actions: [
          if (_mine)
            IconButton(tooltip: 'Cài đặt', icon: const Icon(Icons.settings_outlined), onPressed: () => context.push('/settings'))
          else
            PopupMenuButton<String>(
              tooltip: 'Tuỳ chọn khác',
              icon: const Icon(Icons.more_horiz),
              color: context.sc.surfaceElevated,
              onSelected: (v) => v == 'block' ? _confirmBlock() : _report(),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'block', child: ListTile(leading: Icon(Icons.block), title: Text('Chặn'), contentPadding: EdgeInsets.zero)),
                PopupMenuItem(value: 'report', child: ListTile(leading: Icon(Icons.flag_outlined), title: Text('Báo cáo'), contentPadding: EdgeInsets.zero)),
              ],
            ),
          const SizedBox(width: Space.xs),
        ],
      ),
      body: _mine
          ? AsyncView(me, builder: (p) => _body(_fromMe(p)), onRetry: () => ref.invalidate(meProvider), skeleton: const SkeletonProfile())
          : ref.watch(useApiProvider)
              ? AsyncView(ref.watch(publicProfileProvider(widget.userId!)), builder: (p) {
                  if (_serverFollowing == null) {
                    _serverFollowing = p.isFollowing;
                    _following = p.isFollowing;
                  }
                  return _body(_fromMe(p));
                }, onRetry: () => ref.invalidate(publicProfileProvider(widget.userId!)), skeleton: const SkeletonProfile())
              : AsyncView(feed, builder: (items) => _body(_fromFeed(items)), skeleton: const SkeletonProfile()),
    );
  }

  _ProfileView _fromMe(Profile p) => _ProfileView(
        name: _mine ? (_name ?? p.displayName) : p.displayName,
        username: p.username,
        bio: _bio ?? p.bio,
        seed: p.avatarSeed,
        followers: p.followers + _followDelta,
        following: p.following,
        vnStamped: p.vnStamped,
        vnTotal: p.vnTotal,
        countries: p.countries,
        distanceKm: p.distanceKm,
        isPro: p.isPro,
        userId: p.userId,
        avatarUrl: p.avatarUrl,
        trips: _mine ? null : p.recentTrips,
      );

  /// Hồ sơ công khai giả lập từ dữ liệu bảng tin (tên/seed tác giả); số liệu suy ra từ seed.
  _ProfileView _fromFeed(List<FeedItem> items) {
    final seed = int.tryParse(widget.userId ?? '') ?? widget.userId.hashCode.abs() % 50;
    final mine = items.where((f) => f.authorSeed == seed).toList();
    String name = mine.isNotEmpty ? mine.first.author : '';
    if (name.isEmpty) {
      final n = ref.watch(notificationsProvider).value?.where((n) => n.seed == seed).firstOrNull;
      name = n?.text.split(' ').first ?? 'Bạn đồng hành';
    }
    final place = mine.isNotEmpty ? mine.first.place : 'Việt Nam';
    return _ProfileView(
      name: name,
      username: '${_ascii(name)}.$seed',
      bio: 'Mê cung đường đèo. Gần đây ở $place.',
      seed: seed,
      followers: 140 + seed * 37 + (_following ? 1 : 0),
      following: 40 + seed * 9,
      vnStamped: 6 + (seed * 7) % 30,
      vnTotal: ref.watch(destinationsProvider('VN')).value?.length ?? 0,
      countries: 1 + seed % 5,
      distanceKm: 900 + seed * 311,
    );
  }

  Widget _body(_ProfileView p) {
    final c = context.sc;
    return ListView(
      padding: const EdgeInsets.only(bottom: Space.xxxl),
      children: [
        const OfflineBanner(),
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.screen, Space.md, Space.screen, 0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Semantics(label: 'Ảnh đại diện ${p.name}', image: true, child: Avatar(seed: p.seed, name: p.name, size: 80, url: p.avatarUrl)),
              const SizedBox(width: Space.xl),
              Expanded(
                child: Row(children: [
                  Expanded(child: _Count(value: p.followers, label: 'Người theo dõi', onTap: () => _openFollows(p, 'followers'))),
                  Expanded(child: _Count(value: p.following, label: 'Đang theo dõi', onTap: () => _openFollows(p, 'following'))),
                ]),
              ),
            ]),
            const SizedBox(height: Space.lg),
            Row(children: [
              Flexible(child: Text(p.name, style: context.tt.headlineLarge, overflow: TextOverflow.ellipsis)),
              if (p.isPro) ...[
                const SizedBox(width: Space.sm),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: StampaColors.forestStamp, borderRadius: BorderRadius.circular(Radii.pill)),
                  child: Text('PRO', style: context.tt.labelSmall?.copyWith(color: StampaColors.paper)),
                ),
              ],
            ]),
            if (p.username.isNotEmpty) Text('@${p.username}', style: context.tt.labelMedium?.copyWith(color: c.textSecondary)),
            if (p.bio.isNotEmpty) ...[const SizedBox(height: Space.sm), Text(p.bio, style: context.tt.bodyLarge)],
            const SizedBox(height: Space.lg),
            _mine ? _myActions() : _publicActions(p),
          ]),
        ),
        _PassportMini(p: p, mine: _mine),
        SectionHeader(_mine ? 'Hành trình của tôi' : 'Hành trình công khai'),
        _mine ? _myTrips() : _publicTrips(p),
      ],
    );
  }

  void _openFollows(_ProfileView p, String type) => context.push('/user/${p.userId.isEmpty ? p.seed : p.userId}/follows?type=$type');

  Widget _myActions() => Row(children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _editProfile,
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: const Text('Sửa hồ sơ'),
          ),
        ),
        const SizedBox(width: Space.md),
        OutlinedButton(
          onPressed: () => context.push('/settings'),
          style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48), padding: EdgeInsets.zero),
          child: const Icon(Icons.settings_outlined, size: 20, semanticLabel: 'Cài đặt'),
        ),
      ]);

  /// FOLLOW_USER / UNFOLLOW_USER — đổi ngay trên giao diện, hoàn tác nếu lỗi.
  Future<void> _setFollow(bool on) async {
    final before = (_following, _followDelta);
    setState(() {
      _following = on;
      if (ref.read(useApiProvider)) _followDelta += on ? 1 : -1;
    });
    if (!ref.read(useApiProvider)) return;
    try {
      await ref.read(repoProvider).send(on ? 'FOLLOW_USER' : 'UNFOLLOW_USER', {'user_id': widget.userId});
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _following = before.$1;
        _followDelta = before.$2;
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e is ApiException ? e.message : 'Chưa thực hiện được. Thử lại sau.')));
    }
  }

  Widget _publicActions(_ProfileView p) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    final button = _following
        ? OutlinedButton.icon(
            key: const ValueKey('following'),
            onPressed: () => _setFollow(false),
            icon: const Icon(Icons.check, size: 18),
            label: const Text('Đang theo dõi'),
          )
        : FilledButton.icon(
            key: const ValueKey('follow'),
            onPressed: () => _setFollow(true),
            icon: const Icon(Icons.person_add_alt_1, size: 18),
            label: const Text('Theo dõi'),
          );
    return Semantics(
      toggled: _following,
      child: SizedBox(
        width: double.infinity,
        child: AnimatedSwitcher(duration: reduce ? Duration.zero : const Duration(milliseconds: 180), child: button),
      ),
    );
  }

  Widget _myTrips() {
    final c = context.sc;
    return AsyncView(
      skeleton: const SkeletonFeed(count: 2),
      ref.watch(myTripsProvider),
      builder: (trips) {
        if (trips.isEmpty) {
          return EmptyState(title: 'Chưa có hành trình', message: 'Bật ghi hành trình ở chuyến đi tới nhé.', cta: 'Mở bản đồ', onCta: () => context.go('/map'));
        }
        return Column(children: [
          for (final t in trips)
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.screen, 0, Space.screen, Space.lg),
              child: Stack(children: [
                TripCard(
                  title: t.title,
                  coverSeed: t.coverSeed,
                  coverUrl: t.coverUrl,
                  days: t.days,
                  distanceKm: t.distanceKm,
                  route: t.route,
                  photos: t.photosCount,
                  place: dmy(t.startedAt),
                  onTap: () => context.push('/trip/${t.id}'),
                ),
                Positioned(top: 12, right: 12, child: _VisibilityPill(t.visibility, c)),
              ]),
            ),
        ]);
      },
    );
  }

  Widget _publicTrips(_ProfileView p) {
    final items = p.trips ?? (ref.watch(feedProvider).value ?? const <FeedItem>[]).where((f) => f.authorSeed == p.seed).toList();
    if (items.isEmpty) {
      return const EmptyState(icon: Icons.route_outlined, title: 'Chưa có hành trình công khai');
    }
    return Column(children: [
      for (final f in items)
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.screen, 0, Space.screen, Space.lg),
          child: TripCard(
            title: f.title,
            coverSeed: f.coverSeed,
            coverUrl: f.coverUrl,
            days: f.days,
            distanceKm: f.distanceKm,
            route: f.route,
            photos: f.photos,
            place: f.place,
            onTap: () {
              if (p.trips != null) {
                context.push('/trip/${f.tripId}');
                return;
              }
              ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(const SnackBar(content: Text('Bản demo chưa mở được hành trình của người khác.')));
            },
          ),
        ),
    ]);
  }

  // ---------- Hành động ----------

  void _editProfile() {
    final p = ref.read(meProvider).value;
    if (p == null) return;
    final nameCtrl = TextEditingController(text: _name ?? p.displayName);
    final userCtrl = TextEditingController(text: p.username);
    final bioCtrl = TextEditingController(text: _bio ?? p.bio);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) {
        final c = ctx.sc;
        InputDecoration deco(String label, {String? prefix, String? helper}) => InputDecoration(
              labelText: label,
              prefixText: prefix,
              helperText: helper,
              filled: true,
              fillColor: c.surfaceElevated,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(Radii.tile), borderSide: BorderSide.none),
            );
        return Padding(
          padding: EdgeInsets.fromLTRB(Space.screen, 0, Space.screen, MediaQuery.viewInsetsOf(ctx).bottom + Space.xl),
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Sửa hồ sơ', style: ctx.tt.headlineMedium),
              const SizedBox(height: Space.lg),
              Center(
                child: Column(children: [
                  Consumer(builder: (_, r, _) => Avatar(seed: p.avatarSeed, name: nameCtrl.text, size: 72, url: r.watch(meProvider).value?.avatarUrl)),
                  TextButton(
                    onPressed: () => ref.read(useApiProvider) ? _changeAvatar() : ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Bản demo chưa đổi được ảnh đại diện.'))),
                    child: const Text('Đổi ảnh đại diện'),
                  ),
                ]),
              ),
              const SizedBox(height: Space.md),
              TextField(controller: nameCtrl, decoration: deco('Tên hiển thị'), inputFormatters: const [ByteLimit(50)], textInputAction: TextInputAction.next),
              const SizedBox(height: Space.md),
              TextField(controller: userCtrl, decoration: deco('Tên người dùng', prefix: '@', helper: '3–30 ký tự'), maxLength: 30, enabled: ref.read(useApiProvider), autocorrect: false),
              const SizedBox(height: Space.md),
              TextField(controller: bioCtrl, decoration: deco('Giới thiệu ngắn'), inputFormatters: const [ByteLimit(160)], maxLines: 3, minLines: 2),
              const SizedBox(height: Space.lg),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () async {
                    final name = nameCtrl.text.trim(), bio = bioCtrl.text.trim(), user = userCtrl.text.trim();
                    Navigator.of(ctx).pop();
                    if (ref.read(useApiProvider)) {
                      // UPDATE_MY_PROFILE
                      final err = await _call('UPDATE_MY_PROFILE', {if (name.isNotEmpty) 'display_name': name, 'bio': bio, if (user.isNotEmpty && user != p.username) 'username': user});
                      if (err != null || !mounted) return;
                      ref.invalidate(meProvider);
                    }
                    setState(() {
                      _name = name.isEmpty ? null : name;
                      _bio = bio;
                    });
                    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã lưu hồ sơ.')));
                  },
                  child: const Text('Lưu thay đổi'),
                ),
              ),
            ]),
          ),
        );
      },
    ).whenComplete(() {
      nameCtrl.dispose();
      userCtrl.dispose();
      bioCtrl.dispose();
    });
  }

  /// REQUEST_MEDIA_UPLOAD (avatar) → PUT → UPDATE_MY_PROFILE.
  Future<void> _changeAvatar() async {
    final m = ScaffoldMessenger.of(context);
    final p = (await pickPhotos(context, multiple: false, maxSide: 768)).firstOrNull;
    if (p == null) return;
    try {
      final repo = ref.read(repoProvider);
      final id = await uploadMedia(repo, ref.read(uploadClientProvider), p.jpeg, purpose: 'avatar');
      await repo.send('UPDATE_MY_PROFILE', {'avatar_media_id': id});
      ref.invalidate(meProvider);
      m.showSnackBar(const SnackBar(content: Text('Đã đổi ảnh đại diện.')));
    } catch (e) {
      m.showSnackBar(SnackBar(content: Text(e is ApiException ? e.message : 'Chưa đổi được ảnh. Thử lại sau.')));
    }
  }

  Future<void> _confirmBlock() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ctx.sc.surface,
        title: const Text('Chặn người dùng này?'),
        content: const Text('Họ sẽ không xem được hồ sơ và hành trình của bạn, và bạn sẽ không thấy bài của họ trong Cộng đồng.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Huỷ')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Chặn')),
        ],
      ),
    );
    if (ok == true && mounted) {
      if (ref.read(useApiProvider)) {
        // BLOCK_USER
        final err = await _call('BLOCK_USER', {'user_id': widget.userId, 'blocked': true});
        if (err != null || !mounted) return;
      }
      final repo = ref.read(repoProvider), api = ref.read(useApiProvider), id = widget.userId;
      final m = ScaffoldMessenger.of(context);
      ref.invalidate(feedProvider);
      m.showSnackBar(SnackBar(
        content: const Text('Đã chặn người dùng này.'),
        action: SnackBarAction(
          label: 'Hoàn tác',
          onPressed: () async {
            if (!api) return;
            try {
              await repo.send('BLOCK_USER', {'user_id': id, 'blocked': false});
              m.showSnackBar(const SnackBar(content: Text('Đã bỏ chặn.')));
            } catch (e) {
              m.showSnackBar(SnackBar(content: Text(e is ApiException ? e.message : 'Chưa bỏ chặn được.')));
            }
          },
        ),
      ));
      if (context.canPop()) context.pop();
    }
  }

  Future<void> _report() async {
    const reasons = ['Spam hoặc quảng cáo', 'Nội dung không phù hợp', 'Lộ vị trí / thông tin cá nhân', 'Mạo danh'];
    const codes = ['spam', 'inappropriate', 'privacy', 'other'];
    final picked = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        backgroundColor: ctx.sc.surface,
        title: const Text('Báo cáo hồ sơ'),
        children: [
          for (final r in reasons)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, r),
              padding: const EdgeInsets.symmetric(horizontal: Space.xxl, vertical: Space.md),
              child: Text(r, style: ctx.tt.bodyLarge),
            ),
        ],
      ),
    );
    if (picked != null && mounted) {
      if (ref.read(useApiProvider)) {
        // REPORT_CONTENT
        final err = await _call('REPORT_CONTENT', {'target_type': 'user', 'target_id': widget.userId, 'reason': codes[reasons.indexOf(picked)], 'detail': picked});
        if (err != null || !mounted) return;
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Cảm ơn bạn. Chúng tôi sẽ xem xét báo cáo "$picked".')));
    }
  }

  /// Gọi API, hiện lỗi bằng SnackBar. Trả về thông báo lỗi (null = thành công).
  Future<String?> _call(String code, Map<String, Object?> body) async {
    try {
      await ref.read(repoProvider).send(code, body);
      return null;
    } catch (e) {
      final msg = e is ApiException ? e.message : 'Chưa thực hiện được. Thử lại sau.';
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      return msg;
    }
  }
}

class _Count extends StatelessWidget {
  const _Count({required this.value, required this.label, this.onTap});
  final VoidCallback? onTap;
  final int value;
  final String label;
  @override
  Widget build(BuildContext context) => Semantics(
        button: onTap != null,
        label: '${fmtInt(value)} $label',
        excludeSemantics: true,
        onTap: onTap,
        child: InkWell(borderRadius: BorderRadius.circular(Radii.tile), onTap: onTap, child: Column(children: [
          Text(fmtInt(value), style: context.tt.headlineMedium?.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
          Text(label, textAlign: TextAlign.center, style: context.tt.labelMedium?.copyWith(color: context.sc.textSecondary)),
        ])),
      );
}

class _VisibilityPill extends StatelessWidget {
  const _VisibilityPill(this.visibility, this.c);
  final String visibility;
  final StampaColors c;
  @override
  Widget build(BuildContext context) {
    final (icon, label) = switch (visibility) {
      'public' => (Icons.public, 'Công khai'),
      'friends' => (Icons.group_outlined, 'Bạn bè'),
      _ => (Icons.lock_outline, 'Riêng tư'),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: Colors.black.withValues(alpha: .45), borderRadius: BorderRadius.circular(Radii.pill)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 14, color: Colors.white),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}

/// Tóm tắt Hộ chiếu thu nhỏ: số tỉnh đã đến / tổng số tỉnh của danh mục · quốc gia · km + vài con dấu gần nhất.
class _PassportMini extends ConsumerWidget {
  const _PassportMini({required this.p, required this.mine});
  final _ProfileView p;
  final bool mine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.sc;
    // Con dấu gần nhất: của tôi lấy từ myStampsProvider; người khác lấy dấu mới trong bảng tin + vài dấu mẫu.
    final List<({String slug, String frame, DateTime? date})> stamps;
    if (mine) {
      final list = [...(ref.watch(myStampsProvider).value ?? const <MyStamp>[])]..sort((a, b) => b.stampedAt.compareTo(a.stampedAt));
      stamps = [for (final s in list.take(4)) (slug: s.slug, frame: s.frame, date: s.stampedAt)];
    } else if (ref.watch(useApiProvider)) {
      stamps = const []; // API không trả con dấu của người khác — không hiện dấu mẫu
    } else {
      final feed = ref.watch(feedProvider).value ?? const <FeedItem>[];
      final slugs = <String>{
        for (final f in feed.where((f) => f.authorSeed == p.seed)) ...f.newStamps,
        'ha-noi',
        'ninh-binh',
        'lam-dong',
      }.take(4);
      stamps = [for (final s in slugs) (slug: s, frame: 'C', date: null)];
    }

    final pct = p.vnTotal == 0 ? 0.0 : p.vnStamped / p.vnTotal;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.screen, Space.xxl, Space.screen, 0),
      child: Material(
        color: c.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.card), side: BorderSide(color: c.borderSubtle)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: mine ? () => context.go('/passport') : null,
          child: Padding(
            padding: const EdgeInsets.all(Space.xl),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(Icons.menu_book_outlined, size: 20, color: c.brandAccent),
                const SizedBox(width: Space.sm),
                Expanded(child: Text('Hộ chiếu', style: context.tt.titleMedium)),
                if (mine) Icon(Icons.chevron_right, color: c.textSecondary),
              ]),
              const SizedBox(height: Space.lg),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: _MiniStat(value: '${p.vnStamped}/${p.vnTotal}', label: 'tỉnh', highlight: true)),
                Expanded(child: _MiniStat(value: fmtInt(p.countries), label: 'quốc gia')),
                Expanded(child: _MiniStat(value: fmtInt(p.distanceKm), label: 'km')),
              ]),
              const SizedBox(height: Space.md),
              Semantics(
                label: 'Đã đóng dấu ${(pct * 100).round()}% tỉnh thành Việt Nam',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(Radii.pill),
                  child: LinearProgressIndicator(value: pct, minHeight: 6, backgroundColor: c.unvisited, color: c.brandAccent),
                ),
              ),
              if (stamps.isNotEmpty) ...[
                const SizedBox(height: Space.lg),
                Text(mine ? 'Dấu gần nhất' : 'Một vài con dấu', style: context.tt.labelMedium?.copyWith(color: c.textSecondary)),
                const SizedBox(height: Space.sm),
                Row(children: [
                  for (var i = 0; i < stamps.length; i++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: Transform.rotate(
                          angle: const [-.08, .06, -.03, .09][i % 4],
                          child: StampView(country: 'VN', slug: stamps[i].slug, frame: stamps[i].frame, date: stamps[i].date, size: 72),
                        ),
                      ),
                    ),
                ]),
              ],
            ]),
          ),
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.value, required this.label, this.highlight = false});
  final String value, label;
  final bool highlight;
  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    return Semantics(
      label: '$value $label',
      excludeSemantics: true,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(value, style: context.tt.displayMedium?.copyWith(fontSize: 26, height: 1.2, color: highlight ? c.brandAccent : c.textPrimary)),
        ),
        Text(label, style: context.tt.labelMedium?.copyWith(color: c.textSecondary)),
      ]),
    );
  }
}

/// Bỏ dấu tiếng Việt để tạo @username giả lập.
String _ascii(String s) {
  const from = 'àáảãạăằắẳẵặâầấẩẫậèéẻẽẹêềếểễệìíỉĩịòóỏõọôồốổỗộơờớởỡợùúủũụưừứửữựỳýỷỹỵđ';
  const to = 'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd';
  final b = StringBuffer();
  for (final ch in s.toLowerCase().characters) {
    final i = from.indexOf(ch);
    if (i >= 0) {
      b.write(to[i]);
    } else if (RegExp(r'[a-z0-9]').hasMatch(ch)) {
      b.write(ch);
    }
  }
  return b.isEmpty ? 'user' : b.toString();
}
