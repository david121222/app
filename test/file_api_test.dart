import 'package:flutter_test/flutter_test.dart';
import 'package:life_story_app/core/config.dart';
import 'package:life_story_app/services/file_api.dart';

/// FileApi.resolveStorageUrl 的单测。
///
/// AppConfig.baseUrl 是编译期常量，未传 --dart-define 时默认
/// http://localhost:8080/api/v1，这里按该默认值断言。
void main() {
  group('resolveStorageUrl', () {
    test('keeps host that is reachable from the device', () {
      const url = 'http://192.168.1.10:9000/files/a.m4a?X-Amz-Signature=1';
      expect(FileApi.resolveStorageUrl(url), url);
    });

    test('keeps the url when host already matches baseUrl', () {
      final host = Uri.parse(AppConfig.baseUrl).host;
      final url = 'http://$host:8080/api/v1/files/local-upload/f1';
      expect(FileApi.resolveStorageUrl(url), url);
    });

    test('rewrites loopback storage url to baseUrl host', () {
      final base = Uri.parse(AppConfig.baseUrl);
      final resolved = Uri.parse(
        FileApi.resolveStorageUrl(
          'http://127.0.0.1:8080/api/v1/files/local-upload/f1',
        ),
      );
      expect(resolved.host, base.host);
      expect(resolved.port, base.port);
      expect(resolved.path, '/api/v1/files/local-upload/f1');
    });

    test('resolves relative storage url against api root', () {
      final base = Uri.parse(AppConfig.baseUrl);
      final resolved = Uri.parse(
        FileApi.resolveStorageUrl('/api/v1/files/local-upload/f1'),
      );
      expect(resolved.host, base.host);
      expect(resolved.path, '/api/v1/files/local-upload/f1');
    });

    test('returns empty input unchanged', () {
      expect(FileApi.resolveStorageUrl(''), '');
    });
  });
}
