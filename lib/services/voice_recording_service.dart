import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';

import '../services/file_api.dart';
import '../services/recording_api.dart';

/// 一次录音的结果。
class RecordingResult {
  const RecordingResult({
    required this.path,
    required this.durationSeconds,
    required this.fileSize,
  });

  /// 录音文件绝对路径（一定存在且大小 > 0）。
  final String path;

  /// 录音时长（秒），由录音期间的计时得到，不靠文件大小猜。
  final int durationSeconds;

  /// 文件字节数。
  final int fileSize;
}

/// 录音服务封装（设计文档 §102 - §106）。
///
/// 关于 record 6.x / record_android 1.5.x 的两个坑（都会表现为
/// “录音文件获取失败” 而后端完全没有日志，因为请求根本没发出去）：
///
/// 1. 原生侧 `RecorderWrapper.stop()` 在“从未 start 过”时直接
///    `result.success(null)`，Dart 侧只会拿到 null，不会抛异常。
///    因此这里必须自己记住 start 时传入的 path，并以此为准校验文件。
/// 2. 录音线程内部失败（模拟器无麦克风、MediaCodec 不支持等）只通过
///    [AudioRecorder.onStateChanged] 的错误事件上报，start/stop 的返回值
///    里看不到，必须订阅并接住，否则只能看到“文件不存在”。
class VoiceRecordingService {
  VoiceRecordingService._();
  static final VoiceRecordingService instance = VoiceRecordingService._();

  /// 与后端 FileService 的 STORY_AUDIO 校验保持一致的录音参数。
  static const int _bitRate = 128000;
  static const int _sampleRate = 44100;

  final _record = AudioRecorder();
  final _fileApi = FileApi.instance;
  final _recordingApi = RecordingApi.instance;

  StreamSubscription<RecordState>? _stateSub;
  Object? _recorderError;

  /// 本次 start() 指定的输出路径；stop() 返回 null 时以此为准。
  String? _currentPath;
  final Stopwatch _stopwatch = Stopwatch();

  /// 检查是否具备录音权限。
  Future<bool> get isRecordingAvailable => _record.hasPermission();

  /// 是否正在录音（含暂停）。
  bool get isRecording => _currentPath != null;

  /// 本次录音已经过的时长（由 [Stopwatch] 给出，不靠 UI 侧累加 tick）。
  /// 暂停期间不增长，未在录音时返回上次停止时的值。
  Duration get elapsed => _stopwatch.elapsed;

  /// 平台侧最近一次录音错误（正常为 null）。
  Object? get recorderError => _recorderError;

  /// 订阅平台侧录音状态，把异步错误（只会从这里冒出来）记到 [_recorderError]。
  void _listenState() {
    _stateSub?.cancel();
    _recorderError = null;
    _stateSub = _record.onStateChanged().listen(
      (state) => debugPrint('record state: $state'),
      onError: (Object error, StackTrace _) {
        _recorderError = error;
        debugPrint('record state error: $error');
      },
    );
  }

  /// 开始录音，返回输出文件路径。
  Future<String> startRecording() async {
    if (!await _record.hasPermission()) {
      throw Exception('Microphone permission denied — allow the microphone permission in system settings');
    }

    // 上一段录音没走完就先静默停掉，避免平台侧残留录音线程。
    await _silentStop();

    final directory = await getTemporaryDirectory();
    final path = '${directory.path}/recording_${DateTime.now().millisecondsSinceEpoch}.m4a';

    _currentPath = path;
    _recorderError = null;
    _listenState();

    try {
      await _record.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: _bitRate,
          sampleRate: _sampleRate,
          numChannels: 1,
        ),
        path: path,
      );
    } catch (e) {
      _currentPath = null;
      await _stateSub?.cancel();
      _stateSub = null;
      throw Exception('Failed to start recording: $e');
    }

    _stopwatch
      ..reset()
      ..start();
    return path;
  }

  /// 停止录音并返回可上传的文件信息。
  ///
  /// 未录音时抛可理解的异常而不是返回 null（原生 stop 在未 start 时返回 null）。
  Future<RecordingResult> stopRecording() async {
    final expectedPath = _currentPath;
    if (expectedPath == null) {
      throw Exception('No recording in progress — tap “Start recording” first');
    }

    if (_stopwatch.isRunning) _stopwatch.stop();
    final elapsedSeconds = _stopwatch.elapsed.inSeconds;

    String? stoppedPath;
    try {
      stoppedPath = await _record.stop();
    } catch (e) {
      throw Exception('Failed to stop recording: $e');
    } finally {
      _currentPath = null;
      await _stateSub?.cancel();
      _stateSub = null;
    }

    final recorderError = _recorderError;
    if (recorderError != null) {
      throw Exception('Recording failed: $recorderError '
          '(make sure the device has a working microphone; on the Android emulator '
          'you must enable the virtual microphone in Extended controls)');
    }

    // 容器封装（m4a muxer）在个别机型上会晚于 stop 返回落盘，轮询最多 1 秒。
    final resolved = await _resolveOutputPath(<String>{
      if (stoppedPath != null && stoppedPath.isNotEmpty) stoppedPath,
      expectedPath,
    });
    if (resolved == null) {
      throw Exception('Cannot read the recording: stop() returned no file and '
          '$expectedPath is missing or empty. Usually the microphone is unavailable '
          'or occupied by another app.');
    }

    final fileSize = await resolved.length();
    // 计时为 0（极短录音）时按码率兜底估算，避免后端拿到 0 秒时长。
    final durationSeconds = elapsedSeconds > 0
        ? elapsedSeconds
        : (fileSize * 8 / _bitRate).round();

    return RecordingResult(
      path: resolved.path,
      durationSeconds: durationSeconds < 1 ? 1 : durationSeconds,
      fileSize: fileSize,
    );
  }

  /// 在候选路径中找到真正落盘且非空的文件。
  Future<File?> _resolveOutputPath(Set<String> candidates) async {
    for (var attempt = 0; attempt < 10; attempt++) {
      for (final path in candidates) {
        final file = File(path);
        try {
          final exists = await file.exists();
          final size = exists ? await file.length() : 0;
          if (exists && size > 0) {
            return file;
          }
        } catch (e) {
          debugPrint('stat recording file failed path=$path error=$e');
        }
      }
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    return null;
  }

  /// 暂停录音（同时暂停计时，保证时长准确）。
  Future<void> pauseRecording() async {
    try {
      if (await _record.isRecording()) {
        await _record.pause();
        if (_stopwatch.isRunning) _stopwatch.stop();
      }
    } catch (e) {
      debugPrint('pause recording failed: $e');
    }
  }

  /// 继续录音。
  Future<void> resumeRecording() async {
    try {
      if (await _record.isPaused()) {
        await _record.resume();
      }
      if (_currentPath != null && !_stopwatch.isRunning) _stopwatch.start();
    } catch (e) {
      debugPrint('resume recording failed: $e');
    }
  }

  /// 取消录音：丢弃本次录音并删除已生成的文件。
  Future<void> cancelRecording() async {
    final path = _currentPath;
    _currentPath = null;
    if (_stopwatch.isRunning) _stopwatch.stop();
    await _stateSub?.cancel();
    _stateSub = null;
    try {
      await _record.cancel();
    } catch (_) {
      await _silentStop();
    }
    if (path != null) {
      try {
        final file = File(path);
        if (await file.exists()) await file.delete();
      } catch (e) {
        debugPrint('delete cancelled recording failed: $e');
      }
    }
  }

  /// 尽力停止录音，忽略“未在录音”等平台侧异常。
  Future<void> _silentStop() async {
    try {
      if (await _record.isRecording() || await _record.isPaused()) {
        await _record.stop();
      }
    } catch (e) {
      debugPrint('silent stop ignored: $e');
    }
  }

  /// 获取录音文件字节（空文件视为录音失败，后端也会以 fileSize<=0 拒绝）。
  Future<Uint8List> getRecordingBytes(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw Exception('Recording file does not exist: $filePath');
    }
    final bytes = await file.readAsBytes();
    if (bytes.isEmpty) {
      throw Exception('Recording file is empty: $filePath — please record again');
    }
    return bytes;
  }

  /// 获取录音文件大小
  Future<int> getFileSize(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw Exception('Recording file does not exist: $filePath');
    }
    return file.length();
  }

  /// 上传录音文件并创建录音记录，返回 recordingId。
  ///
  /// 链路：POST /files/upload-url(purpose=STORY_AUDIO) -> PUT 直传 ->
  /// POST /files/{fileId}/complete -> POST /recordings。
  Future<int> uploadRecording({
    required String filePath,
    int? topicId,
    int? durationSeconds,
    String language = 'zh-CN',
  }) async {
    try {
      final bytes = await getRecordingBytes(filePath);
      final fileName = filePath.split('/').last;

      final fileId = await _fileApi.uploadAudio(
        fileName: fileName,
        fileSize: bytes.length,
        bytes: bytes,
      );

      // 后端 CreateRecordingResponse 字段为 recordingId（不是 id）。
      final recording = await _recordingApi.create(
        topicId: topicId,
        fileId: fileId,
        durationSeconds: durationSeconds ??
            (bytes.length * 8 / _bitRate).round(), // 未知时长时按码率兜底估算
        language: language,
      );

      final rawId = recording['recordingId'] ?? recording['id'];
      final recordingId =
          rawId is num ? rawId.toInt() : int.tryParse(rawId?.toString() ?? '');
      if (recordingId == null || recordingId <= 0) {
        throw Exception('Could not create the recording: the server returned no recordingId, '
            'response fields=${recording.keys.toList()}');
      }

      return recordingId;
    } catch (e) {
      debugPrint('upload recording failed: $e');
      rethrow;
    }
  }

  /// 完整的上传流程：上传 -> 创建记录 -> 发起转写。
  /// 返回 recordingId / taskId / status。
  Future<Map<String, dynamic>> recordAndUpload({
    required String filePath,
    int? topicId,
    int? durationSeconds,
    String language = 'zh-CN',
  }) async {
    try {
      final recordingId = await uploadRecording(
        filePath: filePath,
        topicId: topicId,
        durationSeconds: durationSeconds,
        language: language,
      );

      final task = await _recordingApi.transcribe(recordingId);

      return {
        'recordingId': recordingId,
        'taskId': task['taskId'],
        'status': task['status'],
      };
    } catch (e) {
      debugPrint('recording flow failed: $e');
      rethrow;
    }
  }

  /// 释放页面级资源。
  ///
  /// 注意：这里**不能**调用 [_record.dispose] —— 本服务是单例，record 的平台侧
  /// 实现一旦 dispose 就会移除 recorder，同一个 AudioRecorder 实例再 start 会报
  /// “Recorder has not yet created or has already been disposed”。只停止即可。
  Future<void> dispose() async {
    await _stateSub?.cancel();
    _stateSub = null;
    _currentPath = null;
    if (_stopwatch.isRunning) _stopwatch.stop();
    await _silentStop();
  }
}

