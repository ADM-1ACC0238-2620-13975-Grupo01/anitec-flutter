import 'package:anitec_flutter/livestock/domain/media_url.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const api = 'http://10.0.2.2:5191/api/v1/';

  test('the server root is the API address without /api/v1', () {
    expect(serverRootOf(api), 'http://10.0.2.2:5191/');
    expect(serverRootOf('https://x.com/api/v1'), 'https://x.com/');
  });

  test('a relative path is resolved against the server root', () {
    expect(
      resolveMediaUrl('/uploads/animals/x.jpg', api),
      'http://10.0.2.2:5191/uploads/animals/x.jpg',
    );
    expect(
      resolveMediaUrl('uploads/animals/x.jpg', api),
      'http://10.0.2.2:5191/uploads/animals/x.jpg',
    );
  });

  test('an absolute address stays as it is', () {
    expect(
      resolveMediaUrl('https://cdn.test/a.jpg', api),
      'https://cdn.test/a.jpg',
    );
  });

  test('a blank or missing path gives no address', () {
    expect(resolveMediaUrl(null, api), isNull);
    expect(resolveMediaUrl('  ', api), isNull);
  });
}
