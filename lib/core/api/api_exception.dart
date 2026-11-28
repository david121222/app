/// 业务错误（设计文档 §57、§60：code + message + requestId）。
class ApiException implements Exception {
  ApiException(this.code, this.message, {this.httpStatus, this.requestId});

  final int code;
  final String message;
  final int? httpStatus;
  final String? requestId;

  bool get isUnauthorized => httpStatus == 401 || code == 10007 || code == 10008;

  /// 会话已失效，需要清空本地登录态并强制回登录页（设计文档 §60）。
  ///
  /// 命中场景：10007 Token无效 / 10008 Token已过期，或响应体里没有业务码的
  /// 裸 401。注意 10006（用户名或密码错误）同为 HTTP 401，但那是表单输错
  /// 密码而非会话问题，必须排除，否则登录页输错一次密码就会被误踢。
  bool get isSessionExpired =>
      code == 10007 || code == 10008 || (httpStatus == 401 && code != 10006);

  /// 把后端返回的业务错误码翻译成用户能看懂的中文提示，不再暴露
  /// 如 `REFUND_NOT_ALLOWED`、`PAYMENT_PROVIDER_ERROR` 这类代码风格的英文。
  ///
  /// [genericFallback] 用于未匹配到任何错误码时的通用兜底提示。
  String userFriendlyMessage(String genericFallback) {
    // 后端 message 若不是全大写下划线枚举名风格，说明已经是可读提示，直接用。
    final isCodeStyle = RegExp(r'^[A-Z][A-Z0-9_]*$').hasMatch(message);
    if (!isCodeStyle && message.isNotEmpty) return message;

    return _userFriendlyByCode(code, genericFallback);
  }

  static String _userFriendlyByCode(int code, String genericFallback) {
    switch (code) {
      // ---------------- 支付 / 退款 ----------------
      case 30000: return '订单不存在，请确认订单号是否正确。';
      case 30001: return '该订单已经支付，无法重复操作。';
      case 30002: return '订单已过期，请重新下单。';
      case 30003: return '订单已取消，无法退款。';
      case 30004: return '支付渠道不支持，请选择其他支付方式。';
      case 30005: return '支付金额不正确，请联系客服。';
      case 30006: return '币种不一致，请联系客服。';
      case 30007: return '支付签名验证失败，请重新支付。';
      case 30008: return '该支付已处理，请勿重复操作。';
      case 30009: return '支付平台暂不可用，请稍后再试。';
      case 30010: return '当前订单不支持退款。';
      case 30011: return '退款失败，请稍后再试或联系客服。';
      case 30012: return '该订单已经退款，无法重复退款。';
      case 30013: return '自动续费支付失败，请检查支付方式。';

      // ---------------- 会员 / 权益 ----------------
      case 20000: return '套餐不存在，请重新选择。';
      case 20001: return '该套餐已下架，请选择其他套餐。';
      case 20002: return '会员信息不存在，请重新购买。';
      case 20003: return '会员已过期，请续费后再使用。';
      case 20004: return '您当前的套餐不包含此功能，请升级会员。';
      case 20005: return '本期额度已用尽，升级会员后可继续使用。';
      case 20006: return '已存在有效订阅，无法重复购买。';
      case 20007: return '订阅已取消，如需恢复请重新订阅。';
      case 20008: return '当前订阅状态不允许此操作。';
      case 20009: return '第三方订阅服务异常，请稍后再试。';

      // ---------------- 用户 / 认证 ----------------
      case 10000: return '参数错误，请检查后重试。';
      case 10001: return '账号格式错误，请检查后重试。';
      case 10002: return '验证码错误，请重新输入。';
      case 10003: return '验证码已过期，请重新获取。';
      case 10004: return '验证码发送过于频繁，请稍后再试。';
      case 10005: return '账号已存在，请直接登录。';
      case 10006: return '账号或密码错误，请重新输入。';
      case 10007:
      case 10008: return '登录已过期，请重新登录。';
      case 10009: return '账号已禁用，请联系客服。';
      case 10010: return '用户不存在，请先注册。';

      // ---------------- 故事 ----------------
      case 50000: return '故事不存在，可能已被删除。';
      case 50001: return '无权访问该故事。';
      case 50002: return '故事状态异常，请稍后再试。';
      case 50003: return '故事内容为空，请先填写内容。';
      case 50004: return '音频文件过大，请使用更小的文件。';
      case 50005: return '音频格式不支持。';
      case 50006:
      case 50007: return '语音识别失败，请重新录制。';
      case 50008: return '故事正在处理中，请稍后再试。';
      case 50009: return 'AI 故事整理失败，请稍后再试。';

      // ---------------- AI / 传记 ----------------
      case 60000: return '此功能需要会员权益，请升级后使用。';
      case 60001: return 'AI 额度不足，升级会员后可继续使用。';
      case 60002:
      case 60003: return 'AI 服务暂不可用，请稍后再试。';
      case 60004: return 'AI 任务处理失败，请稍后再试。';
      case 60005: return 'AI 任务正在处理中，请稍后查看。';

      case 70000: return '传记不存在，可能已被删除。';
      case 70001: return '传记正在生成中，请稍后查看。';
      case 70002: return '故事数据不足，请先记录更多故事后再生成传记。';
      case 70003: return 'AI 生成传记失败，请稍后再试。';
      case 70004: return '章节不存在。';
      case 70005: return '章节正在生成中，请稍后查看。';
      case 70006: return '没有导出权益，请升级会员。';
      case 70007: return '导出失败，请稍后再试。';

      // ---------------- 文件 ----------------
      case 80000: return '文件类型不支持。';
      case 80001: return '文件过大，请使用更小的文件。';
      case 80002: return '无权访问该文件。';
      case 80003: return '文件不存在。';
      case 80004: return '存储服务异常，请稍后再试。';

      // ---------------- 系统 ----------------
      case 90000:
      case 90001:
      case 90002: return '服务暂不可用，请稍后再试。';
      case 90003: return '请求过于频繁，请稍后再试。';
      case 90004: return '请求格式错误，请检查后重试。';
      case 90005: return '数据库异常，请稍后再试。';

      default: return genericFallback;
    }
  }

  @override
  String toString() => 'ApiException($code, $message)';
}
