import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_story_app/core/api/api_exception.dart';
import 'package:life_story_app/core/auth/auth_store.dart';
import 'package:life_story_app/core/auth/session_guard.dart';
import 'package:life_story_app/l10n/gen/app_localizations.dart';
import 'package:life_story_app/ui/login_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 会话失效强制跳登录页的单测：
/// 1) ApiException.isSessionExpired 的错误码分类；
/// 2) SessionGuard.handle 收到 10007/10008 时清 Token 并跳转 LoginPage；
/// 3) 并发失效只跳一次、密码错误不跳、未登录不跳。
void main() {
  group('ApiException.isSessionExpired', () {
    test('10008 Token已过期 (HTTP 401) 是会话失效', () {
      expect(
        ApiException(10008, 'TOKEN_EXPIRED', httpStatus: 401).isSessionExpired,
        isTrue,
      );
    });

    test('10007 Token无效 (HTTP 401) 是会话失效', () {
      expect(
        ApiException(10007, 'TOKEN_INVALID', httpStatus: 401).isSessionExpired,
        isTrue,
      );
    });

    test('没有业务码的裸 401（响应体非 JSON）是会话失效', () {
      expect(
        ApiException(401, 'Request failed (HTTP 401)', httpStatus: 401)
            .isSessionExpired,
        isTrue,
      );
    });

    test('10006 密码错误虽为 401 但不是会话失效', () {
      expect(
        ApiException(10006, 'INVALID_CREDENTIALS', httpStatus: 401)
            .isSessionExpired,
        isFalse,
      );
    });

    test('其他业务错误 / 网络错误不是会话失效', () {
      expect(
        ApiException(10009, 'ACCOUNT_DISABLED', httpStatus: 403).isSessionExpired,
        isFalse,
      );
      expect(
        ApiException(20004, 'BENEFIT_NOT_AVAILABLE', httpStatus: 403)
            .isSessionExpired,
        isFalse,
      );
      expect(ApiException(-1, 'Network request failed').isSessionExpired, isFalse);
    });
  });

  group('SessionGuard.handle', () {
    late GlobalKey<NavigatorState> navigatorKey;

    Widget app() => MaterialApp(
          navigatorKey: navigatorKey,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: Text('home')),
        );

    Future<void> loginAs(WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({
        'auth.accessToken': 'expired-token',
        'auth.refreshToken': 'refresh-token',
        'auth.userId': 42,
      });
      await AuthStore.instance.load();
      expect(AuthStore.instance.isLoggedIn, isTrue);
      await tester.pumpWidget(app());
    }

    /// SnackBar 的自动消失计时器要推进掉，避免测试结束时残留 Timer。
    Future<void> settleSnackBar(WidgetTester tester) async {
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    }

    setUp(() {
      navigatorKey = GlobalKey<NavigatorState>();
      SessionGuard.instance.attach(
        navigatorKey: navigatorKey,
        loginPageBuilder: () => const LoginPage(),
      );
    });

    testWidgets('10008 Token过期：清 Token 并强制回登录页', (tester) async {
      await loginAs(tester);

      await SessionGuard.instance
          .handle(ApiException(10008, 'TOKEN_EXPIRED', httpStatus: 401));
      await tester.pumpAndSettle();

      expect(AuthStore.instance.isLoggedIn, isFalse);
      expect(AuthStore.instance.accessToken, isNull);
      expect(find.byType(LoginPage), findsOneWidget);
      expect(find.text('home'), findsNothing);
      // 跳转后给一条友好提示，而不是页面原本弹的 ApiException(10008, ...) 原文。
      expect(find.textContaining('Session expired'), findsOneWidget);
      await settleSnackBar(tester);
    });

    testWidgets('并发多个失效请求只跳转一次', (tester) async {
      await loginAs(tester);

      final error = ApiException(10007, 'TOKEN_INVALID', httpStatus: 401);
      final first = SessionGuard.instance.handle(error);
      final second = SessionGuard.instance.handle(error);
      await first;
      await second;
      await tester.pumpAndSettle();

      expect(find.byType(LoginPage), findsOneWidget);
      expect(AuthStore.instance.isLoggedIn, isFalse);
      await settleSnackBar(tester);
    });

    testWidgets('10006 密码错误：保持当前页，不动登录态', (tester) async {
      await loginAs(tester);

      await SessionGuard.instance
          .handle(ApiException(10006, 'INVALID_CREDENTIALS', httpStatus: 401));
      await tester.pumpAndSettle();

      expect(find.byType(LoginPage), findsNothing);
      expect(find.text('home'), findsOneWidget);
      expect(AuthStore.instance.isLoggedIn, isTrue);
    });

    testWidgets('非会话类业务错误不跳转', (tester) async {
      await loginAs(tester);

      await SessionGuard.instance
          .handle(ApiException(20004, 'BENEFIT_NOT_AVAILABLE', httpStatus: 403));
      await tester.pumpAndSettle();

      expect(find.byType(LoginPage), findsNothing);
      expect(AuthStore.instance.isLoggedIn, isTrue);
    });

    testWidgets('本就未登录时收到 401 不跳转', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await AuthStore.instance.load();
      expect(AuthStore.instance.isLoggedIn, isFalse);
      await tester.pumpWidget(app());

      await SessionGuard.instance
          .handle(ApiException(10008, 'TOKEN_EXPIRED', httpStatus: 401));
      await tester.pumpAndSettle();

      expect(find.byType(LoginPage), findsNothing);
      expect(find.text('home'), findsOneWidget);
    });
  });
}