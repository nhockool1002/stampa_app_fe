import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/theme.dart';
import 'data/api/api_repository.dart';
import 'data/providers.dart';
import 'widgets/common.dart';

/// Bottom Tab Bar §4.1 — 4 mục cố định, 64pt + safe area, icon đặc khi chọn.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.shell});
  final StatefulNavigationShell shell;
  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  @override
  void initState() {
    super.initState();
    // Đã vào app → lần mở sau splash đi thẳng tới Hộ chiếu, bỏ qua Onboarding.
    ref.read(offlineStoreProvider).kvSet('onboarded', '1');
    // GET_APP_CONFIG một lần khi mở app (stamp_cdn_base, catalog_version) + đẩy hàng đợi còn tồn.
    final repo = ref.read(repoProvider);
    if (repo is ApiStampaRepository) repo.appConfig().ignore();
    Future.microtask(() => ref.read(syncProvider.notifier).syncNow());
  }

  @override
  Widget build(BuildContext context) {
    final shell = widget.shell;
    final c = context.sc;
    return Scaffold(
      body: Column(children: [const OfflineBanner(), Expanded(child: shell)]),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(border: Border(top: BorderSide(color: c.borderSubtle))),
        child: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: 'Hộ chiếu'),
            NavigationDestination(icon: Icon(Icons.map_outlined), selectedIcon: Icon(Icons.map), label: 'Bản đồ'),
            NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore), label: 'Khám phá'),
            NavigationDestination(icon: Icon(Icons.notifications_none), selectedIcon: Icon(Icons.notifications), label: 'Hoạt động'),
          ],
        ),
      ),
    );
  }
}
