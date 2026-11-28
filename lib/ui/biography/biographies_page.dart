import 'package:flutter/material.dart';

import '../../core/api/api_exception.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../models/entitlement.dart';
import '../../services/biography_api.dart';
import '../../services/membership_api.dart';
import '../../widgets/benefit_widgets.dart';
import '../../widgets/upgrade_prompt.dart';
import 'chapters_page.dart';

/// 传记列表页（GET /api/v1/biographies）。
///
/// AI 生成整本传记是 Premium 专属权益，所以这里在用户点 + 之前就把「这是一项会员功能」
/// 说清楚，并给出 Free/Premium 对比入口；创建或生成被后端拦截时（60000/20004）
/// 弹出同一份对比弹窗，而不是甩一串错误码。
class BiographiesPage extends StatefulWidget {
  const BiographiesPage({super.key});

  @override
  State<BiographiesPage> createState() => _BiographiesPageState();
}

class _BiographiesPageState extends State<BiographiesPage> {
  List<Map<String, dynamic>> _items = [];
  Entitlements _entitlements = Entitlements.empty;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final dataFuture = BiographyApi.instance.list();
      final entitlementsFuture = MembershipApi.instance
          .entitlements()
          .catchError((_) => Entitlements.empty);
      final data = await dataFuture;
      final entitlements = await entitlementsFuture;
      final records = (data is Map<String, dynamic> ? data['records'] : null) as List?;
      if (!mounted) return;
      setState(() {
        _items = records?.whereType<Map<String, dynamic>>().toList() ?? [];
        _entitlements = entitlements;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = e.toString(); _loading = false; });
    }
  }

  Future<void> _create() async {
    final l = AppLocalizations.of(context);
    final controller = TextEditingController(text: l.biographyDefaultTitle);
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.biographyCreateTitle),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: controller,
              decoration: InputDecoration(labelText: l.biographyTitleField)),
          if (!_entitlements.premium) ...[
            const SizedBox(height: 10),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.lock_outline, size: 16, color: themeColor()),
              const SizedBox(width: 6),
              Expanded(
                  child: Text(l.biographiesPremiumOnlyHint,
                      style: Theme.of(context).textTheme.bodySmall)),
            ]),
          ],
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l.actionCancel)),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l.actionConfirm)),
        ],
      ),
    );
    if (ok != true) return;
    try {
      final created = await BiographyApi.instance
          .create({'title': controller.text.trim()});
      if (!mounted) return;
      final id = (created['biographyId'] as num?)?.toInt();
      if (id != null) {
        // 创建后直接发起 AI 生成（202）
        await BiographyApi.instance.generate(id);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l.biographyGenerateStarted)));
      }
      _load();
    } catch (e) {
      if (!mounted) return;
      final handled = await BenefitGuard.handle(context, e,
          entitlements: _entitlements, benefitCode: 'BIOGRAPHY_GENERATE');
      if (!handled && mounted) {
        final message = e is ApiException
            ? e.userFriendlyMessage(l.errorGeneric)
            : e.toString();
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    }
  }

  /// 对已存在的传记发起（重新）AI 生成；权益拦截弹升级对比，其余错误人话展示。
  Future<void> _generate(Map<String, dynamic> b) async {
    final l = AppLocalizations.of(context);
    final id = (b['biographyId'] as num?)?.toInt();
    if (id == null) return;
    final status = b['status']?.toString() ?? '';
    try {
      if (status == 'COMPLETED' || status == 'ARCHIVED') {
        await BiographyApi.instance.regenerate(id);
      } else {
        await BiographyApi.instance.generate(id);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l.biographyGenerateStarted)));
      _load();
    } catch (e) {
      if (!mounted) return;
      final handled = await BenefitGuard.handle(context, e,
          entitlements: _entitlements, benefitCode: 'BIOGRAPHY_GENERATE');
      if (!handled && mounted) {
        final message = e is ApiException
            ? e.userFriendlyMessage(l.errorGeneric)
            : e.toString();
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    }
  }

  /// 状态人话化：后端是 DRAFT/GENERATING/COMPLETED/FAILED 枚举。
  String _statusLabel(AppLocalizations l, String status) => switch (status) {
        'DRAFT' => l.biographyStatusDraft,
        'GENERATING' => l.biographyStatusGenerating,
        'COMPLETED' => l.biographyStatusCompleted,
        'FAILED' => l.biographyStatusFailed,
        _ => status,
      };

  Color themeColor() => Theme.of(context).colorScheme.error;

  Future<void> _openPlans() async {
    await openPlans(context);
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final bio = _entitlements.byCode('BIOGRAPHY_GENERATE');
    return Scaffold(
      appBar: AppBar(title: Text(l.biographiesTitle), actions: [
        if (!_entitlements.premium) const PremiumChip(),
      ]),
      floatingActionButton: FloatingActionButton(
        onPressed: _create,
        child: const Icon(Icons.add),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : ListView(
                  padding: const EdgeInsets.all(12),
                  children: [
                    // 传记是会员专属：先说清楚，再让用户尝试，避免点了才报错。
                    if (!_entitlements.premium) ...[
                      UpgradeCtaCard(
                          entitlements: _entitlements, onUpgrade: _openPlans),
                      const SizedBox(height: 12),
                      if (bio != null && bio.locked)
                        Card(
                          child: ListTile(
                            dense: true,
                            leading: Icon(Icons.lock_outline,
                                color: Theme.of(context).colorScheme.error),
                            title: Text(l.biographiesPremiumOnlyHint,
                                style: Theme.of(context).textTheme.bodyMedium),
                            trailing: TextButton(
                                onPressed: _openPlans,
                                child: Text(l.actionUpgrade)),
                          ),
                        ),
                      const SizedBox(height: 8),
                    ],
                    if (_items.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(l.biographiesEmpty,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium),
                      ),
                    for (final b in _items)
                      Card(
                        child: ListTile(
                          // AI 标识：整本传记由 AI 章节规划 + 生成产出。
                          leading: const Icon(Icons.auto_awesome,
                              color: Colors.amber),
                          title: Text(b['title']?.toString() ?? ''),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l.biographyStatusLine(_statusLabel(
                                  l, b['status']?.toString() ?? '-'))),
                              LinearProgressIndicator(
                                  value:
                                      ((b['progress'] as num?)?.toInt() ?? 0) / 100),
                            ],
                          ),
                          // AI 入口：草稿/失败可生成，已完成可重新生成，生成中显示进度。
                          trailing: b['status']?.toString() == 'GENERATING'
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2))
                              : TextButton.icon(
                                  onPressed: () => _generate(b),
                                  icon: const Icon(Icons.auto_awesome,
                                      size: 18),
                                  label: Text(
                                      b['status']?.toString() == 'COMPLETED' ||
                                              b['status']?.toString() ==
                                                  'ARCHIVED'
                                          ? l.biographyRegenerate
                                          : l.biographyGenerate),
                                ),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => ChaptersPage(
                                    biographyId:
                                        (b['biographyId'] as num).toInt())),
                          ),
                        ),
                      ),
                  ],
                ),
    );
  }
}
