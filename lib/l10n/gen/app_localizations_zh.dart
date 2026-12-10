// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => '人生故事';

  @override
  String get navToday => '今日';

  @override
  String get navStories => '故事';

  @override
  String get navBiography => '传记';

  @override
  String get navProfile => '我的';

  @override
  String get actionRetry => '重试';

  @override
  String get actionCancel => '取消';

  @override
  String get actionClose => '关闭';

  @override
  String get actionCopy => '复制';

  @override
  String get actionConfirm => '确定';

  @override
  String get actionUpgrade => '升级会员';

  @override
  String get actionSeePlans => '查看套餐';

  @override
  String get actionViewBenefits => '查看我的权益';

  @override
  String get actionLoading => '加载中…';

  @override
  String get sessionExpired => '登录已过期，请重新登录';

  @override
  String get languageTitle => '语言';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageChinese => '简体中文';

  @override
  String get planFreeName => '免费版';

  @override
  String get planPremiumChip => '会员';

  @override
  String get planCurrentPlan => '当前套餐';

  @override
  String get planFreePlan => '免费版';

  @override
  String planDaysRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '剩余 $count 天',
      zero: '已到期',
    );
    return '$_temp0';
  }

  @override
  String get planAutoRenewOn => '已开启自动续费';

  @override
  String get planAutoRenewOff => '未开启自动续费';

  @override
  String get benefitsTitle => '套餐与权益';

  @override
  String get benefitsIntro => '下面是你现在能用的功能，以及会员可以解锁的全部权益。';

  @override
  String get benefitsUsageTitle => '本周期用量';

  @override
  String get benefitsComparisonTitle => '免费版 与 会员版对比';

  @override
  String get benefitsComparisonCaption => '额度取自你账号所订阅的套餐配置。';

  @override
  String get benefitsIncluded => '已包含';

  @override
  String get benefitsNotIncluded => '未包含';

  @override
  String get benefitsUnlimited => '不限量';

  @override
  String get benefitsLockedChip => '未解锁';

  @override
  String benefitsLockedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '还有 $count 项会员权益未解锁',
      zero: '全部权益已解锁',
    );
    return '$_temp0';
  }

  @override
  String get benefitsQuotaHintDaily => '每天零点重置。';

  @override
  String get benefitsQuotaHintMonthly => '每月 1 日重置。';

  @override
  String get benefitsStorageHint => '可保存的录音容量（MB）。';

  @override
  String get benefitTopicDaily => '每日故事提问';

  @override
  String get benefitStoryMonthly => 'AI 故事整理';

  @override
  String get benefitAiBasic => 'AI 基础整理';

  @override
  String get benefitAiPolish => 'AI 深度润色';

  @override
  String get benefitStoryPerson => 'AI 人物关系';

  @override
  String get benefitTimeline => 'AI 人生时间线';

  @override
  String get benefitBiography => 'AI 完整传记';

  @override
  String get benefitPdfExport => '导出 PDF';

  @override
  String get benefitEpubExport => '导出 EPUB';

  @override
  String get benefitAudioStorage => '录音存储空间';

  @override
  String quotaUsedOf(int used, int limit) {
    return '已用 $used / $limit';
  }

  @override
  String quotaRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '剩 $count 次',
      zero: '已用完',
    );
    return '$_temp0';
  }

  @override
  String quotaUnlimitedUsed(int count) {
    return '已用 $count · 不限量';
  }

  @override
  String quotaRemainingStorage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '录音容量还剩 $count MB',
      zero: '存储空间已用满，可删除录音或升级',
    );
    return '$_temp0';
  }

  @override
  String get quotaPerDay => '每天';

  @override
  String get quotaPerMonth => '每月';

  @override
  String get upgradeCardTitle => '解锁完整功能';

  @override
  String get upgradeCardBody => '会员不限每日次数，并解锁 AI 润色、人生时间线、完整传记与书籍导出。';

  @override
  String upgradePricePerMonth(String amount) {
    return '$amount / 月';
  }

  @override
  String get upgradeCancelAnytime => '随时取消';

  @override
  String upgradeDialogTitle(String feature) {
    return '$feature 是会员功能';
  }

  @override
  String upgradeDialogBody(String feature) {
    return '升级会员即可使用$feature，并解锁全部会员权益。';
  }

  @override
  String quotaExceededTitle(String feature) {
    return '$feature已用完';
  }

  @override
  String quotaExceededBody(String limit, String period) {
    return '免费版每个$period包含 $limit。升级会员可获得更多，或等待$period重置。';
  }

  @override
  String quotaExceededBodyUnlimited(String limit, String feature) {
    return '免费版包含 $limit。升级会员即可不限量使用$feature。';
  }

  @override
  String get plansTitle => '选择套餐';

  @override
  String get plansSubtitle => '免费开始，需要整本书时再升级。';

  @override
  String get plansCurrentBadge => '当前套餐';

  @override
  String plansChoosePlan(String plan) {
    return '选择$plan';
  }

  @override
  String get plansProcessing => '支付处理中…';

  @override
  String get plansPaymentSuccess => '支付成功，会员已开通。';

  @override
  String plansPaymentPending(String status) {
    return '支付仍在处理中，订单状态：$status';
  }

  @override
  String plansIapNativeHint(String channel) {
    return '$channel 需通过应用商店内购完成支付，当前版本暂不支持，请选择其他支付方式。';
  }

  @override
  String get plansPlayUnavailable =>
      'Google Play 购买不可用，请在安装自 Google Play 的 Android 设备上重试。';

  @override
  String get plansPurchaseCancelled => '已取消购买。';

  @override
  String plansPurchaseFailed(String error) {
    return 'Google Play 购买失败：$error';
  }

  @override
  String get plansPurchaseTimeout => '等待 Google Play 确认超时，订单稍后可能自动完成。';

  @override
  String get plansPurchaseVerifyFailed => '购买已完成，但订单确认失败，稍后会自动入账。';

  @override
  String get plansIosUnavailable => 'App Store 购买不可用，请在 iOS 设备上重试。';

  @override
  String get plansIosPurchaseCancelled => '已取消购买。';

  @override
  String plansIosPurchaseFailed(String error) {
    return 'App Store 购买失败：$error';
  }

  @override
  String get plansIosPurchaseTimeout => '等待 App Store 确认超时，订单稍后可能自动完成。';

  @override
  String get plansIosPurchaseVerifyFailed => '购买已完成，但订单确认失败，稍后会自动入账。';

  @override
  String get plansWhatYouUnlock => '会员可解锁';

  @override
  String get plansFreeIncludes => '免费版包含';

  @override
  String get planPremiumName => '会员版';

  @override
  String get plansFreeCardTitle => '免费版';

  @override
  String get plansFreePriceLabel => '永久免费';

  @override
  String plansPricePerMonth(String amount) {
    return '$amount / 月';
  }

  @override
  String get plansBillingNote => '按月计费，可随时在本页取消。';

  @override
  String get plansPaymentMethods => '支付方式';

  @override
  String plansSecureNote(String provider) {
    return '支付由 $provider 完成，我们不会保存您的银行卡信息。';
  }

  @override
  String plansPayNow(String amount) {
    return '支付 $amount';
  }

  @override
  String get plansPayFree => '继续使用免费版';

  @override
  String plansOrderFailed(String message) {
    return '支付失败：$message';
  }

  @override
  String get plansChannelStripe => 'Stripe';

  @override
  String get plansChannelApple => 'Apple Pay';

  @override
  String get plansChannelGoogle => 'Google Play';

  @override
  String get plansChannelPayPal => 'PayPal';

  @override
  String get plansChannelMock => '演示模式（不扣款）';

  @override
  String get plansChannelUnavailable => '即将上线';

  @override
  String get plansCheckoutTitle => '请在浏览器中完成支付';

  @override
  String plansCheckoutHint(String provider, String url) {
    return '我们打开了 $provider 的安全支付页。若未自动打开，请复制链接：\n$url';
  }

  @override
  String get plansWaitingPayment => '正在等待支付确认…';

  @override
  String get plansStayFree => '当前使用免费版';

  @override
  String get homeTodayTitle => '今日提问';

  @override
  String get homeTodayCompleted => '已回答';

  @override
  String get homeNoToday => '今天暂无提问。';

  @override
  String get homeAnswer => '去回答';

  @override
  String homeTodayQuota(int used, int limit) {
    return '今日已用 $used / $limit 次提问';
  }

  @override
  String homeTodayUsedUp(String limit) {
    return '今天的提问已用完，会员每天有 $limit 次。';
  }

  @override
  String get homeStatsStories => '故事';

  @override
  String get homeStatsChapters => '章节';

  @override
  String get homeStatsProgress => '传记进度';

  @override
  String get homeStatsAudio => '录音分钟';

  @override
  String get homeRecent => '最近故事';

  @override
  String get homeEmptyStories => '还没有故事，先录一段回忆吧。';

  @override
  String get profileTitle => '我的';

  @override
  String get profileMembershipCard => '会员';

  @override
  String get profileBenefitsEntry => '套餐与权益';

  @override
  String get profileBenefitsEntryDesc => '查看当前可用权益与会员差异';

  @override
  String get profileLanguage => '语言';

  @override
  String get profileLogout => '退出登录';

  @override
  String get profileOrders => '订单';

  @override
  String get topicTitle => '今日提问';

  @override
  String get topicAlreadyDone => '这个主题已经回答或跳过啦。';

  @override
  String get topicVoiceAnswer => '语音回答';

  @override
  String topicUploadSuccess(String taskId) {
    return '录音上传成功！任务ID：$taskId';
  }

  @override
  String get topicSkipped => '已跳过该主题。';

  @override
  String get topicSkip => '跳过';

  @override
  String get topicRecordAnswer => '录音回答';

  @override
  String get topicNoTopic => '今天暂时没有安排的主题。';

  @override
  String get topicAnswerHint => '语音或文字回答';

  @override
  String get topicRecord => '录音';

  @override
  String get topicSubmit => '保存回答';

  @override
  String get topicNextPromptLocked => '会员每天可解锁更多提问';

  @override
  String get topicDailyLimitHit => '今日提问次数已用完';

  @override
  String get storyTitle => '故事';

  @override
  String get storyAiPolish => 'AI 润色';

  @override
  String get storyAiTimeline => 'AI 时间线';

  @override
  String get storyAiPeople => 'AI 人物';

  @override
  String get storyExport => '导出';

  @override
  String get biographyTitle => '传记';

  @override
  String get biographyGenerate => '生成传记';

  @override
  String get featureLocked => '会员功能';

  @override
  String get storiesTitle => '我的故事';

  @override
  String get storiesEmpty => '暂无故事';

  @override
  String get storyNewTitle => '新建故事';

  @override
  String get storyEditTitle => '编辑故事';

  @override
  String get storyTitleField => '标题';

  @override
  String get storyContentField => '正文';

  @override
  String storyStatus(String status) {
    return '状态：$status';
  }

  @override
  String storyCreated(String id) {
    return '已创建故事 #$id';
  }

  @override
  String get storySaved => '已保存';

  @override
  String get storyPolishTooltip => '用 AI 润色（消耗每月 AI 额度）';

  @override
  String get storyPolishing => 'AI 正在润色…';

  @override
  String get storyPolishQuotaNote => '本月剩余 AI 整理次数';

  @override
  String get biographiesTitle => '我的传记';

  @override
  String get biographiesEmpty => '还没有传记，点 + 用故事生成（仅会员）。';

  @override
  String get biographiesPremiumOnlyHint => 'AI 传记是会员专属功能';

  @override
  String get biographyCreateTitle => '创建传记';

  @override
  String get biographyDefaultTitle => '我的人生';

  @override
  String get biographyTitleField => '标题';

  @override
  String biographyStatusLine(String status) {
    return '状态：$status';
  }

  @override
  String get biographyGenerating => 'AI 正在生成传记…';

  @override
  String get biographyRegenerate => '重新生成';

  @override
  String get biographyGenerateStarted => '已开始 AI 生成，稍后回来看进度。';

  @override
  String get biographyStatusDraft => '草稿';

  @override
  String get biographyStatusGenerating => '生成中';

  @override
  String get biographyStatusCompleted => '已完成';

  @override
  String get biographyStatusFailed => '生成失败';

  @override
  String chapterWords(String count) {
    return '$count 字';
  }

  @override
  String get actionSave => '保存';

  @override
  String get actionEdit => '编辑';

  @override
  String get profileEditTitle => '编辑资料';

  @override
  String get profileNickname => '昵称';

  @override
  String get profileIntroduction => '个人简介';

  @override
  String get profileNoNickname => '还没有昵称';

  @override
  String get profileDeleteTitle => '注销账号';

  @override
  String get profileDeleteConfirm => '注销后所有故事和录音都会被清空，且无法恢复。';

  @override
  String get profileDeleteConfirmAction => '确认注销';

  @override
  String get loginTagline => '把回忆写成一本书';

  @override
  String get loginEmailField => '邮箱';

  @override
  String get loginCodeField => '验证码';

  @override
  String loginDevCodeHint(String code) {
    return '开发环境验证码：$code';
  }

  @override
  String get loginSendCode => '发送';

  @override
  String get loginPasswordField => '密码';

  @override
  String get loginSubmit => '登录';

  @override
  String get loginRegisterSubmit => '注册并登录';

  @override
  String get loginSwitchToRegister => '还没有账号？去注册';

  @override
  String get loginSwitchToLogin => '已有账号？去登录';

  @override
  String get loginTitle => '登录';

  @override
  String get loginRegisterTitle => '注册新账号';

  @override
  String get chaptersTitle => '传记章节';

  @override
  String get chaptersGenerating => 'AI 正在生成传记…';

  @override
  String get chaptersEmpty => '暂无章节';

  @override
  String chaptersWordCount(String status, String count) {
    return '$status · $count 字';
  }

  @override
  String get voiceTitle => '语音录入';

  @override
  String get voicePermissionDenied => '录音权限被拒绝，请在系统设置中开启';

  @override
  String voiceUnavailable(String error) {
    return '录音不可用：$error';
  }

  @override
  String get voiceStartTimeout =>
      '录音启动超时：原生录音器未在 8 秒内就绪。请检查 Android 模拟器的麦克风设置（扩展设置 → 麦克风 → Virtual microphone），或改用真机验证。';

  @override
  String voiceStartFailed(String error) {
    return '开始录音失败：$error';
  }

  @override
  String get voiceNoActiveRecording => '当前没有正在进行的录音，请先点击“开始录音”。';

  @override
  String voiceUploadFailed(String error) {
    return '上传失败：$error';
  }

  @override
  String get voiceStarting => '正在启动录音…';

  @override
  String get voiceRecording => '正在录音…';

  @override
  String get voicePaused => '已暂停';

  @override
  String get voiceTapToStart => '点击“开始录音”开始';

  @override
  String get voiceStart => '开始录音';

  @override
  String get voiceResume => '继续录音';

  @override
  String get voicePause => '暂停';

  @override
  String get voiceFinishUpload => '完成并上传';

  @override
  String get voiceDiscard => '放弃录音';

  @override
  String get voiceUploading => '上传中…';

  @override
  String get errorGeneric => '出错了，请稍后重试。';

  @override
  String get profileRefund => '申请退款';

  @override
  String get refundTitle => '退款申请';

  @override
  String get refundOrderNoHint => '订单号';

  @override
  String get refundReasonHint => '退款原因（选填）';

  @override
  String get refundSubmit => '提交退款申请';

  @override
  String get refundSuccess => '退款申请已提交，款项将按原支付方式退回。';

  @override
  String refundFailed(String message) {
    return '退款失败：$message';
  }

  @override
  String get storyToBiographyTitle => '把故事整理成传记';

  @override
  String get storyToBiographyBody => 'AI 会把你的故事整理成章节，汇成一本属于你的人生传记。';

  @override
  String get storyToBiographyButton => '去生成传记';

  @override
  String get biographyFromStoryHint => '提示：你可以从已有的故事创建传记，AI 会把你的故事整理成章节。';

  @override
  String get storySavedAndNext => '故事已保存，要把它整理成传记吗？';

  @override
  String get actionCreateBiography => '去生成传记';

  @override
  String get storyCreateTitle => '创建故事';

  @override
  String get storyAddImage => '添加图片';

  @override
  String get storyImagesTitle => '故事图片';

  @override
  String get storyImageAdded => '图片已添加';

  @override
  String get storyImageDelete => '删除';

  @override
  String storyImageFailed(String error) {
    return '添加图片失败：$error';
  }

  @override
  String get storiesEmptySubtitle => '开始记录你的回忆吧';

  @override
  String get navFriends => '好友';

  @override
  String get navChat => '聊天';

  @override
  String get friendsTitle => '好友';

  @override
  String get friendsAdd => '加好友';

  @override
  String get friendsAccountHint => '好友账号（邮箱/手机）';

  @override
  String get friendsSendRequest => '发送申请';

  @override
  String get friendsPending => '待处理申请';

  @override
  String get friendsAccept => '接受';

  @override
  String get friendsReject => '拒绝';

  @override
  String get friendsRemove => '移除';

  @override
  String get friendsNoFriends => '暂无好友';

  @override
  String get friendsNoRequests => '暂无申请';

  @override
  String get friendAdded => '好友申请已发送';

  @override
  String get friendAccepted => '已成为好友';

  @override
  String get chatTitle => '聊天';

  @override
  String get chatSend => '发送';

  @override
  String get chatMessageHint => '输入消息…';

  @override
  String get chatShareStory => '分享故事';

  @override
  String get shareStory => '分享故事';

  @override
  String get chatSharedStory => '分享了一个故事';

  @override
  String get chatNoMessages => '暂无消息';

  @override
  String get chatBeFriendsFirst => '先成为好友才能聊天';

  @override
  String get shareVia => '通过分享';

  @override
  String shareStoryFailed(String error) {
    return '分享失败：$error';
  }
}
