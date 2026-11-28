import '../l10n/gen/app_localizations.dart';

/// 会员权益模型（GET /api/v1/memberships/entitlements）。
///
/// 后端只下发 code + 数值（Free/Premium 各一份 + 本周期用量），文案在这里按当前
/// 语言渲染，因此中英切换不需要重新请求接口。
class EntitlementItem {
  EntitlementItem({
    required this.code,
    required this.kind,
    required this.freeValue,
    required this.premiumValue,
    required this.currentValue,
    required this.period,
    required this.used,
    required this.limit,
    required this.remaining,
    required this.unlimited,
    required this.includedInCurrent,
    required this.locked,
  });

  final String code;

  /// QUOTA（数量额度）或 FEATURE（有/无）。
  final String kind;
  final String freeValue;
  final String premiumValue;
  final String? currentValue;
  final String? period;
  final int? used;
  final int? limit;
  final int? remaining;
  final bool unlimited;
  final bool includedInCurrent;
  final bool locked;

  bool get isQuota => kind == 'QUOTA';

  /// 计量中且没有剩余（用于“今天已经用完”的提示条）。
  bool get exhausted => remaining != null && remaining == 0;

  /// 用量比例 0..1，用于进度条；未计量返回 null。
  double? get ratio {
    final max = limit;
    if (max == null) return null;
    if (max <= 0) return 1;
    return (used ?? 0).clamp(0, max) / max;
  }

  factory EntitlementItem.fromJson(Map<String, dynamic> json) => EntitlementItem(
        code: json['code']?.toString() ?? '',
        kind: json['kind']?.toString() ?? 'FEATURE',
        freeValue: json['freeValue']?.toString() ?? 'false',
        premiumValue: json['premiumValue']?.toString() ?? 'false',
        currentValue: json['currentValue']?.toString(),
        period: json['period']?.toString(),
        used: (json['used'] as num?)?.toInt(),
        limit: (json['limit'] as num?)?.toInt(),
        remaining: (json['remaining'] as num?)?.toInt(),
        unlimited: json['unlimited'] == true,
        includedInCurrent: json['includedInCurrent'] == true,
        locked: json['locked'] == true,
      );

  /// 当前套餐的额度文案，例如 “5 · per day” / “Unlimited” / “Not included”。
  String valueLabel(AppLocalizations l) => _valueLabel(l, currentValue);

  /// Free / Premium 对比表里的两列文案。
  String freeLabel(AppLocalizations l) => _valueLabel(l, freeValue);
  String premiumLabel(AppLocalizations l) => _valueLabel(l, premiumValue);

  String nameLabel(AppLocalizations l) => benefitLabel(l, code);

  bool get isDaily => (period ?? '').split('-').length == 3;

  /// 存储类额度是累计值（不按日/月重置），用量来自 file_record 实际大小。
  bool get isStorage => code == 'AUDIO_STORAGE';

  /// 是否有固定的重置周期。
  bool get isPeriodic => isStorage ? false : period != null;

  /// 数值单位：存储用 MB，其余无单位。
  String get unit => isStorage ? ' MB' : '';

  /// 例如 "12 / 500 MB"、"3 / 5"。
  String usedLabel() => '${used ?? 0}$unit / ${limit ?? 0}$unit';

  String _valueLabel(AppLocalizations l, String? raw) {
    final v = (raw ?? '').trim();
    if (v.isEmpty || v.toLowerCase() == 'false' || v == '0') {
      return l.benefitsNotIncluded;
    }
    if (v.toLowerCase() == 'unlimited') return l.benefitsUnlimited;
    if (v.toLowerCase() == 'true') return l.benefitsIncluded;
    final number = int.tryParse(v);
    if (number == null) return v;
    if (isStorage) return '$v MB';
    return '$v · ${isDaily ? l.quotaPerDay : l.quotaPerMonth}';
  }
}

class Entitlements {
  const Entitlements({
    required this.planCode,
    required this.planName,
    required this.status,
    required this.premium,
    required this.daysRemaining,
    required this.upgradePlanCode,
    required this.upgradePlanName,
    required this.upgradePrice,
    required this.upgradeCurrency,
    required this.lockedCount,
    required this.items,
  });

  final String planCode;
  final String planName;
  final String status;
  final bool premium;
  final int daysRemaining;
  final String? upgradePlanCode;
  final String? upgradePlanName;
  final String? upgradePrice;
  final String? upgradeCurrency;
  final int lockedCount;
  final List<EntitlementItem> items;

  bool get upgradable => !premium && upgradePlanCode != null;

  /// 只展示真正在计量的权益（每日提问、每月整理）。
  List<EntitlementItem> get metered =>
      items.where((item) => item.used != null).toList(growable: false);

  List<EntitlementItem> get lockedItems =>
      items.where((item) => item.locked).toList(growable: false);

  EntitlementItem? byCode(String code) {
    for (final item in items) {
      if (item.code == code) return item;
    }
    return null;
  }

  factory Entitlements.fromJson(Map<String, dynamic> json) {
    final raw = json['items'];
    return Entitlements(
      planCode: json['planCode']?.toString() ?? 'FREE',
      planName: json['planName']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      premium: json['premium'] == true,
      daysRemaining: (json['daysRemaining'] as num?)?.toInt() ?? 0,
      upgradePlanCode: json['upgradePlanCode']?.toString(),
      upgradePlanName: json['upgradePlanName']?.toString(),
      upgradePrice: json['upgradePrice']?.toString(),
      upgradeCurrency: json['upgradeCurrency']?.toString(),
      lockedCount: (json['lockedCount'] as num?)?.toInt() ?? 0,
      items: raw is List
          ? raw
              .whereType<Map<String, dynamic>>()
              .map(EntitlementItem.fromJson)
              .toList(growable: false)
          : const [],
    );
  }

  static const Entitlements empty = Entitlements(
    planCode: 'FREE',
    planName: '',
    status: 'NONE',
    premium: false,
    daysRemaining: 0,
    upgradePlanCode: null,
    upgradePlanName: null,
    upgradePrice: null,
    upgradeCurrency: null,
    lockedCount: 0,
    items: [],
  );
}

/// benefit_code -> 本地化名称。未知编码退化成 Title Case，避免直接暴露枚举名。
String benefitLabel(AppLocalizations l, String code) {
  switch (code) {
    case 'TOPIC_DAILY':
      return l.benefitTopicDaily;
    case 'STORY_MONTHLY':
      return l.benefitStoryMonthly;
    case 'AI_BASIC':
      return l.benefitAiBasic;
    case 'AI_POLISH':
      return l.benefitAiPolish;
    case 'STORY_PERSON':
      return l.benefitStoryPerson;
    case 'TIMELINE':
      return l.benefitTimeline;
    case 'BIOGRAPHY_GENERATE':
      return l.benefitBiography;
    case 'PDF_EXPORT':
      return l.benefitPdfExport;
    case 'EPUB_EXPORT':
      return l.benefitEpubExport;
    case 'AUDIO_STORAGE':
      return l.benefitAudioStorage;
    default:
      return code
          .toLowerCase()
          .split('_')
          .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
          .join(' ');
  }
}

