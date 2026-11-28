import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 应用语言控制（业务要求：中英双语，英文为主语言）。
///
/// 默认英文：海外用户是主要受众，且后端下发的会员/权益文案是中文编码，
/// 因此所有 UI 文案都走 AppLocalizations，不依赖系统语言。
/// 用户手动切换后写入 SharedPreferences，下次启动保持。
class LocaleController extends ValueNotifier<Locale> {
  LocaleController._(super.locale);

  static final LocaleController instance = LocaleController._(_default);

  static const _key = 'app.locale';

  /// 英文为默认语言；只有用户显式选择中文时才使用中文。
  static const _default = Locale('en');

  static const supported = <Locale>[Locale('en'), Locale('zh')];

  bool get isChinese => value.languageCode == 'zh';

  Future<void> load() async {
    final sp = await SharedPreferences.getInstance();
    final code = sp.getString(_key);
    if (code == 'zh') {
      value = const Locale('zh');
    } else if (code == 'en') {
      value = _default;
    }
  }

  Future<void> use(Locale locale) async {
    value = locale;
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_key, locale.languageCode);
  }

  /// 语义别名：Profile 页的语言选择入口。
  Future<void> setLocale(Locale locale) => use(locale);

  /// 语音转写语言（后端 /recordings 的 language 字段使用 BCP-47）。
  ///
  /// 跟随 App 语言：选英文就用 en-US 转写，否则用 zh-CN，
  /// 避免中文默认值把英文录音送去中文模型转写。
  static String asrLanguage(Locale locale) =>
      locale.languageCode == 'zh' ? 'zh-CN' : 'en-US';

  Future<void> toggle() =>
      use(isChinese ? _default : const Locale('zh'));
}
