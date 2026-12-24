import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../data/api/api_client.dart';
import '../../data/models.dart';
import '../../data/providers.dart';

/// DELETE_TRIP_COMMENT — nút xoá: chỉ hiện với bình luận của mình hoặc trên chuyến của mình.
class DeleteCommentButton extends ConsumerWidget {
  const DeleteCommentButton({super.key, required this.tripId, required this.comment, this.ownsTrip = false});
  final String tripId;
  final Comment comment;
  final bool ownsTrip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(useApiProvider) || comment.id.startsWith('local_') || !(comment.mine || ownsTrip)) return const SizedBox.shrink();
    return IconButton(
      tooltip: 'Xoá bình luận',
      icon: Icon(Icons.delete_outline, size: 20, color: context.sc.textSecondary),
      onPressed: () async {
        final m = ScaffoldMessenger.of(context);
        final ok = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: ctx.sc.surface,
            title: const Text('Xoá bình luận này?'),
            content: Text(comment.text, maxLines: 3, overflow: TextOverflow.ellipsis),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Huỷ')),
              TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Xoá')),
            ],
          ),
        );
        if (ok != true) return;
        try {
          await ref.read(repoProvider).send('DELETE_TRIP_COMMENT', {'comment_id': comment.id});
          ref.invalidate(commentsProvider(tripId));
        } catch (e) {
          m.showSnackBar(SnackBar(content: Text(e is ApiException ? e.message : 'Chưa xoá được. Thử lại sau.')));
        }
      },
    );
  }
}
