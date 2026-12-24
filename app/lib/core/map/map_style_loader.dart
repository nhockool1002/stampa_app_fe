import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../data/local/offline_store.dart';
import 'map_style.dart';

/// Tải style, lưu bản gốc trên máy để mở được khi mất mạng, rồi chuẩn hoá nhãn.
/// Trả null khi không có style nào dùng được → màn hình quay về bản đồ vẽ sẵn.
Future<String?> loadMapStyle(http.Client client, OfflineStore store, List<String> urls, {required bool dark, Duration timeout = const Duration(seconds: 8)}) async {
  for (final url in urls) {
    final key = 'map_style:$url';
    try {
      final res = await client.get(Uri.parse(url)).timeout(timeout);
      if (res.statusCode != 200) throw http.ClientException('HTTP ${res.statusCode}');
      final body = utf8.decode(res.bodyBytes);
      final style = prepareMapStyle(body, dark: dark);
      await store.kvSet(key, body);
      return style;
    } catch (e) {
      debugPrint('map style $url: $e');
    }
    try {
      final saved = await store.kvGet(key);
      if (saved != null && saved.isNotEmpty) return prepareMapStyle(saved, dark: dark);
    } catch (_) {} // bản lưu hỏng → thử URL kế tiếp
  }
  return null;
}
