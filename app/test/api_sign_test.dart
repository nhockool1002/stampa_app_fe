import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:stampa/data/api/api_client.dart';

/// Đối chiếu với bản ký Python đã gọi thành công api-center thật (cùng input → cùng chữ ký).
void main() {
  test('Query sắp xếp + encode RFC 3986 (dấu cách → %20, tiếng Việt UTF-8)', () {
    expect(ApiClient.sortedQuery({'q': 'đà lạt mùa hoa', 'country': 'VN', 'limit': 10, 'cursor': null}),
        'country=VN&limit=10&q=%C4%91%C3%A0%20l%E1%BA%A1t%20m%C3%B9a%20hoa');
  });

  test('Chữ ký HMAC-SHA256 khớp canonical string của gateway', () {
    final sig = ApiClient.sign(
      secret: 'secret-xyz',
      method: 'POST',
      path: '/api/v1/stampaapp/search',
      query: 'country=VN&limit=10&q=%C4%91%C3%A0%20l%E1%BA%A1t%20m%C3%B9a%20hoa',
      timestamp: '1797179141',
      nonce: 'abc123',
      body: utf8.encode('{"trip_id":"t1","text":"Đẹp quá!"}'),
    );
    expect(sig, '811f69f532709bfd93ea9c2d29ecdb5e16a545ccfef32fa0943ab4b791f9bf62');
  });
}
