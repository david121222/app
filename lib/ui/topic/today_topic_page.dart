import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../models/entitlement.dart';
import '../../services/membership_api.dart';
import '../../services/topic_api.dart';
import '../../widgets/benefit_widgets.dart';
import '../../widgets/upgrade_prompt.dart';
import '../topic/voice_input_page.dart';

class TodayTopicPage extends StatefulWidget {
  const TodayTopicPage({super.key});

  @override
  State<TodayTopicPage> createState() => _TodayTopicPageState();
}

class _TodayTopicPageState extends State<TodayTopicPage> {
  Map<String, dynamic>? _topic;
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
      final topic = await TopicApi.instance.today();
      // 权益拉取失败不影响主流程，只是不显示额度条。
      final entitlements = await MembershipApi.instance
          .entitlements()
          .catchError((_) => Entitlements.empty);
      if (!mounted) return;
      setState(() {
        _topic = topic;
        _entitlements = entitlements;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = e.toString(); _loading = false; });
    }
  }

  int get _topicId => (_topic!['topicId'] as num).toInt();

  /// 进入语音录入页，返回页面结果（用户放弃时为 null）。
  Future<Map<String, dynamic>?> _toVoiceInput(
      BuildContext context, int topicId, String title) async {
    return Navigator.of(context).push<Map<String, dynamic>>(
      MaterialPageRoute(
        builder: (context) => VoiceInputPage(topicId: topicId, title: title),
      ),
    );
  }

  /// 统一展示错误：权益类错误弹升级引导，其余按文案展示。
  void _showError(Object e) {
    if (!mounted) return;
    BenefitGuard.handle(context, e,
            entitlements: _entitlements, benefitCode: 'TOPIC_DAILY')
        .then((handled) {
      if (handled || !mounted) return;
      final errStr = e.toString();
      setState(() => _error = errStr.contains('409')
          ? AppLocalizations.of(context).topicAlreadyDone
          : errStr);
    });
  }

  /// 录音回答并完成选题。
  ///
  /// 只有录音真正上传成功（VoiceInputPage 带 success 返回）才调用 complete，
  /// 否则上传失败也会把选题标记为完成，留下“已完成但没有录音”的脏数据。
  Future<void> _recordAndComplete() async {
    final l = AppLocalizations.of(context);
    final topicId = _topicId;
    try {
      if (!await TopicApi.instance.canOperate(topicId)) {
        if (mounted) setState(() => _error = l.topicAlreadyDone);
        return;
      }
    } catch (e) {
      _showError(e);
      return;
    }

    if (!mounted) return;
    final result = await _toVoiceInput(context, topicId, l.topicVoiceAnswer);
    if (result == null || result['success'] != true) return;

    try {
      await TopicApi.instance.complete(topicId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l.topicUploadSuccess(result['taskId'].toString())),
          backgroundColor: Colors.green,
        ),
      );
      await _load();
    } catch (e) {
      _showError(e);
    }
  }

  /// 跳过选题：直接调用 skip（原先会先打开录音页，属于误用）。
  Future<void> _skipTopic() async {
    final l = AppLocalizations.of(context);
    final topicId = _topicId;
    try {
      if (!await TopicApi.instance.canOperate(topicId)) {
        if (mounted) setState(() => _error = l.topicAlreadyDone);
        return;
      }
      await TopicApi.instance.skip(topicId);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.topicSkipped)));
      await _load();
    } catch (e) {
      _showError(e);
    }
  }
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final quota = _entitlements.byCode('TOPIC_DAILY');
    return Scaffold(
      appBar: AppBar(title: Text(l.topicTitle), actions: [
        if (!_entitlements.premium)
          const Padding(
            padding: EdgeInsets.only(right: 12),
            child: Center(child: PremiumChip()),
          ),
      ]),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null && _topic == null
              ? Center(child: Text(_error!))
              // LayoutBuilder + ConstrainedBox(minHeight) + IntrinsicHeight：
              // 内容不足一屏时按钮贴底；小屏 / 大字号 / 错误提示占位导致内容
              // 超过一屏时可以滚动，避免“录音回答”按钮被挤出屏幕点不到。
              : LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: constraints.maxHeight),
                      child: IntrinsicHeight(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (_topic == null) ...[
                                Text(l.topicNoTopic),
                              ] else ...[
                                Card(
                                  child: Padding(
                                    padding: const EdgeInsets.all(20),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(_topic!['title']?.toString() ?? '',
                                            style: Theme.of(context).textTheme.headlineSmall),
                                        const SizedBox(height: 12),
                                        Text(_topic!['question']?.toString() ?? '',
                                            style: Theme.of(context).textTheme.bodyLarge),
                                        if (_topic!['lifeStage'] != null)
                                          Chip(label: Text(_topic!['lifeStage'].toString())),
                                      ],
                                    ),
                                  ),
                                ),
                                // 额度可见：今天还能回答几个问题（Premium 显示 Unlimited）。
                                if (quota != null) ...[
                                  const SizedBox(height: 8),
                                  QuotaTile(item: quota, onUpgrade: _openPlans),
                                ],
                                const Spacer(),
                                Row(children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: _skipTopic,
                                      icon: const Icon(Icons.skip_next),
                                      label: Text(l.topicSkip),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: FilledButton.icon(
                                      onPressed: _recordAndComplete,
                                      icon: const Icon(Icons.mic),
                                      label: Text(l.topicRecordAnswer),
                                    ),
                                  ),
                                ]),
                                if (!_entitlements.premium) ...[
                                  const SizedBox(height: 8),
                                  Text(l.topicNextPromptLocked,
                                      textAlign: TextAlign.center,
                                      style: Theme.of(context).textTheme.bodySmall),
                                ],
                              ],
                              if (_error != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 12),
                                  child: Text(_error!, style: const TextStyle(color: Colors.red)),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
    );
  }

  Future<void> _openPlans() async {
    await openPlans(context);
    if (mounted) _load();
  }
}
