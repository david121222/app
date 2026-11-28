import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_story_app/l10n/gen/app_localizations.dart';
import 'package:life_story_app/models/entitlement.dart';
import 'package:life_story_app/widgets/benefit_widgets.dart';

/// 会员权益（Free vs Premium）的单测。
///
/// 后端 /memberships/entitlements 只下发 code + 数值，不下发自然语言，
/// 因此「免费版和付费版到底差在哪」完全由客户端渲染，中英必须各自成立。
const _payload = <String, dynamic>{
  'planCode': 'FREE',
  'planName': 'Free',
  'status': 'NONE',
  'premium': false,
  'daysRemaining': 0,
  'upgradePlanCode': 'PREMIUM_MONTHLY',
  'upgradePlanName': 'Premium Monthly',
  'upgradePrice': 9.90,
  'upgradeCurrency': 'USD',
  'lockedCount': 1,
  'items': [
    {
      'code': 'TOPIC_DAILY',
      'kind': 'QUOTA',
      'freeValue': '1',
      'premiumValue': 'unlimited',
      'currentValue': '1',
      'period': '2026-09-29',
      'used': 1,
      'limit': 1,
      'remaining': 0,
      'unlimited': false,
      'includedInCurrent': true,
      'locked': false,
    },
    {
      'code': 'STORY_MONTHLY',
      'kind': 'QUOTA',
      'freeValue': '5',
      'premiumValue': 'unlimited',
      'currentValue': '5',
      'period': '2026-09',
      'used': 2,
      'limit': 5,
      'remaining': 3,
      'unlimited': false,
      'includedInCurrent': true,
      'locked': false,
    },
    {
      'code': 'BIOGRAPHY_GENERATE',
      'kind': 'FEATURE',
      'freeValue': 'false',
      'premiumValue': 'true',
      'currentValue': null,
      'period': null,
      'used': null,
      'limit': null,
      'remaining': null,
      'unlimited': false,
      'includedInCurrent': false,
      'locked': true,
    },
  ],
};

// 语言特定子类未从 barrel 文件导出，用生成的 lookupAppLocalizations 取实例。
final _en = lookupAppLocalizations(const Locale('en'));
final _zh = lookupAppLocalizations(const Locale('zh'));

Widget _host(Widget child, {Locale locale = const Locale('en')}) => MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    );

void main() {
  group('Entitlements.fromJson', () {
    final data = Entitlements.fromJson(_payload);

    test('keeps membership + upgrade info needed by the upgrade card', () {
      expect(data.premium, isFalse);
      expect(data.upgradable, isTrue);
      expect(data.upgradePlanCode, 'PREMIUM_MONTHLY');
      expect(data.upgradePrice, '9.9');
      expect(data.upgradeCurrency, 'USD');
      expect(data.lockedCount, 1);
    });

    test('separates metered usage from locked features', () {
      expect(data.metered.map((i) => i.code), ['TOPIC_DAILY', 'STORY_MONTHLY']);
      expect(data.lockedItems.single.code, 'BIOGRAPHY_GENERATE');
      expect(data.byCode('UNKNOWN'), isNull);
    });

    test('daily quota is exhausted and counted per day', () {
      final topic = data.byCode('TOPIC_DAILY')!;
      expect(topic.isDaily, isTrue);
      expect(topic.exhausted, isTrue);
      expect(topic.remaining, 0);
      expect(topic.ratio, 1.0);
    });

    test('monthly quota keeps remaining headroom', () {
      final story = data.byCode('STORY_MONTHLY')!;
      expect(story.isDaily, isFalse);
      expect(story.exhausted, isFalse);
      expect(story.remaining, 3);
      expect(story.ratio, closeTo(0.4, 0.001));
    });

    test('empty payload degrades gracefully', () {
      const empty = Entitlements.empty;
      expect(empty.items, isEmpty);
      expect(empty.metered, isEmpty);
      expect(empty.upgradable, isFalse);
      expect(Entitlements.fromJson(const {}).planCode, 'FREE');
    });
  });

  group('value labels', () {
    final data = Entitlements.fromJson(_payload);

    test('english renders quota, unlimited and not-included', () {
      final topic = data.byCode('TOPIC_DAILY')!;
      expect(topic.freeLabel(_en), '1 · ${_en.quotaPerDay}');
      expect(topic.premiumLabel(_en), _en.benefitsUnlimited);

      final biography = data.byCode('BIOGRAPHY_GENERATE')!;
      expect(biography.freeLabel(_en), _en.benefitsNotIncluded);
      expect(biography.premiumLabel(_en), _en.benefitsIncluded);
      expect(biography.nameLabel(_en), _en.benefitBiography);
    });

    test('chinese renders the same payload in chinese', () {
      final topic = data.byCode('TOPIC_DAILY')!;
      expect(topic.freeLabel(_zh), '1 · ${_zh.quotaPerDay}');
      expect(topic.premiumLabel(_zh), _zh.benefitsUnlimited);
      expect(data.byCode('STORY_MONTHLY')!.freeLabel(_zh),
          '5 · ${_zh.quotaPerMonth}');
    });

    test('audio storage is rendered as megabytes, not as a count', () {
      final item = EntitlementItem.fromJson(const {
        'code': 'AUDIO_STORAGE',
        'kind': 'QUOTA',
        'freeValue': '500',
        'premiumValue': 'unlimited',
      });
      expect(item.freeLabel(_en), '500 MB');
      expect(item.premiumLabel(_en), _en.benefitsUnlimited);
    });
  });

  group('widgets', () {
    testWidgets('comparison table shows both plans side by side',
        (tester) async {
      final data = Entitlements.fromJson(_payload);
      await tester.pumpWidget(_host(PlanComparisonTable(entitlements: data)));

      expect(find.text(_en.benefitsComparisonTitle), findsOneWidget);
      expect(find.text(_en.planFreeName), findsOneWidget);
      // 差异必须一眼可见：Premium 无限、Free 不含传记。
      expect(find.text(_en.benefitsUnlimited), findsWidgets);
      expect(find.text(_en.benefitsNotIncluded), findsWidgets);
      expect(find.byIcon(Icons.lock_outline), findsOneWidget);
    });

    testWidgets('exhausted quota offers an upgrade action', (tester) async {
      var tapped = 0;
      final item = Entitlements.fromJson(_payload).byCode('TOPIC_DAILY')!;
      await tester.pumpWidget(
          _host(QuotaTile(item: item, onUpgrade: () => tapped++)));

      // 额度用尽时必须显式给出 1/1 与升级入口（storage/单位由 model 统一格式化）。
      expect(find.text(item.usedLabel()), findsOneWidget);
      expect(find.text(_en.quotaRemaining(0)), findsOneWidget);

      await tester.tap(find.text(_en.actionUpgrade));
      expect(tapped, 1);
    });

    testWidgets('unlimited quota shows no lock or upgrade nudge',
        (tester) async {
      final unlimitedItem = EntitlementItem.fromJson(const {
        'code': 'TOPIC_DAILY',
        'kind': 'QUOTA',
        'freeValue': '1',
        'premiumValue': 'unlimited',
        'currentValue': 'unlimited',
        'period': '2026-09-29',
        'used': 7,
        'unlimited': true,
        'includedInCurrent': true,
        'locked': false,
      });
      await tester.pumpWidget(
          _host(QuotaTile(item: unlimitedItem, onUpgrade: () => {})));

      expect(find.text(_en.benefitsUnlimited), findsOneWidget);
      expect(find.text(_en.actionUpgrade), findsNothing);
    });
  });
}
