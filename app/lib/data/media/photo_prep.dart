import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

/// Ảnh đã xử lý trên máy: JPEG đã xoay đúng chiều, thu nhỏ và **không còn EXIF** (server không tự xoá EXIF).
/// Thời gian + toạ độ chụp được đọc ra trước khi xoá để gửi riêng trong ATTACH_TRIP_PHOTOS.
typedef PreparedPhoto = ({Uint8List jpeg, DateTime? takenAt, double? lat, double? lng});

/// Xử lý ảnh ở isolate riêng để không giật giao diện. null = không đọc được định dạng ảnh.
Future<PreparedPhoto?> preparePhoto(Uint8List bytes, {int maxSide = 2048}) => compute(_prepare, (bytes, maxSide));

PreparedPhoto? _prepare((Uint8List, int) a) {
  img.Image? im;
  try {
    im = img.decodeImage(a.$1);
  } catch (_) {
    im = null;
  }
  if (im == null) return null;
  final ex = im.exif;
  final takenAt = _exifDate(ex.exifIfd['DateTimeOriginal']?.toString() ?? ex.imageIfd['DateTime']?.toString());
  final lat = _coord(ex.gpsIfd['GPSLatitude'], '${ex.gpsIfd['GPSLatitudeRef'] ?? ''}', 'S');
  final lng = _coord(ex.gpsIfd['GPSLongitude'], '${ex.gpsIfd['GPSLongitudeRef'] ?? ''}', 'W');
  var out = img.bakeOrientation(im);
  if (max(out.width, out.height) > a.$2) {
    out = out.width >= out.height ? img.copyResize(out, width: a.$2) : img.copyResize(out, height: a.$2);
  }
  out.exif = img.ExifData();
  out.iccProfile = null;
  final hasPos = lat != null && lng != null && !(lat == 0 && lng == 0);
  return (jpeg: img.encodeJpg(out, quality: 88), takenAt: takenAt, lat: hasPos ? lat : null, lng: hasPos ? lng : null);
}

/// EXIF ghi "2026:12:24 09:30:00" (giờ máy ảnh, không có múi giờ) → coi là giờ địa phương.
DateTime? _exifDate(String? s) {
  final m = s == null ? null : RegExp(r'(\d{4}):(\d\d):(\d\d) (\d\d):(\d\d):(\d\d)').firstMatch(s);
  if (m == null) return null;
  final n = [for (var i = 1; i <= 6; i++) int.parse(m[i]!)];
  return n[0] < 1990 ? null : DateTime(n[0], n[1], n[2], n[3], n[4], n[5]);
}

double? _coord(img.IfdValue? v, String ref, String negative) {
  if (v == null || v.length < 3 || ref.isEmpty) return null; // thiếu hướng N/S/E/W thì không đoán
  final d = v.toDouble(0) + v.toDouble(1) / 60 + v.toDouble(2) / 3600;
  if (!d.isFinite) return null;
  return ref.toUpperCase().startsWith(negative) ? -d : d;
}

/// Thư mục ảnh của app. CSDL chỉ lưu tên tệp vì đường dẫn sandbox iOS đổi sau mỗi lần cập nhật app.
class PhotoFiles {
  static Directory? _dir;
  static Future<Directory> dir() async =>
      _dir ??= await Directory('${(await getApplicationDocumentsDirectory()).path}/photos').create(recursive: true);

  @visibleForTesting
  static void useDir(Directory d) => _dir = d;

  static Future<void> save(String name, Uint8List bytes) async => File('${(await dir()).path}/$name').writeAsBytes(bytes, flush: true);
  static Future<String> path(String name) async => '${(await dir()).path}/$name';
  static Future<Uint8List?> read(String name) async {
    final f = File('${(await dir()).path}/$name');
    return await f.exists() ? f.readAsBytes() : null;
  }

  static Future<void> delete(String name) async {
    final f = File('${(await dir()).path}/$name');
    if (await f.exists()) await f.delete();
  }
}
