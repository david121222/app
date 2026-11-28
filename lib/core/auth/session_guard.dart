import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../api/api_exception.dart';
import 'auth_store.dart';

/// 会话失效统一出口：收到会话类错误（业务码 10007 Token无效 / 10008 Token已过期
/// 或裸 401）时，清空本地登录态并强制跳回登录页。
///
/// 由 `ApiClient` 在抛出 [ApiException] 前调用（fire-and-forget），页面各自的
/// catch 无需重复处理；并发请求同时失效时只跳转一次（[_redirecting] + 先清
/// Token，后续失败会因 `isLoggedIn == false` 直接跳过）。
class SessionGuard {
  SessionGuard._();
  static final SessionGuard instance = SessionGuard._();

  /// 全局导航器（main.dart 挂到 MaterialApp），core 层不持有 BuildContext。
  GlobalKey<NavigatorState>? _navigatorKey;

  /// 登录页构造器，由 main.dart 注入，避免 core 反向依赖 ui。
  Widget Function()? _loginPageBuilder;

  bool _redirecting = false;

  /// main.dart 启动时注册；未注册时只清登录态、不做跳转。
  void attach({
    required GlobalKey<NavigatorState> navigatorKey,
    required Widget Function() loginPageBuilder,
  }) {
    _navigatorKey = navigatorKey;
    _loginPageBuilder = loginPageBuilder;
  }

  /// 处理一个 API 异常；非会话失效、未登录或正在跳转时什么都不做。
  Future<void> handle(ApiException error) async {
    if (!error.isSessionExpired) return;
    if (_redirecting || !AuthStore.instance.isLoggedIn) return;
    _redirecting = true;
    try {
      // clear() 会同步置空内存里的 Token，随后到达的并发失败会因
      // isLoggedIn == false 被挡在上面；这里先发起、最后 await。
      final cleared = AuthStore.instance.clear();
      final state = _navigatorKey?.currentState;
      if (state == null) {
        await cleared;
        return;
      }
      // 跳转前先取好 context 相关的值，避免 await 之后再碰 BuildContext。
      final messenger = ScaffoldMessenger.maybeOf(state.context);
      final message =
          Localizations.of<AppLocalizations>(state.context, AppLocalizations)
              ?.sessionExpired;
      messenger?.clearSnackBars();
      state.pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => _loginPageBuilder!()),
        (route) => false,
      );
      // 跳转后补一条友好提示，替代页面自己弹的 ApiException(10008, ...) 原文。
      messenger?.showSnackBar(SnackBar(
        content: Text(message ?? 'Session expired. Please sign in again.'),
      ));
      await cleared;
    } finally {
      _redirecting = false;
    }
  }
}