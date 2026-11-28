import 'package:flutter_test/flutter_test.dart';
import 'package:life_story_app/services/play_billing_service.dart';

/// PlayBillingService 纯函数单测（payload 解析不依赖平台通道，全平台可跑）。
void main() {
  group('PlayBillingService.productIdFromPayload', () {
    test('parses productId from create-order payload', () {
      const payload =
          '{"orderNo":"NO-1","productId":"premium_monthly","amount":"9.99","currency":"USD"}';
      expect(PlayBillingService.productIdFromPayload(payload), 'premium_monthly');
    });

    test('returns null for null or empty payload', () {
      expect(PlayBillingService.productIdFromPayload(null), isNull);
      expect(PlayBillingService.productIdFromPayload(''), isNull);
    });

    test('returns null for malformed json or non-object', () {
      expect(PlayBillingService.productIdFromPayload('{oops'), isNull);
      expect(PlayBillingService.productIdFromPayload('[1,2]'), isNull);
      expect(PlayBillingService.productIdFromPayload('"premium"'), isNull);
    });

    test('returns null when productId missing or blank', () {
      expect(PlayBillingService.productIdFromPayload('{"orderNo":"NO-1"}'), isNull);
      expect(PlayBillingService.productIdFromPayload('{"productId":""}'), isNull);
      expect(PlayBillingService.productIdFromPayload('{"productId":null}'), isNull);
    });
  });
}