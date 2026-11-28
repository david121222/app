import 'package:shared_preferences/shared_preferences.dart';

/// 全局配置：后端地址。
///
/// 默认使用 https://www.devilwang.top/api/v1，可通过以下方式覆盖：
/// 1. 编译期：`flutter run --dart-define=API_BASE_URL=<url>`（重新编译生效）
/// 2. 运行期：调用 [AppConfig.setBaseUrl] 并持久化到 SharedPreferences（无需重新编译，下次启动即生效）
///
/// 运行期优先级高于编译期，即：若 SharedPreferences 中已保存自定义地址，
/// 则以保存的地址为准，否则回退到编译期的 `API_BASE_URL`（最终回退到默认值）。
///
/// Android 侧还需要安装包带有 INTERNET 权限（已声明在
/// android/app/src/main/AndroidManifest.xml），明文 HTTP 的放行范围见
/// android/app/src/main/res/xml/network_security_config.xml。
class AppConfig {
  static const String _kBaseUrl = 'app.apiBaseUrl';

  /// 编译期默认值（通过 --dart-define=API_BASE_URL 覆盖，最终回退到 https://www.devilwang.top/api/v1）。
  static const String _defaultBaseUrl =
      String.fromEnvironment('API_BASE_URL', defaultValue: 'https://www.devilwang.top/api/v1');

  static String? _overrideBaseUrl;

  /// 当前生效的后端基础地址。
  ///
  /// 优先级：运行期显式设置 > SharedPreferences 持久化值 > 编译期 --dart-define / 默认值。
  static String get baseUrl {
    if (_overrideBaseUrl != null && _overrideBaseUrl!.isNotEmpty) {
      return _overrideBaseUrl!;
    }
    return _persistedBaseUrl ?? _defaultBaseUrl;
  }

  /// SharedPreferences 中持久化的基础地址（懒加载）。
  static String? _persistedBaseUrl;

  /// 从 SharedPreferences 加载已保存的基础地址。
  static Future<void> loadBaseUrl() async {
    final sp = await SharedPreferences.getInstance();
    _persistedBaseUrl = sp.getString(_kBaseUrl);
  }

  /// 设置（并持久化）自定义基础地址。设置后立即生效，下次启动也会读取该值。
  static Future<void> setBaseUrl(String url) async {
    _overrideBaseUrl = url;
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kBaseUrl, url);
    _persistedBaseUrl = url;
  }

  /// 清除自定义基础地址，恢复到编译期默认值（或 SharedPreferences 中之前保存的值）。
  static Future<void> clearBaseUrl() async {
    _overrideBaseUrl = null;
    final sp = await SharedPreferences.getInstance();
    await sp.remove(_kBaseUrl);
    _persistedBaseUrl = null;
  }
}
