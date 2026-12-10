// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Life Story';

  @override
  String get navToday => 'Today';

  @override
  String get navStories => 'Stories';

  @override
  String get navBiography => 'Biography';

  @override
  String get navProfile => 'Profile';

  @override
  String get actionRetry => 'Try again';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionClose => 'Close';

  @override
  String get actionCopy => 'Copy';

  @override
  String get actionConfirm => 'OK';

  @override
  String get actionUpgrade => 'Upgrade to Premium';

  @override
  String get actionSeePlans => 'See plans';

  @override
  String get actionViewBenefits => 'View my benefits';

  @override
  String get actionLoading => 'Loading…';

  @override
  String get sessionExpired => 'Session expired. Please sign in again.';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageChinese => '简体中文';

  @override
  String get planFreeName => 'Free';

  @override
  String get planPremiumChip => 'PREMIUM';

  @override
  String get planCurrentPlan => 'Current plan';

  @override
  String get planFreePlan => 'Free plan';

  @override
  String planDaysRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
      zero: 'Expired',
    );
    return '$_temp0';
  }

  @override
  String get planAutoRenewOn => 'Renews automatically';

  @override
  String get planAutoRenewOff => 'Auto-renew is off';

  @override
  String get benefitsTitle => 'Plan & benefits';

  @override
  String get benefitsIntro =>
      'Here is exactly what you get today, and everything Premium unlocks.';

  @override
  String get benefitsUsageTitle => 'This period';

  @override
  String get benefitsComparisonTitle => 'Free vs Premium';

  @override
  String get benefitsComparisonCaption =>
      'Values come from the plan configured on your account.';

  @override
  String get benefitsIncluded => 'Included';

  @override
  String get benefitsNotIncluded => 'Not included';

  @override
  String get benefitsUnlimited => 'Unlimited';

  @override
  String get benefitsLockedChip => 'Locked';

  @override
  String benefitsLockedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Premium features still locked',
      one: '1 Premium feature still locked',
      zero: 'Nothing locked — you have every benefit',
    );
    return '$_temp0';
  }

  @override
  String get benefitsQuotaHintDaily => 'Resets every day at midnight.';

  @override
  String get benefitsQuotaHintMonthly => 'Resets on the 1st of each month.';

  @override
  String get benefitsStorageHint => 'Voice recordings you keep, in megabytes.';

  @override
  String get benefitTopicDaily => 'Daily story prompts';

  @override
  String get benefitStoryMonthly => 'AI story clean-ups';

  @override
  String get benefitAiBasic => 'AI basic tidy-up';

  @override
  String get benefitAiPolish => 'AI deep polishing';

  @override
  String get benefitStoryPerson => 'AI people & relationships';

  @override
  String get benefitTimeline => 'AI life timeline';

  @override
  String get benefitBiography => 'AI full biography';

  @override
  String get benefitPdfExport => 'Export as PDF';

  @override
  String get benefitEpubExport => 'Export as EPUB';

  @override
  String get benefitAudioStorage => 'Voice storage';

  @override
  String quotaUsedOf(int used, int limit) {
    return '$used of $limit used';
  }

  @override
  String quotaRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count left',
      one: '1 left',
      zero: 'Nothing left',
    );
    return '$_temp0';
  }

  @override
  String quotaUnlimitedUsed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count used',
      one: '1 used',
      zero: 'None used',
    );
    return '$_temp0 · Unlimited';
  }

  @override
  String quotaRemainingStorage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count MB of voice storage left',
      zero: 'Storage is full — delete a recording or upgrade',
    );
    return '$_temp0';
  }

  @override
  String get quotaPerDay => 'per day';

  @override
  String get quotaPerMonth => 'per month';

  @override
  String get upgradeCardTitle => 'Unlock the full story';

  @override
  String get upgradeCardBody =>
      'Premium removes the daily limits and unlocks AI polishing, timelines, a full biography, and book exports.';

  @override
  String upgradePricePerMonth(String amount) {
    return '$amount / month';
  }

  @override
  String get upgradeCancelAnytime => 'Cancel anytime';

  @override
  String upgradeDialogTitle(String feature) {
    return '$feature is a Premium feature';
  }

  @override
  String upgradeDialogBody(String feature) {
    return 'Upgrade to Premium to unlock $feature plus every other Premium benefit.';
  }

  @override
  String quotaExceededTitle(String feature) {
    return 'You\'re out of $feature';
  }

  @override
  String quotaExceededBody(String limit, String period) {
    return 'Free plans include $limit. Upgrade to Premium for more, or wait for the $period to reset.';
  }

  @override
  String quotaExceededBodyUnlimited(String limit, String feature) {
    return 'Free plans include $limit. Upgrade to Premium for unlimited $feature.';
  }

  @override
  String get plansTitle => 'Choose your plan';

  @override
  String get plansSubtitle =>
      'Start free. Upgrade when you want the whole book.';

  @override
  String get plansCurrentBadge => 'Your plan';

  @override
  String plansChoosePlan(String plan) {
    return 'Choose $plan';
  }

  @override
  String get plansProcessing => 'Processing payment…';

  @override
  String get plansPaymentSuccess => 'Payment confirmed — Premium is active.';

  @override
  String plansPaymentPending(String status) {
    return 'Payment is still pending. Order status: $status';
  }

  @override
  String plansIapNativeHint(String channel) {
    return '$channel requires in-app purchase through the app store, which this version does not support yet. Please choose another payment method.';
  }

  @override
  String get plansPlayUnavailable =>
      'Google Play purchase is unavailable. Please try again on an Android device installed from Google Play.';

  @override
  String get plansPurchaseCancelled => 'Purchase cancelled.';

  @override
  String plansPurchaseFailed(String error) {
    return 'Google Play purchase failed: $error';
  }

  @override
  String get plansPurchaseTimeout =>
      'Timed out waiting for Google Play confirmation. The order may complete shortly.';

  @override
  String get plansPurchaseVerifyFailed =>
      'Purchase completed, but order confirmation failed. It will be credited automatically later.';

  @override
  String get plansIosUnavailable =>
      'App Store purchase is unavailable. Please try again on an iOS device.';

  @override
  String get plansIosPurchaseCancelled => 'Purchase cancelled.';

  @override
  String plansIosPurchaseFailed(String error) {
    return 'App Store purchase failed: $error';
  }

  @override
  String get plansIosPurchaseTimeout =>
      'Timed out waiting for App Store confirmation. The order may complete shortly.';

  @override
  String get plansIosPurchaseVerifyFailed =>
      'Purchase completed, but order confirmation failed. It will be credited automatically later.';

  @override
  String get plansWhatYouUnlock => 'What you unlock with Premium';

  @override
  String get plansFreeIncludes => 'Free includes';

  @override
  String get planPremiumName => 'Premium';

  @override
  String get plansFreeCardTitle => 'Free plan';

  @override
  String get plansFreePriceLabel => 'Free forever';

  @override
  String plansPricePerMonth(String amount) {
    return '$amount / month';
  }

  @override
  String get plansBillingNote =>
      'Billed monthly. Cancel anytime from this screen.';

  @override
  String get plansPaymentMethods => 'Payment method';

  @override
  String plansSecureNote(String provider) {
    return 'Payment is completed by $provider. Card details never touch our servers.';
  }

  @override
  String plansPayNow(String amount) {
    return 'Pay $amount';
  }

  @override
  String get plansPayFree => 'Stay on Free';

  @override
  String plansOrderFailed(String message) {
    return 'Payment failed: $message';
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
  String get plansChannelMock => 'Demo mode (no charge)';

  @override
  String get plansChannelUnavailable => 'Coming soon';

  @override
  String get plansCheckoutTitle => 'Finish payment in your browser';

  @override
  String plansCheckoutHint(String provider, String url) {
    return 'We opened a secure $provider page. Copy this link if it did not open:\n$url';
  }

  @override
  String get plansWaitingPayment => 'Waiting for confirmation…';

  @override
  String get plansStayFree => 'You are on the Free plan';

  @override
  String get homeTodayTitle => 'Today\'s prompt';

  @override
  String get homeTodayCompleted => 'Answered';

  @override
  String get homeNoToday => 'No prompt scheduled for today.';

  @override
  String get homeAnswer => 'Answer now';

  @override
  String homeTodayQuota(int used, int limit) {
    return '$used of $limit prompts used today';
  }

  @override
  String homeTodayUsedUp(String limit) {
    return 'That\'s today\'s prompt — Premium gets $limit a day.';
  }

  @override
  String get homeStatsStories => 'Stories';

  @override
  String get homeStatsChapters => 'Chapters';

  @override
  String get homeStatsProgress => 'Biography';

  @override
  String get homeStatsAudio => 'Audio min';

  @override
  String get homeRecent => 'Recent stories';

  @override
  String get homeEmptyStories => 'No stories yet — record your first memory.';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileMembershipCard => 'Membership';

  @override
  String get profileBenefitsEntry => 'Plan & benefits';

  @override
  String get profileBenefitsEntryDesc =>
      'See what you have and what Premium adds';

  @override
  String get profileLanguage => 'Language';

  @override
  String get profileLogout => 'Log out';

  @override
  String get profileOrders => 'Orders';

  @override
  String get topicTitle => 'Today\'s prompt';

  @override
  String get topicAlreadyDone => 'You already answered or skipped this prompt.';

  @override
  String get topicVoiceAnswer => 'Voice answer';

  @override
  String topicUploadSuccess(String taskId) {
    return 'Recording uploaded. Task ID: $taskId';
  }

  @override
  String get topicSkipped => 'Prompt skipped.';

  @override
  String get topicSkip => 'Skip';

  @override
  String get topicRecordAnswer => 'Record answer';

  @override
  String get topicNoTopic => 'No prompt scheduled for today.';

  @override
  String get topicAnswerHint => 'Speak or type your answer';

  @override
  String get topicRecord => 'Record';

  @override
  String get topicSubmit => 'Save answer';

  @override
  String get topicNextPromptLocked => 'More prompts every day with Premium';

  @override
  String get topicDailyLimitHit => 'Daily prompt limit reached';

  @override
  String get storyTitle => 'Stories';

  @override
  String get storyAiPolish => 'AI polish';

  @override
  String get storyAiTimeline => 'AI timeline';

  @override
  String get storyAiPeople => 'AI people';

  @override
  String get storyExport => 'Export';

  @override
  String get biographyTitle => 'Biography';

  @override
  String get biographyGenerate => 'Generate biography';

  @override
  String get featureLocked => 'Premium feature';

  @override
  String get storiesTitle => 'Your stories';

  @override
  String get storiesEmpty => 'No stories yet';

  @override
  String get storyNewTitle => 'New story';

  @override
  String get storyEditTitle => 'Edit story';

  @override
  String get storyTitleField => 'Title';

  @override
  String get storyContentField => 'Story';

  @override
  String storyStatus(String status) {
    return 'Status: $status';
  }

  @override
  String storyCreated(String id) {
    return 'Story #$id created';
  }

  @override
  String get storySaved => 'Saved';

  @override
  String get storyPolishTooltip =>
      'Polish with AI (uses your monthly AI quota)';

  @override
  String get storyPolishing => 'Polishing with AI…';

  @override
  String get storyPolishQuotaNote => 'AI clean-ups left this month';

  @override
  String get biographiesTitle => 'Your biographies';

  @override
  String get biographiesEmpty =>
      'No biography yet. Tap + to build one from your stories — Premium only.';

  @override
  String get biographiesPremiumOnlyHint =>
      'AI biographies are a Premium feature';

  @override
  String get biographyCreateTitle => 'Create biography';

  @override
  String get biographyDefaultTitle => 'My life story';

  @override
  String get biographyTitleField => 'Title';

  @override
  String biographyStatusLine(String status) {
    return 'Status: $status';
  }

  @override
  String get biographyGenerating => 'AI is writing your biography…';

  @override
  String get biographyRegenerate => 'Regenerate';

  @override
  String get biographyGenerateStarted =>
      'AI generation started. Come back in a minute.';

  @override
  String get biographyStatusDraft => 'Draft';

  @override
  String get biographyStatusGenerating => 'Generating';

  @override
  String get biographyStatusCompleted => 'Completed';

  @override
  String get biographyStatusFailed => 'Generation failed';

  @override
  String chapterWords(String count) {
    return '$count words';
  }

  @override
  String get actionSave => 'Save';

  @override
  String get actionEdit => 'Edit';

  @override
  String get profileEditTitle => 'Edit profile';

  @override
  String get profileNickname => 'Nickname';

  @override
  String get profileIntroduction => 'Short bio';

  @override
  String get profileNoNickname => 'No nickname yet';

  @override
  String get profileDeleteTitle => 'Delete account';

  @override
  String get profileDeleteConfirm =>
      'Deleting your account erases every story and recording. This cannot be undone.';

  @override
  String get profileDeleteConfirmAction => 'Delete for good';

  @override
  String get loginTagline => 'Turn your memories into a book';

  @override
  String get loginEmailField => 'Email';

  @override
  String get loginCodeField => 'Verification code';

  @override
  String loginDevCodeHint(String code) {
    return 'Dev code: $code';
  }

  @override
  String get loginSendCode => 'Send';

  @override
  String get loginPasswordField => 'Password';

  @override
  String get loginSubmit => 'Sign in';

  @override
  String get loginRegisterSubmit => 'Create account';

  @override
  String get loginSwitchToRegister => 'New here? Create an account';

  @override
  String get loginSwitchToLogin => 'Already have an account? Sign in';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginRegisterTitle => 'Create account';

  @override
  String get chaptersTitle => 'Chapters';

  @override
  String get chaptersGenerating => 'AI is writing your biography…';

  @override
  String get chaptersEmpty => 'No chapters yet.';

  @override
  String chaptersWordCount(String status, String count) {
    return '$status · $count words';
  }

  @override
  String get voiceTitle => 'Voice recording';

  @override
  String get voicePermissionDenied =>
      'Microphone permission denied. Enable it in system settings.';

  @override
  String voiceUnavailable(String error) {
    return 'Recording unavailable: $error';
  }

  @override
  String get voiceStartTimeout =>
      'Recording did not start within 8 seconds. Check the emulator microphone settings, or test on a physical device.';

  @override
  String voiceStartFailed(String error) {
    return 'Could not start recording: $error';
  }

  @override
  String get voiceNoActiveRecording =>
      'There is no active recording. Tap “Start recording” first.';

  @override
  String voiceUploadFailed(String error) {
    return 'Upload failed: $error';
  }

  @override
  String get voiceStarting => 'Starting recorder…';

  @override
  String get voiceRecording => 'Recording…';

  @override
  String get voicePaused => 'Paused';

  @override
  String get voiceTapToStart => 'Tap “Start recording” to begin';

  @override
  String get voiceStart => 'Start recording';

  @override
  String get voiceResume => 'Resume';

  @override
  String get voicePause => 'Pause';

  @override
  String get voiceFinishUpload => 'Finish & upload';

  @override
  String get voiceDiscard => 'Discard';

  @override
  String get voiceUploading => 'Uploading…';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get profileRefund => 'Apply for refund';

  @override
  String get refundTitle => 'Refund request';

  @override
  String get refundOrderNoHint => 'Order number';

  @override
  String get refundReasonHint => 'Reason (optional)';

  @override
  String get refundSubmit => 'Apply for refund';

  @override
  String get refundSuccess =>
      'Refund request submitted. The amount will be returned via the original payment method.';

  @override
  String refundFailed(String message) {
    return 'Refund failed: $message';
  }

  @override
  String get storyToBiographyTitle => 'Turn your stories into a biography';

  @override
  String get storyToBiographyBody =>
      'AI can organize your stories into chapters and compile them into a life biography.';

  @override
  String get storyToBiographyButton => 'Create biography';

  @override
  String get biographyFromStoryHint =>
      'Tip: You can create a biography from your existing stories; AI will organize them into chapters.';

  @override
  String get storySavedAndNext => 'Story saved. Turn it into a biography?';

  @override
  String get actionCreateBiography => 'Create biography';

  @override
  String get storyCreateTitle => 'Create story';

  @override
  String get storyAddImage => 'Add image';

  @override
  String get storyImagesTitle => 'Story images';

  @override
  String get storyImageAdded => 'Image added';

  @override
  String get storyImageDelete => 'Delete';

  @override
  String storyImageFailed(String error) {
    return 'Failed to add image: $error';
  }

  @override
  String get storiesEmptySubtitle => 'Start capturing your memories today';

  @override
  String get navFriends => 'Friends';

  @override
  String get navChat => 'Chat';

  @override
  String get friendsTitle => 'Friends';

  @override
  String get friendsAdd => 'Add friend';

  @override
  String get friendsAccountHint => 'Friend account (email/phone)';

  @override
  String get friendsSendRequest => 'Send request';

  @override
  String get friendsPending => 'Pending requests';

  @override
  String get friendsAccept => 'Accept';

  @override
  String get friendsReject => 'Reject';

  @override
  String get friendsRemove => 'Remove';

  @override
  String get friendsNoFriends => 'No friends yet';

  @override
  String get friendsNoRequests => 'No pending requests';

  @override
  String get friendAdded => 'Friend request sent';

  @override
  String get friendAccepted => 'You are now friends';

  @override
  String get chatTitle => 'Chat';

  @override
  String get chatSend => 'Send';

  @override
  String get chatMessageHint => 'Message…';

  @override
  String get chatShareStory => 'Share story';

  @override
  String get shareStory => 'Share story';

  @override
  String get chatSharedStory => 'Shared a story';

  @override
  String get chatNoMessages => 'No messages yet';

  @override
  String get chatBeFriendsFirst => 'Become friends first to chat';

  @override
  String get shareVia => 'Share via';

  @override
  String shareStoryFailed(String error) {
    return 'Failed to share: $error';
  }
}
