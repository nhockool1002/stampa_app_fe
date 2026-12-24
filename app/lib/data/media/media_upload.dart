import 'dart:async';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

import '../api/api_client.dart';
import '../repository.dart';

/// REQUEST_MEDIA_UPLOAD → PUT thẳng lên kho lưu trữ (URL ký sẵn, hết hạn 15 phút) → trả về `media_id`.
/// [purpose]: `trip_photo` | `avatar`.
Future<String> uploadMedia(StampaRepository repo, http.Client client, Uint8List jpeg, {required String purpose}) async {
  final d = await repo.send('REQUEST_MEDIA_UPLOAD', {
    'purpose': purpose,
    'content_type': 'image/jpeg',
    'size_bytes': jpeg.length,
    'sha256': sha256.convert(jpeg).toString(),
    'count': 1,
  });
  final up = d is Map ? (d['uploads'] as List?)?.firstOrNull : null;
  if (up is! Map || up['upload_url'] == null || up['media_id'] == null) {
    throw ApiException(502, 'BAD_RESPONSE', 'Máy chủ chưa cấp được đường dẫn tải ảnh.');
  }
  final http.Response res;
  try {
    res = await client
        .put(Uri.parse('${up['upload_url']}'),
            headers: {for (final e in (up['headers'] as Map? ?? const {'Content-Type': 'image/jpeg'}).entries) '${e.key}': '${e.value}'}, body: jpeg)
        .timeout(const Duration(seconds: 90));
  } catch (_) {
    throw ApiException(0, 'NETWORK', 'Mất kết nối khi đang tải ảnh lên.');
  }
  if (res.statusCode < 200 || res.statusCode >= 300) {
    throw ApiException(502, 'MEDIA_UPLOAD_FAILED', 'Kho ảnh từ chối tệp (HTTP ${res.statusCode}).');
  }
  return '${up['media_id']}';
}
