import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import 'stamp_unlock.dart';

/// "Tôi đã từng đến đây" — đóng dấu cho nơi đã đi trước khi dùng Stampa, với ngày do người dùng chọn.
/// Tự ẩn khi tỉnh đã có dấu hoặc không có trong danh mục.
class PastVisitButton extends ConsumerWidget {
  const PastVisitButton({super.key, required this.slug});
  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dest = (ref.watch(destinationsProvider('VN')).value ?? const <Destination>[]).where((d) => d.slug == slug).firstOrNull;
    final stamps = ref.watch(myStampsProvider).value;
    if (dest == null || stamps == null || stamps.any((s) => s.slug == slug)) return const SizedBox.shrink();
    return SizedBox(
      height: 48,
      child: OutlinedButton.icon(
        onPressed: () => claimPastVisit(context, ref, slug: slug, name: dest.name),
        icon: const Icon(Icons.history, size: 20),
        label: const Text('Tôi đã từng đến đây'),
      ),
    );
  }
}

Future<void> claimPastVisit(BuildContext context, WidgetRef ref, {required String slug, required String name}) async {
  final day = await _pickDay(context, name, confirm: 'Tiếp tục');
  if (day == null || !context.mounted) return;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text('Đóng dấu $name?'),
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Ngày trên con dấu: ${dmy(day)}. Không nhớ rõ thì ngày gần đúng cũng được.'),
        const SizedBox(height: Space.sm),
        Text('Dấu được ghi là "Đã đi trước đây". Bạn sửa được ngày hoặc xoá dấu trong Bộ dấu.', style: ctx.tt.bodySmall?.copyWith(color: ctx.sc.textSecondary)),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Huỷ')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Đóng dấu')),
      ],
    ),
  );
  if (ok != true || !context.mounted) return;
  final r = await ref.read(myStampsProvider.notifier).claim(slug, name, visitedOn: day);
  if (context.mounted) await showStampUnlock(context, slug: slug, name: name, microcopy: r.microcopy);
}

Future<DateTime?> _pickDay(BuildContext context, String name, {required String confirm, DateTime? initial}) => showDatePicker(
      context: context,
      firstDate: DateTime(1950),
      lastDate: DateUtils.dateOnly(DateTime.now()),
      initialDate: initial == null ? null : DateUtils.dateOnly(initial),
      initialDatePickerMode: initial == null ? DatePickerMode.year : DatePickerMode.day,
      helpText: 'Bạn đến $name khi nào?',
      confirmText: confirm,
    );

/// Sửa ngày trên con dấu đã đóng.
Future<void> editStampDate(BuildContext context, WidgetRef ref, MyStamp stamp, String name) async {
  final day = await _pickDay(context, name, confirm: 'Lưu ngày', initial: stamp.stampedAt);
  if (day == null || DateUtils.isSameDay(day, stamp.stampedAt)) return;
  await ref.read(myStampsProvider.notifier).setDate(stamp.slug, day);
}

/// Xoá con dấu đóng nhầm. Trả về true nếu đã xoá.
Future<bool> deleteStamp(BuildContext context, WidgetRef ref, String slug, String name) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text('Xoá con dấu $name?'),
      content: const Text('Con dấu sẽ bị xoá khỏi hộ chiếu. Chuyến đi và ảnh của bạn vẫn được giữ.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Huỷ')),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: TextButton.styleFrom(foregroundColor: Theme.of(ctx).colorScheme.error),
          child: const Text('Xoá con dấu'),
        ),
      ],
    ),
  );
  if (ok != true) return false;
  await ref.read(myStampsProvider.notifier).remove(slug);
  return true;
}
