import 'dart:math' as math;
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/locale_controller.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../services/voice_recording_service.dart';

/// 语音录入页面。
class VoiceInputPage extends StatefulWidget {
  const VoiceInputPage({super.key, this.topicId, this.title});

  final int? topicId;
  final String? title;

  @override
  State<VoiceInputPage> createState() => _VoiceInputPageState();
}

class _VoiceInputPageState extends State<VoiceInputPage> {
  bool _isRecording = false;
  bool _isPaused = false;
  bool _isUploading = false;

  /// start() 已调用但原生录音器尚未就绪（期间计时器还不该走）。
  bool _isStarting = false;
  bool _checkingPermission = true;
  String? _error;
  Duration _recordingDuration = Duration.zero;
  Timer? _timer;
  final _voiceService = VoiceRecordingService.instance;
  final _durationFormat = DateFormat('mm:ss');

  @override
  void initState() {
    super.initState();
    _checkPermission();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _voiceService.dispose();
    super.dispose();
  }

  Future<void> _checkPermission() async {
    setState(() { _checkingPermission = true; _error = null; });
    try {
      final available = await _voiceService.isRecordingAvailable;
      if (!mounted) return;
      final l = AppLocalizations.of(context);
      setState(() {
        _checkingPermission = false;
        if (!available) _error = l.voicePermissionDenied;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _checkingPermission = false;
          _error = AppLocalizations.of(context).voiceUnavailable('$e');
        });
      }
    }
  }

  Future<void> _startRecording() async {
    if (_isStarting || _isRecording || _isUploading) return;
    setState(() {
      _error = null;
      _isPaused = false;
      _isStarting = true;
      _recordingDuration = Duration.zero;
    });

    try {
      // 给 start() 加看门狗：Android 上 AudioRecord 初始化偶发迟迟不返回，
      // 没有超时的话界面就会一直停在 00:00，看起来像“计时不动”。
      final path =
          await _voiceService.startRecording().timeout(const Duration(seconds: 8));
      if (!mounted) return;
      setState(() {
        _isStarting = false;
        _isRecording = true;
      });
      debugPrint('recording started: $path');

      // 计时直接读服务端 Stopwatch，而不是本地每次 +1 秒：
      // 这样即使某个 tick 被模拟器卡顿或长帧挤掉，时间也不会越走越慢。
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted || !_isRecording) return;
        final elapsed = _voiceService.elapsed;
        if (elapsed != _recordingDuration) {
          setState(() => _recordingDuration = elapsed);
        }
      });
    } on TimeoutException {
      if (!mounted) return;
      final l = AppLocalizations.of(context);
      setState(() {
        _isStarting = false;
        _isRecording = false;
        _error = l.voiceStartTimeout;
      });
    } catch (e) {
      if (!mounted) return;
      final l = AppLocalizations.of(context);
      setState(() {
        _isStarting = false;
        _isRecording = false;
        _error = l.voiceStartFailed('$e');
      });
    }
  }

  /// 停止录音并上传。
  ///
  /// 未录音时绝不能调用原生 stop：record_android 的 RecorderWrapper 在从未 start
  /// 过时直接 result.success(null)，Dart 侧只会拿到 null，于是被误报成
  /// “录音文件获取失败”（而且请求根本没发给后端，所以后端没有任何日志）。
  Future<void> _stopRecording() async {
    if (_isUploading) return;
    if (!_isRecording) {
      setState(() => _error = AppLocalizations.of(context).voiceNoActiveRecording);
      return;
    }

    _timer?.cancel();
    // 转写语言在 await 之前取值，避免跨异步间隙使用 BuildContext。
    final asrLanguage =
        LocaleController.asrLanguage(Localizations.localeOf(context));
    setState(() { _isUploading = true; _error = null; });
    try {
      final recording = await _voiceService.stopRecording();
      final result = await _voiceService.recordAndUpload(
        filePath: recording.path,
        topicId: widget.topicId,
        durationSeconds: recording.durationSeconds,
        // 转写语言跟随 App 语言，不再固定 zh-CN。
        language: asrLanguage,
      );
      if (!mounted) return;
      Navigator.of(context).pop({
        'success': true,
        'recordingId': result['recordingId'],
        'taskId': result['taskId'],
        'duration': recording.durationSeconds,
      });
    } catch (e) {
      if (!mounted) return;
      final l = AppLocalizations.of(context);
      setState(() {
        _isStarting = false;
        _isRecording = false;
        _isPaused = false;
        _isUploading = false;
        _error = l.voiceUploadFailed('$e');
      });
    }
  }

  /// 放弃本次录音（删除临时文件）。
  Future<void> _cancelRecording() async {
    _timer?.cancel();
    await _voiceService.cancelRecording();
    if (!mounted) return;
    setState(() {
      _isRecording = false;
      _isPaused = false;
      _recordingDuration = Duration.zero;
    });
  }

  Future<void> _exitPage() async {
    await _voiceService.cancelRecording();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title ?? l.voiceTitle),
        // 录音中途退出也要释放录音器并删掉临时文件，因此自定义返回按钮。
        leading: _isUploading
            ? null
            : IconButton(
                icon: const Icon(Icons.close),
                onPressed: _exitPage,
              ),
      ),
      body: _isUploading
          ? _buildUploadingUI()
          : SafeArea(
              top: false,
              child: _checkingPermission
                  ? const Center(child: CircularProgressIndicator())
                  : _buildRecordingUI(),
            ),
    );
  }

  Widget _buildErrorBanner() {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline, size: 20, color: colorScheme.onErrorContainer),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _error!,
              style: TextStyle(color: colorScheme.onErrorContainer),
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.close, size: 18),
            color: colorScheme.onErrorContainer,
            onPressed: () => setState(() => _error = null),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordingUI() {
    final colorScheme = Theme.of(context).colorScheme;
    // LayoutBuilder + ConstrainedBox(minHeight) + IntrinsicHeight：
    // 内容不足一屏时 Spacer 把录音按钮压在屏幕底部；超出一屏（小屏 / 大字号 /
    // 错误横幅占位）时可以上下滚动，避免“开始录音”按钮被挤出屏幕外点不到。
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: IntrinsicHeight(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  if (_error != null) _buildErrorBanner(),
                  const Spacer(),
                  _buildWaveform(),
                  const SizedBox(height: 24),
                  Text(
                    _durationFormat.format(
                      DateTime.fromMillisecondsSinceEpoch(
                        _recordingDuration.inMilliseconds,
                      ),
                    ),
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: _isPaused
                              ? colorScheme.tertiary
                              : colorScheme.error,
                          fontFeatures: [const FontFeature.tabularFigures()],
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _statusText,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                  ),
                  const Spacer(),
                  if (_isRecording)
                    ..._buildRecordingActions()
                  else
                    ..._buildIdleActions(),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String get _statusText {
    final l = AppLocalizations.of(context);
    if (_isStarting) return l.voiceStarting;
    if (_isRecording) return _isPaused ? l.voicePaused : l.voiceRecording;
    return l.voiceTapToStart;
  }

  /// 录音中：暂停/继续 + 完成并上传。
  List<Widget> _buildRecordingActions() {
    final l = AppLocalizations.of(context);
    return [
      SizedBox(
        width: double.infinity,
        child: _isPaused
            ? FilledButton.icon(
                onPressed: () async {
                  await _voiceService.resumeRecording();
                  if (mounted) setState(() => _isPaused = false);
                },
                icon: const Icon(Icons.play_arrow),
                label: Text(l.voiceResume),
              )
            : OutlinedButton.icon(
                onPressed: () async {
                  await _voiceService.pauseRecording();
                  if (mounted) setState(() => _isPaused = true);
                },
                icon: const Icon(Icons.pause),
                label: Text(l.voicePause),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
      ),
      const SizedBox(height: 12),
      SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: _stopRecording,
          icon: const Icon(Icons.check),
          label: Text(l.voiceFinishUpload),
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
      ),
      const SizedBox(height: 12),
      SizedBox(
        width: double.infinity,
        child: TextButton.icon(
          onPressed: _cancelRecording,
          icon: const Icon(Icons.close),
          label: Text(l.voiceDiscard),
        ),
      ),
    ];
  }

  /// 空闲态：只有“开始录音”，避免误触“完成并上传”导致 stop() 返回 null。
  List<Widget> _buildIdleActions() {
    final l = AppLocalizations.of(context);
    if (_isStarting) {
      return [
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: null,
            icon: const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            label: Text(l.voiceStarting),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
      ];
    }

    return [
      SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: _isCheckingOrBusy ? null : _startRecording,
          icon: const Icon(Icons.mic),
          label: Text(l.voiceStart),
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
      ),
    ];
  }

  bool get _isCheckingOrBusy => _checkingPermission || _isUploading;

  Widget _buildWaveform() {
    return SizedBox(
      height: 80,
      child: CustomPaint(
        painter: _WaveformPainter(
          isRecording: _isRecording && !_isPaused,
          colors: Theme.of(context).colorScheme,
        ),
      ),
    );
  }

  Widget _buildUploadingUI() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(AppLocalizations.of(context).voiceUploading),
        ],
      ),
    );
  }
}

class _WaveformPainter extends CustomPainter {
  final bool isRecording;
  final ColorScheme colors;

  _WaveformPainter({
    required this.isRecording,
    required this.colors,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const barCount = 30;
    final barWidth = size.width / barCount;
    final maxHeight = size.height * 0.8;

    if (isRecording) {
      final now = DateTime.now().millisecondsSinceEpoch;
      for (var i = 0; i < barCount; i++) {
        final seed = (now / 100 * (i + 1)) % 1000;
        final height = (seed / 1000 * maxHeight).clamp(4.0, maxHeight);
        final x = i * barWidth + barWidth / 2;
        final y = size.height / 2;
        canvas.drawLine(
          Offset(x, y - height / 2),
          Offset(x, y + height / 2),
          Paint()
            ..color = colors.error.withValues(alpha: 0.5 + (height / maxHeight) * 0.5)
            ..strokeWidth = 3
            ..strokeCap = StrokeCap.round,
        );
      }
    } else {
      for (var i = 0; i < barCount; i++) {
        final height = (math.sin(i * 0.5) * 0.3 + 0.5) * maxHeight;
        final x = i * barWidth + barWidth / 2;
        final y = size.height / 2;
        canvas.drawLine(
          Offset(x, y - height / 2),
          Offset(x, y + height / 2),
          Paint()
            ..color = colors.onSurfaceVariant.withValues(alpha: 0.4)
            ..strokeWidth = 3
            ..strokeCap = StrokeCap.round,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
