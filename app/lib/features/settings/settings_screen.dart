import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../data/api/api_client.dart';
import '../../data/providers.dart';

/// SCR-18 — Cài đặt & Quyền riêng tư Vị trí.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.sc;
    final s = ref.watch(settingsProvider);
    final n = ref.read(settingsProvider.notifier);
    final mode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Cài đặt')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Space.screen, Space.sm, Space.screen, Space.xxxl),
        children: [
          // ---------- 1. Quyền riêng tư vị trí (nổi bật đầu trang)
          _PrivacyCard(
            children: [
              _SwitchRow(
                icon: Icons.home_outlined,
                title: 'Vùng ẩn quanh nhà',
                subtitle: 'Tự động cắt tuyến đường trong bán kính này khỏi mọi hành trình công khai.',
                value: s.homeZone,
                onChanged: (v) => n.update((x) => x.copyWith(homeZone: v)),
              ),
              AnimatedSize(
                duration: Duration(milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 200),
                child: s.homeZone
                    ? Padding(
                        padding: const EdgeInsets.only(left: 40, bottom: Space.md),
                        child: _Segmented<int>(
                          semantic: 'Bán kính vùng ẩn',
                          values: const [500, 1000, 1500, 2000],
                          labels: const ['500 m', '1 km', '1,5 km', '2 km'],
                          selected: s.homeRadius,
                          onChanged: (v) => n.update((x) => x.copyWith(homeRadius: v)),
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
              const _Divider(),
              const _Label(icon: Icons.schedule, title: 'Độ trễ đăng hành trình', subtitle: 'Tránh lộ vị trí theo thời gian thực khi đăng công khai.'),
              Padding(
                padding: const EdgeInsets.only(left: 40, bottom: Space.md),
                child: _Segmented<int>(
                  semantic: 'Độ trễ đăng',
                  values: const [0, 6, 24, 72],
                  labels: const ['Ngay', '6 giờ', '24 giờ', '72 giờ'],
                  selected: s.publishDelay,
                  onChanged: (v) => n.update((x) => x.copyWith(publishDelay: v)),
                ),
              ),
              const _Divider(),
              _SwitchRow(
                icon: Icons.image_not_supported_outlined,
                title: 'Tự động xoá EXIF nhạy cảm',
                subtitle: 'Gỡ toạ độ GPS & thông tin thiết bị khỏi ảnh khi chia sẻ công khai.',
                value: s.stripExif,
                onChanged: (v) => n.update((x) => x.copyWith(stripExif: v)),
              ),
            ],
          ),

          // ---------- 2. Giao diện & trải nghiệm
          const _GroupTitle('Giao diện & trải nghiệm'),
          _Group(children: [
            const _Label(icon: Icons.contrast, title: 'Chế độ màu'),
            Padding(
              padding: const EdgeInsets.only(left: 40, bottom: Space.md),
              child: _Segmented<ThemeMode>(
                semantic: 'Chế độ màu',
                values: const [ThemeMode.system, ThemeMode.dark, ThemeMode.light],
                labels: const ['Hệ thống', 'Night Atlas', 'Giấy sáng'],
                selected: mode,
                onChanged: (m) => ref.read(themeModeProvider.notifier).set(m),
              ),
            ),
            const _Divider(),
            const _Label(icon: Icons.translate, title: 'Ngôn ngữ'),
            Padding(
              padding: const EdgeInsets.only(left: 40, bottom: Space.md),
              child: _Segmented<String>(
                semantic: 'Ngôn ngữ',
                values: const ['vi', 'en'],
                labels: const ['Tiếng Việt', 'English'],
                selected: s.language,
                onChanged: (v) => n.update((x) => x.copyWith(language: v)),
              ),
            ),
            const _Divider(),
            _SwitchRow(icon: Icons.volume_up_outlined, title: 'Âm "cộp" khi đóng dấu', value: s.sound, onChanged: (v) => n.update((x) => x.copyWith(sound: v))),
            _SwitchRow(icon: Icons.vibration, title: 'Rung haptic', value: s.haptic, onChanged: (v) => n.update((x) => x.copyWith(haptic: v))),
            _SwitchRow(
              icon: Icons.motion_photos_off_outlined,
              title: 'Giảm chuyển động',
              subtitle: 'Thay hiệu ứng dấu rơi-nảy bằng hiện mờ nhẹ.',
              value: s.reduceMotion,
              onChanged: (v) => n.update((x) => x.copyWith(reduceMotion: v)),
            ),
          ]),

          // ---------- 3. GPS & ngoại tuyến
          const _GroupTitle('GPS & ngoại tuyến'),
          _Group(children: [
            _NavRow(
              icon: Icons.battery_saver_outlined,
              title: 'Tắt tối ưu pin cho Stampa',
              subtitle: 'Hướng dẫn cho Samsung, Xiaomi, Oppo để GPS nền không bị ngắt.',
              onTap: () => showModalBottomSheet<void>(context: context, isScrollControlled: true, useSafeArea: true, builder: (_) => const _BatterySheet()),
            ),
            const _Divider(),
            _NavRow(
              icon: Icons.download_for_offline_outlined,
              title: 'Bản đồ offline',
              subtitle: 'Tải vùng núi, đèo để dùng khi mất sóng.',
              trailing: const _ProBadge(),
              onTap: () => context.push('/pro'),
            ),
          ]),

          // ---------- 4. Tài khoản & pháp lý
          const _GroupTitle('Tài khoản & pháp lý'),
          _Group(children: [
            _NavRow(
              icon: Icons.file_download_outlined,
              title: 'Xuất dữ liệu cá nhân',
              subtitle: 'Hành trình (GPX), con dấu và ảnh — gói .zip.',
              onTap: () => _export(context, ref),
            ),
            const _Divider(),
            _NavRow(icon: Icons.policy_outlined, title: 'Điều khoản & Chính sách bảo mật', onTap: () => _showTerms(context)),
            const _Divider(),
            _NavRow(
              icon: Icons.delete_outline,
              title: 'Xoá tài khoản',
              subtitle: 'Xoá vĩnh viễn hộ chiếu, hành trình và ảnh.',
              destructive: true,
              onTap: () => _confirmDelete(context, ref),
            ),
          ]),

          // ---------- Đồng bộ dữ liệu (offline-first)
          const _GroupTitle('Dữ liệu trên máy'),
          const _SyncCard(),

          // ---------- Demo
          const _GroupTitle('Dành cho nhà phát triển'),
          _Group(children: [
            _NavRow(
              icon: Icons.science_outlined,
              title: 'Trạng thái hệ thống (demo)',
              subtitle: 'Offline, hộ chiếu trống, GPS bị tắt.',
              onTap: () => context.push('/system-states'),
            ),
          ]),

          const SizedBox(height: Space.xxl),
          OutlinedButton.icon(
            onPressed: () async {
              await ref.read(authProvider.notifier).logout(); // AUTH_LOGOUT
              if (context.mounted) context.go('/login');
            },
            icon: const Icon(Icons.logout, size: 20),
            label: Text(ref.watch(authProvider).value?.signedIn ?? false ? 'Đăng xuất' : 'Đăng nhập / Tạo hộ chiếu'),
          ),
          const SizedBox(height: Space.lg),
          Center(child: Text('Stampa $appVersion · Your E-Passport Memories', style: context.tt.labelMedium?.copyWith(color: c.textSecondary))),
        ],
      ),
    );
  }

  void _showTerms(BuildContext context) => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (context) {
          final c = context.sc;
          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: .6,
            maxChildSize: .9,
            builder: (context, ctrl) => ListView(
              controller: ctrl,
              padding: const EdgeInsets.fromLTRB(Space.screen, 0, Space.screen, Space.xxl),
              children: [
                Text('Điều khoản & Chính sách bảo mật', style: context.tt.headlineMedium),
                const SizedBox(height: Space.lg),
                for (final (t, b) in const [
                  ('Dữ liệu chúng tôi thu thập', 'Tuyến đường GPS bạn lưu, ảnh bạn đính kèm, con dấu đã nhận và thông tin hồ sơ cơ bản.'),
                  ('Cách chúng tôi xử lý', 'Xác định tỉnh / quốc gia ngay trên máy. Dữ liệu đồng bộ được mã hoá khi truyền và khi lưu trữ.'),
                  ('Chia sẻ', 'Không bán dữ liệu vị trí. Hành trình chỉ công khai khi bạn chọn, sau khi áp dụng vùng ẩn và độ trễ đăng.'),
                  ('Quyền của bạn', 'Truy cập, chỉnh sửa, xuất hoặc xoá dữ liệu theo GDPR, PDPA và Nghị định 13/2023/NĐ-CP.'),
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: Space.lg),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(t, style: context.tt.titleMedium),
                      const SizedBox(height: 2),
                      Text(b, style: context.tt.bodyMedium?.copyWith(color: c.textSecondary)),
                    ]),
                  ),
              ],
            ),
          );
        },
      );

  /// REQUEST_DATA_EXPORT (+ GET_DATA_EXPORT_STATUS nếu đã có yêu cầu đang chạy).
  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final m = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    String msg;
    try {
      final d = await ref.read(repoProvider).send('REQUEST_DATA_EXPORT', {'format': 'zip_gpx'});
      final mins = d is Map ? d['estimated_minutes'] ?? 10 : 10;
      msg = 'Đang chuẩn bị tệp xuất (~$mins phút). Bạn sẽ nhận liên kết tải qua email.';
    } on ApiException catch (e) {
      if (e.code == 'STAMPA_EXPORT_IN_PROGRESS' || e.code == 'STAMPA_EXPORT_LIMIT') {
        final s = await ref.read(repoProvider).send('GET_DATA_EXPORT_STATUS').catchError((_) => null);
        final st = s is Map ? '${s['status']}' : '';
        msg = st == 'ready' ? 'Tệp xuất đã sẵn sàng — kiểm tra email để tải về.' : e.message;
      } else {
        msg = e.message;
      }
    }
    m.showSnackBar(SnackBar(content: Text(msg)));
  }

  /// DELETE_ACCOUNT — lên lịch xoá sau 30 ngày, đăng nhập lại trong thời gian này sẽ huỷ yêu cầu.
  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(context: context, builder: (_) => const _DeleteDialog());
    if (ok != true || !context.mounted) return;
    final m = ScaffoldMessenger.of(context);
    try {
      final at = ref.read(useApiProvider) ? await ref.read(authProvider.notifier).deleteAccount('XOA') : null;
      m.showSnackBar(SnackBar(content: Text(at == null ? 'Tài khoản đã được lên lịch xoá.' : 'Tài khoản sẽ bị xoá vào ${dmy(at)}. Đăng nhập lại trước ngày này để huỷ.')));
      if (context.mounted) context.go('/login');
    } on ApiException catch (e) {
      m.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }
}

// ---------------------------------------------------------------- Khối giao diện

class _PrivacyCard extends StatelessWidget {
  const _PrivacyCard({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(Radii.card),
        border: Border.all(color: c.brandAccent.withValues(alpha: .45), width: 1.2),
      ),
      padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.sm, Space.sm),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(color: c.brandAccent.withValues(alpha: .16), shape: BoxShape.circle),
            child: Icon(Icons.shield_outlined, size: 18, color: c.brandAccent),
          ),
          const SizedBox(width: Space.md),
          Expanded(child: Semantics(header: true, child: Text('Quyền riêng tư vị trí', style: context.tt.headlineMedium))),
        ]),
        Padding(
          padding: const EdgeInsets.only(top: Space.sm, right: Space.sm, bottom: Space.sm),
          child: Text('Vị trí được xử lý ngay trên máy. Bạn quyết định những gì được công khai.',
              style: context.tt.bodyMedium?.copyWith(color: c.textSecondary)),
        ),
        ...children,
      ]),
    );
  }
}

class _GroupTitle extends StatelessWidget {
  const _GroupTitle(this.title);
  final String title;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(Space.xs, Space.xxl, Space.xs, Space.md),
        child: Semantics(header: true, child: Text(title, style: context.tt.headlineMedium)),
      );
}

class _Group extends StatelessWidget {
  const _Group({required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    return Container(
      decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(Radii.tile), border: Border.all(color: c.borderSubtle)),
      padding: const EdgeInsets.fromLTRB(Space.lg, Space.xs, Space.sm, Space.xs),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();
  @override
  Widget build(BuildContext context) => Divider(height: 1, thickness: 1, indent: 40, color: context.sc.borderSubtle);
}

class _Label extends StatelessWidget {
  const _Label({required this.icon, required this.title, this.subtitle});
  final IconData icon;
  final String title;
  final String? subtitle;
  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    return Padding(
      padding: const EdgeInsets.only(top: Space.md, bottom: Space.sm, right: Space.sm),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(width: 40, child: Align(alignment: AlignmentDirectional.centerStart, child: Icon(icon, size: 22, color: c.textSecondary))),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: context.tt.titleMedium),
            if (subtitle != null) Text(subtitle!, style: context.tt.labelMedium?.copyWith(color: c.textSecondary)),
          ]),
        ),
      ]),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({required this.icon, required this.title, this.subtitle, required this.value, required this.onChanged});
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    return MergeSemantics(
      child: InkWell(
        onTap: () => onChanged(!value),
        borderRadius: BorderRadius.circular(Radii.small),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: Space.sm),
            child: Row(children: [
              SizedBox(width: 40, child: Align(alignment: AlignmentDirectional.centerStart, child: Icon(icon, size: 22, color: c.textSecondary))),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: context.tt.titleMedium),
                  if (subtitle != null) Text(subtitle!, style: context.tt.labelMedium?.copyWith(color: c.textSecondary)),
                ]),
              ),
              const SizedBox(width: Space.sm),
              Switch(value: value, onChanged: onChanged),
            ]),
          ),
        ),
      ),
    );
  }
}

class _NavRow extends StatelessWidget {
  const _NavRow({required this.icon, required this.title, this.subtitle, this.trailing, this.destructive = false, required this.onTap});
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final bool destructive;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    // ink-red: chỉ dùng 1 chỗ trên màn hình — dòng "Xoá tài khoản".
    final fg = destructive ? StampaColors.inkRed : c.textPrimary;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Radii.small),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: Space.sm),
            child: Row(children: [
              SizedBox(width: 40, child: Align(alignment: AlignmentDirectional.centerStart, child: Icon(icon, size: 22, color: destructive ? fg : c.textSecondary))),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: context.tt.titleMedium?.copyWith(color: fg)),
                  if (subtitle != null) Text(subtitle!, style: context.tt.labelMedium?.copyWith(color: c.textSecondary)),
                ]),
              ),
              ?trailing,
              const SizedBox(width: Space.xs),
              Icon(Icons.chevron_right, color: c.textSecondary),
            ]),
          ),
        ),
      ),
    );
  }
}

class _ProBadge extends StatelessWidget {
  const _ProBadge();
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(color: StampaColors.mintTrail, borderRadius: BorderRadius.circular(Radii.pill)),
        child: Text('PRO', style: context.tt.labelSmall?.copyWith(color: StampaColors.forestStamp, letterSpacing: 1)),
      );
}

/// Segmented control dạng viên thuốc, chia đều chiều ngang, vùng chạm 44pt.
class _Segmented<T> extends StatelessWidget {
  const _Segmented({required this.semantic, required this.values, required this.labels, required this.selected, required this.onChanged});
  final String semantic;
  final List<T> values;
  final List<String> labels;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    final reduce = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: semantic,
      child: Container(
        padding: const EdgeInsets.all(3),
        margin: const EdgeInsets.only(right: Space.sm),
        decoration: BoxDecoration(color: c.surfaceElevated, borderRadius: BorderRadius.circular(Radii.pill)),
        child: Row(children: [
          for (var i = 0; i < values.length; i++)
            Expanded(
              child: Semantics(
                selected: values[i] == selected,
                button: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(values[i]),
                  child: AnimatedContainer(
                    duration: Duration(milliseconds: reduce ? 0 : 180),
                    constraints: const BoxConstraints(minHeight: 40),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: values[i] == selected ? StampaColors.forestStamp : Colors.transparent,
                      borderRadius: BorderRadius.circular(Radii.pill),
                    ),
                    child: Text(
                      labels[i],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.tt.labelMedium?.copyWith(
                        color: values[i] == selected ? const Color(0xFFF2F2EE) : c.textSecondary,
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ]),
      ),
    );
  }
}

// ---------------------------------------------------------------- Bottom sheet tối ưu pin

class _BatterySheet extends StatefulWidget {
  const _BatterySheet();
  @override
  State<_BatterySheet> createState() => _BatterySheetState();
}

class _BatterySheetState extends State<_BatterySheet> {
  String _brand = 'samsung';

  static const _steps = {
    'samsung': [
      'Mở Cài đặt › Chăm sóc thiết bị › Pin.',
      'Chọn Giới hạn sử dụng nền › Ứng dụng không bao giờ ngủ.',
      'Nhấn + và thêm Stampa.',
      'Trong Ứng dụng › Stampa › Pin, chọn "Không hạn chế".',
    ],
    'xiaomi': [
      'Mở Cài đặt › Ứng dụng › Quản lý ứng dụng › Stampa.',
      'Bật "Tự khởi động" (Autostart).',
      'Chọn Tiết kiệm pin › "Không hạn chế".',
      'Mở đa nhiệm, giữ thẻ Stampa và nhấn biểu tượng khoá.',
    ],
    'oppo': [
      'Mở Cài đặt › Pin › Thêm cài đặt (hoặc Tối ưu hoá pin).',
      'Tìm Stampa › chọn "Không tối ưu hoá".',
      'Vào Ứng dụng › Stampa › Sử dụng pin › bật "Cho phép hoạt động nền".',
      'Bật "Cho phép tự khởi chạy".',
    ],
  };

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    final steps = _steps[_brand]!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.screen, 0, Space.screen, Space.xxl),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('Giữ GPS chạy nền', style: context.tt.headlineMedium),
        const SizedBox(height: Space.xs),
        Text('Một số hãng Android tự tắt ứng dụng chạy nền để tiết kiệm pin, làm đứt tuyến đường. Chọn hãng máy của bạn:',
            style: context.tt.bodyMedium?.copyWith(color: c.textSecondary)),
        const SizedBox(height: Space.lg),
        _Segmented<String>(
          semantic: 'Hãng máy',
          values: const ['samsung', 'xiaomi', 'oppo'],
          labels: const ['Samsung', 'Xiaomi', 'Oppo'],
          selected: _brand,
          onChanged: (b) => setState(() => _brand = b),
        ),
        const SizedBox(height: Space.lg),
        for (var i = 0; i < steps.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: Space.md),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: c.surfaceElevated, shape: BoxShape.circle, border: Border.all(color: c.borderSubtle)),
                child: Text('${i + 1}', style: context.tt.labelMedium?.copyWith(color: c.brandAccent, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: Space.md),
              Expanded(child: Padding(padding: const EdgeInsets.only(top: 3), child: Text(steps[i], style: context.tt.bodyMedium))),
            ]),
          ),
        const SizedBox(height: Space.sm),
        FilledButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Đã hiểu')),
      ]),
    );
  }
}

// ---------------------------------------------------------------- Dialog xoá tài khoản

class _DeleteDialog extends StatefulWidget {
  const _DeleteDialog();
  @override
  State<_DeleteDialog> createState() => _DeleteDialogState();
}

class _DeleteDialogState extends State<_DeleteDialog> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    final ok = _ctrl.text.trim() == 'XOA';
    return AlertDialog(
      backgroundColor: c.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.card)),
      icon: Icon(Icons.warning_amber_rounded, color: c.textPrimary),
      title: Text('Xoá tài khoản?', style: context.tt.headlineMedium),
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Toàn bộ hộ chiếu, con dấu, hành trình và ảnh sẽ bị xoá vĩnh viễn sau 30 ngày và không thể khôi phục.',
            style: context.tt.bodyMedium?.copyWith(color: c.textSecondary)),
        const SizedBox(height: Space.lg),
        Text('Gõ XOA để xác nhận', style: context.tt.labelMedium),
        const SizedBox(height: Space.sm),
        TextField(
          controller: _ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.characters,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'XOA',
            filled: true,
            fillColor: c.surfaceElevated,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(Radii.small), borderSide: BorderSide(color: c.borderSubtle)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(Radii.small), borderSide: BorderSide(color: c.borderSubtle)),
          ),
        ),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Huỷ')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: c.textPrimary, foregroundColor: c.canvas, minimumSize: const Size(44, 44)),
          onPressed: ok ? () => Navigator.of(context).pop(true) : null,
          child: const Text('Xoá vĩnh viễn'),
        ),
      ],
    );
  }
}


/// Trạng thái hàng đợi đồng bộ: dữ liệu ghi trên máy (SQLite) chờ đẩy lên server.
class _SyncCard extends ConsumerWidget {
  const _SyncCard();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.sc;
    final sync = ref.watch(syncProvider).value ?? const SyncStatus();
    final offline = ref.watch(offlineProvider);
    final sub = sync.syncing
        ? 'Đang đồng bộ…'
        : sync.pending == 0
            ? 'Mọi thay đổi đã được đồng bộ${sync.lastSyncAt == null ? '' : ' · ${ago(sync.lastSyncAt!)}'}.'
            : '${sync.pending} thay đổi đang chờ${offline ? ' — sẽ gửi khi có sóng' : ''}.';
    return Container(
      padding: const EdgeInsets.all(Space.lg),
      decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(Radii.tile), border: Border.all(color: c.borderSubtle)),
      child: Row(children: [
        Icon(sync.pending == 0 ? Icons.cloud_done_outlined : Icons.cloud_upload_outlined, color: sync.pending == 0 ? c.brandAccent : c.textSecondary),
        const SizedBox(width: Space.md),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Lưu trên máy & đồng bộ', style: context.tt.titleMedium),
            const SizedBox(height: 2),
            Text(sub, style: context.tt.labelMedium?.copyWith(color: c.textSecondary)),
            Text('Hành trình, con dấu, Muốn đến và cài đặt được lưu offline trước.', style: context.tt.labelSmall?.copyWith(color: c.textSecondary, fontWeight: FontWeight.w400)),
          ]),
        ),
        TextButton(
          onPressed: sync.syncing || sync.pending == 0 || offline ? null : () => ref.read(syncProvider.notifier).syncNow(),
          child: const Text('Đồng bộ'),
        ),
      ]),
    );
  }
}
