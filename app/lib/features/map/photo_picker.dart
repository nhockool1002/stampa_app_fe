import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../data/media/photo_prep.dart';
import '../../data/trip_actions.dart';

/// Hỏi nguồn ảnh (máy ảnh / thư viện). null = huỷ.
Future<ImageSource?> _askSource(BuildContext context) => showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(leading: const Icon(Icons.photo_camera_outlined), title: const Text('Chụp ảnh'), onTap: () => Navigator.pop(ctx, ImageSource.camera)),
          ListTile(leading: const Icon(Icons.photo_library_outlined), title: const Text('Chọn từ thư viện'), onTap: () => Navigator.pop(ctx, ImageSource.gallery)),
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.screen, 0, Space.screen, Space.lg),
            child: Text('Stampa xoá dữ liệu EXIF khỏi tệp ảnh trước khi tải lên. Giờ và vị trí chụp chỉ dùng để đặt ảnh lên hành trình.',
                style: ctx.tt.labelMedium?.copyWith(color: ctx.sc.textSecondary)),
          ),
        ]),
      ),
    );

void _snack(BuildContext context, String m) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(m), behavior: SnackBarBehavior.floating));

/// Chọn + xử lý ảnh, trả về các ảnh đọc được. Lỗi quyền / định dạng được báo bằng SnackBar.
Future<List<PreparedPhoto>> pickPhotos(BuildContext context, {bool multiple = true, int maxSide = 2048}) async {
  final src = await _askSource(context);
  if (src == null || !context.mounted) return const [];
  final picker = ImagePicker();
  final List<XFile> files;
  try {
    // maxWidth/Height + quality: iOS trả JPEG thay cho HEIC (bộ giải mã trên máy không đọc HEIC).
    final side = maxSide.toDouble();
    files = src == ImageSource.gallery && multiple
        ? await picker.pickMultiImage(maxWidth: side, maxHeight: side, imageQuality: 92)
        : [?await picker.pickImage(source: src, maxWidth: side, maxHeight: side, imageQuality: 92)];
  } on PlatformException catch (e) {
    if (context.mounted) {
      _snack(context, e.code.contains('denied') ? 'Stampa chưa được cấp quyền. Mở Cài đặt hệ thống để cho phép.' : 'Không mở được ${src == ImageSource.camera ? 'máy ảnh' : 'thư viện ảnh'} trên máy này.');
    }
    return const [];
  }
  final out = <PreparedPhoto>[];
  for (final f in files) {
    final p = await preparePhoto(await f.readAsBytes(), maxSide: maxSide);
    if (p != null) out.add(p);
  }
  if (out.length < files.length && context.mounted) _snack(context, 'Có ${files.length - out.length} ảnh không đọc được định dạng.');
  return out;
}

/// Thêm ảnh vào chuyến; trả về số ảnh đã thêm. Ảnh hiện ngay và được tải lên khi có mạng.
Future<int> pickTripPhotos(BuildContext context, WidgetRef ref, String tripId, {DateTime? endedAt, double? lat, double? lng}) async {
  final actions = ref.read(tripActionsProvider);
  final ps = await pickPhotos(context);
  for (final p in ps) {
    await actions.addPhoto(tripId, p, endedAt: endedAt, lat: lat, lng: lng);
  }
  if (ps.isNotEmpty && context.mounted) _snack(context, 'Đã thêm ${ps.length} ảnh vào hành trình.');
  return ps.length;
}
