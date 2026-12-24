import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../data/api/api_client.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../widgets/common.dart';
import '../../widgets/skeleton.dart';

/// Người theo dõi / Đang theo dõi (LIST_FOLLOWS, tải thêm theo cursor).
class FollowsScreen extends ConsumerStatefulWidget {
  const FollowsScreen({super.key, required this.userId, required this.followers});
  final String userId;
  final bool followers;

  @override
  ConsumerState<FollowsScreen> createState() => _FollowsScreenState();
}

class _FollowsScreenState extends ConsumerState<FollowsScreen> {
  late bool _followers = widget.followers;
  final _items = <FollowUser>[];
  final _following = <String, bool>{}; // trạng thái vừa bấm
  String? _next;
  Object? _error;
  bool _loading = false, _done = false;
  int _gen = 0; // bỏ kết quả của tab cũ

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_loading || _done) return;
    final gen = _gen;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final r = await ref.read(repoProvider).follows(widget.userId, followers: _followers, cursor: _next);
      if (!mounted || gen != _gen) return;
      setState(() {
        _items.addAll(r.items);
        _next = r.next;
        _done = r.next == null;
        _loading = false;
      });
    } catch (e) {
      if (!mounted || gen != _gen) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  void _reset([bool? followers]) {
    setState(() {
      _gen++;
      _followers = followers ?? _followers;
      _items.clear();
      _next = null;
      _error = null;
      _loading = _done = false;
    });
    _load();
  }

  Future<void> _toggle(FollowUser u, bool on) async {
    setState(() => _following[u.userId] = on);
    try {
      await ref.read(repoProvider).send(on ? 'FOLLOW_USER' : 'UNFOLLOW_USER', {'user_id': u.userId});
      ref.invalidate(meProvider);
    } catch (e) {
      if (!mounted) return;
      setState(() => _following[u.userId] = !on);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e is ApiException ? e.message : 'Chưa thực hiện được. Thử lại sau.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final myId = ref.watch(meProvider).value?.userId;
    return Scaffold(
      appBar: AppBar(title: const Text('Bạn đồng hành')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.screen, Space.sm, Space.screen, Space.md),
          child: PillSegment<bool>(values: const [true, false], labels: const ['Người theo dõi', 'Đang theo dõi'], selected: _followers, onChanged: (v) => v == _followers ? null : _reset(v)),
        ),
        Expanded(child: _list(myId)),
      ]),
    );
  }

  Widget _list(String? myId) {
    if (_items.isEmpty) {
      if (_error != null) return ErrorState(error: _error!, onRetry: _load);
      if (!_done) return const SkeletonList(count: 6, circle: true);
      return EmptyState(icon: Icons.group_outlined, title: _followers ? 'Chưa có người theo dõi' : 'Chưa theo dõi ai');
    }
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n.metrics.extentAfter < 300 && _error == null) WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _load() : null);
        return false;
      },
      child: ListView.builder(
        itemCount: _items.length + (_done ? 0 : 1),
        itemBuilder: (context, i) {
          if (i == _items.length) {
            return _error != null
                ? Center(child: TextButton(onPressed: _load, child: const Text('Tải tiếp')))
                : const SkeletonList(count: 1, circle: true);
          }
          final u = _items[i];
          final on = _following[u.userId] ?? u.isFollowing;
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: Space.screen),
            leading: Avatar(seed: u.seed, url: u.avatar, name: u.name),
            title: Text(u.name, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: u.username.isEmpty ? null : Text('@${u.username}', style: context.tt.labelMedium?.copyWith(color: context.sc.textSecondary)),
            trailing: u.userId == myId ? null : TextButton(onPressed: () => _toggle(u, !on), child: Text(on ? 'Đang theo dõi' : 'Theo dõi')),
            onTap: () => context.push(u.userId == myId ? '/profile' : '/user/${u.userId}'),
          );
        },
      ),
    );
  }
}
