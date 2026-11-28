import 'package:flutter/material.dart';

import '../../core/api/api_exception.dart';
import '../../core/auth/auth_store.dart';
import '../../core/locale_controller.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../services/auth_api.dart';
import '../../services/membership_api.dart';
import '../../services/payment_api.dart';
import '../../services/user_api.dart';
import '../../models/entitlement.dart';
import '../../widgets/benefit_widgets.dart';
import '../../widgets/upgrade_prompt.dart';
import '../login_page.dart';
import '../membership/benefits_page.dart';

/// 我的页（GET /api/v1/users/me + /api/v1/memberships/entitlements）。
///
/// 会员相关的入口在这里要足够显眼：套餐状态 + 已锁定功能数量 + 权益页入口 + 语言切换。
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Map<String, dynamic>? _profile;
  Entitlements _entitlements = Entitlements.empty;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final profile = await UserApi.instance.me();
      final entitlements = await MembershipApi.instance
          .entitlements()
          .catchError((_) => Entitlements.empty);
      if (!mounted) return;
      setState(() {
        _profile = profile;
        _entitlements = entitlements;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openBenefits() async {
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const BenefitsPage()));
    if (mounted) _load();
  }

  Future<void> _editProfile() async {
    final l = AppLocalizations.of(context);
    final controller =
        TextEditingController(text: _profile?['nickname']?.toString() ?? '');
    final intro = TextEditingController(
        text: _profile?['introduction']?.toString() ?? '');
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.profileEditTitle),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: controller,
              decoration: InputDecoration(labelText: l.profileNickname)),
          const SizedBox(height: 8),
          TextField(controller: intro,
              decoration: InputDecoration(labelText: l.profileIntroduction)),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
              child: Text(l.actionCancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true),
              child: Text(l.actionSave)),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await UserApi.instance.updateMe({
        'nickname': controller.text.trim(),
        'introduction': intro.text.trim(),
      });
      _load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  Future<void> _logout() async {
    try {
      await AuthApi.instance.logout();
    } catch (_) {
      // Token 已失效时 SessionGuard 会清登录态并强制回登录页；
      // 网络失败时 AuthApi.logout 也在 finally 里做了本地清除。
      // 两种情况都按「已退出」继续走下面的跳转即可。
    }
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginPage()), (_) => false);
  }

  Future<void> _deleteAccount() async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.profileDeleteTitle),
        content: Text(l.profileDeleteConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
              child: Text(l.actionCancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true),
              child: Text(l.profileDeleteConfirmAction)),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await UserApi.instance.deleteMe(null);
      await AuthStore.instance.clear();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginPage()), (_) => false);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  /// 语言切换：英文为默认语言，选择后持久化。
  /// Refund request: enter order number, call backend refund API,
  /// show user-friendly message instead of raw error codes.
  Future<void> _refundOrder() async {
    final l = AppLocalizations.of(context);
    final orderNoCtrl = TextEditingController();
    final reasonCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.refundTitle),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
            controller: orderNoCtrl,
            decoration: InputDecoration(
              labelText: l.refundOrderNoHint,
              hintText: l.refundOrderNoHint,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: reasonCtrl,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: l.refundReasonHint,
            ),
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l.actionCancel)),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l.refundSubmit)),
        ],
      ),
    );
    if (ok != true) return;
    final orderNo = orderNoCtrl.text.trim();
    if (orderNo.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(l.refundOrderNoHint)));
      }
      return;
    }
    try {
      await PaymentApi.instance.refund(orderNo, reason: reasonCtrl.text.trim());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(l.refundSuccess)));
    } catch (e) {
      if (!mounted) return;
      final msg = e is ApiException
          ? e.userFriendlyMessage(l.errorGeneric)
          : l.errorGeneric;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(msg),
          backgroundColor: Theme.of(context).colorScheme.error));
    }
  }

  Future<void> _pickLanguage() async {
    final l = AppLocalizations.of(context);
    final current = LocaleController.instance.value.languageCode;
    final chosen = await showDialog<String>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text(l.languageTitle),
        children: [
          RadioGroup<String>(
            groupValue: current,
            onChanged: (code) =>
                Navigator.pop(dialogContext, code ?? current),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              RadioListTile<String>(
                value: 'en',
                title: Text(l.languageEnglish),
              ),
              RadioListTile<String>(
                value: 'zh',
                title: Text(l.languageChinese),
              ),
            ]),
          ),
        ],
      ),
    );
    if (chosen != null) {
      await LocaleController.instance.use(Locale(chosen));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final premium = _entitlements.premium;
    return Scaffold(
      appBar: AppBar(title: Text(l.profileTitle)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.person)),
                    title: Text(
                        _profile?['nickname']?.toString() ?? l.profileNoNickname),
                    subtitle: Text(_profile?['account']?.toString() ?? ''),
                    trailing: TextButton(
                        onPressed: _editProfile, child: Text(l.actionEdit)),
                  ),
                ),
                const SizedBox(height: 12),
                // 会员状态卡：当前套餐 + 还锁着多少项 + 一键查看权益。
                Card(
                  color: premium ? const Color(0xFFFFF7E0) : null,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Icon(Icons.workspace_premium,
                                color: premium ? Colors.amber.shade900 : null),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(premium ? _entitlements.planName : l.planFreeName,
                                  style: theme.textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w700)),
                            ),
                            if (premium) const PremiumChip(),
                          ]),
                          const SizedBox(height: 4),
                          Text(
                            premium
                                ? l.planDaysRemaining(_entitlements.daysRemaining)
                                : l.profileBenefitsEntryDesc,
                            style: theme.textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 10),
                          Row(children: [
                            Expanded(
                              child: Text(
                                  l.benefitsLockedCount(_entitlements.lockedCount),
                                  style: theme.textTheme.bodySmall),
                            ),
                            FilledButton.tonal(
                              onPressed: _openBenefits,
                              child: Text(l.actionViewBenefits),
                            ),
                          ]),
                        ]),
                  ),
                ),
                if (!premium) ...[
                  const SizedBox(height: 12),
                  UpgradeCtaCard(
                      entitlements: _entitlements, onUpgrade: _openBenefits),
                ],
                const SizedBox(height: 12),
                Card(
                  child: Column(children: [
                    ListTile(
                      leading: const Icon(Icons.card_giftcard_outlined),
                      title: Text(l.profileBenefitsEntry),
                      subtitle: Text(l.profileBenefitsEntryDesc),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _openBenefits,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.translate),
                      title: Text(l.profileLanguage),
                      subtitle: Text(LocaleController.instance.value.languageCode ==
                              'zh'
                          ? l.languageChinese
                          : l.languageEnglish),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _pickLanguage,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.logout),
                      title: Text(l.profileLogout),
                      onTap: _logout,
                    ),
                    ListTile(
                      leading: const Icon(Icons.delete_forever, color: Colors.red),
                      title: Text(l.profileDeleteTitle,
                          style: const TextStyle(color: Colors.red)),
                      onTap: _deleteAccount,
                    ),
                  ]),
                ),
              ],
            ),
    );
  }
}
