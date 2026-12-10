import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh')
  ];

  /// App / browser title.
  ///
  /// In en, this message translates to:
  /// **'Life Story'**
  String get appTitle;

  /// No description provided for @navToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get navToday;

  /// No description provided for @navStories.
  ///
  /// In en, this message translates to:
  /// **'Stories'**
  String get navStories;

  /// No description provided for @navBiography.
  ///
  /// In en, this message translates to:
  /// **'Biography'**
  String get navBiography;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @actionRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get actionRetry;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// No description provided for @actionCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get actionCopy;

  /// No description provided for @actionConfirm.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get actionConfirm;

  /// No description provided for @actionUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Premium'**
  String get actionUpgrade;

  /// No description provided for @actionSeePlans.
  ///
  /// In en, this message translates to:
  /// **'See plans'**
  String get actionSeePlans;

  /// No description provided for @actionViewBenefits.
  ///
  /// In en, this message translates to:
  /// **'View my benefits'**
  String get actionViewBenefits;

  /// No description provided for @actionLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get actionLoading;

  /// Access token expired/invalid (business code 10007/10008): the app clears the local session and forces a redirect to the login page.
  ///
  /// In en, this message translates to:
  /// **'Session expired. Please sign in again.'**
  String get sessionExpired;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageChinese.
  ///
  /// In en, this message translates to:
  /// **'简体中文'**
  String get languageChinese;

  /// No description provided for @planFreeName.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get planFreeName;

  /// No description provided for @planPremiumChip.
  ///
  /// In en, this message translates to:
  /// **'PREMIUM'**
  String get planPremiumChip;

  /// No description provided for @planCurrentPlan.
  ///
  /// In en, this message translates to:
  /// **'Current plan'**
  String get planCurrentPlan;

  /// No description provided for @planFreePlan.
  ///
  /// In en, this message translates to:
  /// **'Free plan'**
  String get planFreePlan;

  /// No description provided for @planDaysRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Expired} =1{1 day left} other{{count} days left}}'**
  String planDaysRemaining(int count);

  /// No description provided for @planAutoRenewOn.
  ///
  /// In en, this message translates to:
  /// **'Renews automatically'**
  String get planAutoRenewOn;

  /// No description provided for @planAutoRenewOff.
  ///
  /// In en, this message translates to:
  /// **'Auto-renew is off'**
  String get planAutoRenewOff;

  /// No description provided for @benefitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan & benefits'**
  String get benefitsTitle;

  /// No description provided for @benefitsIntro.
  ///
  /// In en, this message translates to:
  /// **'Here is exactly what you get today, and everything Premium unlocks.'**
  String get benefitsIntro;

  /// No description provided for @benefitsUsageTitle.
  ///
  /// In en, this message translates to:
  /// **'This period'**
  String get benefitsUsageTitle;

  /// No description provided for @benefitsComparisonTitle.
  ///
  /// In en, this message translates to:
  /// **'Free vs Premium'**
  String get benefitsComparisonTitle;

  /// No description provided for @benefitsComparisonCaption.
  ///
  /// In en, this message translates to:
  /// **'Values come from the plan configured on your account.'**
  String get benefitsComparisonCaption;

  /// No description provided for @benefitsIncluded.
  ///
  /// In en, this message translates to:
  /// **'Included'**
  String get benefitsIncluded;

  /// No description provided for @benefitsNotIncluded.
  ///
  /// In en, this message translates to:
  /// **'Not included'**
  String get benefitsNotIncluded;

  /// No description provided for @benefitsUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get benefitsUnlimited;

  /// No description provided for @benefitsLockedChip.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get benefitsLockedChip;

  /// No description provided for @benefitsLockedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing locked — you have every benefit} =1{1 Premium feature still locked} other{{count} Premium features still locked}}'**
  String benefitsLockedCount(int count);

  /// No description provided for @benefitsQuotaHintDaily.
  ///
  /// In en, this message translates to:
  /// **'Resets every day at midnight.'**
  String get benefitsQuotaHintDaily;

  /// No description provided for @benefitsQuotaHintMonthly.
  ///
  /// In en, this message translates to:
  /// **'Resets on the 1st of each month.'**
  String get benefitsQuotaHintMonthly;

  /// No description provided for @benefitsStorageHint.
  ///
  /// In en, this message translates to:
  /// **'Voice recordings you keep, in megabytes.'**
  String get benefitsStorageHint;

  /// No description provided for @benefitTopicDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily story prompts'**
  String get benefitTopicDaily;

  /// No description provided for @benefitStoryMonthly.
  ///
  /// In en, this message translates to:
  /// **'AI story clean-ups'**
  String get benefitStoryMonthly;

  /// No description provided for @benefitAiBasic.
  ///
  /// In en, this message translates to:
  /// **'AI basic tidy-up'**
  String get benefitAiBasic;

  /// No description provided for @benefitAiPolish.
  ///
  /// In en, this message translates to:
  /// **'AI deep polishing'**
  String get benefitAiPolish;

  /// No description provided for @benefitStoryPerson.
  ///
  /// In en, this message translates to:
  /// **'AI people & relationships'**
  String get benefitStoryPerson;

  /// No description provided for @benefitTimeline.
  ///
  /// In en, this message translates to:
  /// **'AI life timeline'**
  String get benefitTimeline;

  /// No description provided for @benefitBiography.
  ///
  /// In en, this message translates to:
  /// **'AI full biography'**
  String get benefitBiography;

  /// No description provided for @benefitPdfExport.
  ///
  /// In en, this message translates to:
  /// **'Export as PDF'**
  String get benefitPdfExport;

  /// No description provided for @benefitEpubExport.
  ///
  /// In en, this message translates to:
  /// **'Export as EPUB'**
  String get benefitEpubExport;

  /// No description provided for @benefitAudioStorage.
  ///
  /// In en, this message translates to:
  /// **'Voice storage'**
  String get benefitAudioStorage;

  /// No description provided for @quotaUsedOf.
  ///
  /// In en, this message translates to:
  /// **'{used} of {limit} used'**
  String quotaUsedOf(int used, int limit);

  /// No description provided for @quotaRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing left} =1{1 left} other{{count} left}}'**
  String quotaRemaining(int count);

  /// No description provided for @quotaUnlimitedUsed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{None used} =1{1 used} other{{count} used}} · Unlimited'**
  String quotaUnlimitedUsed(int count);

  /// No description provided for @quotaRemainingStorage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Storage is full — delete a recording or upgrade} other{{count} MB of voice storage left}}'**
  String quotaRemainingStorage(int count);

  /// No description provided for @quotaPerDay.
  ///
  /// In en, this message translates to:
  /// **'per day'**
  String get quotaPerDay;

  /// No description provided for @quotaPerMonth.
  ///
  /// In en, this message translates to:
  /// **'per month'**
  String get quotaPerMonth;

  /// No description provided for @upgradeCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock the full story'**
  String get upgradeCardTitle;

  /// No description provided for @upgradeCardBody.
  ///
  /// In en, this message translates to:
  /// **'Premium removes the daily limits and unlocks AI polishing, timelines, a full biography, and book exports.'**
  String get upgradeCardBody;

  /// No description provided for @upgradePricePerMonth.
  ///
  /// In en, this message translates to:
  /// **'{amount} / month'**
  String upgradePricePerMonth(String amount);

  /// No description provided for @upgradeCancelAnytime.
  ///
  /// In en, this message translates to:
  /// **'Cancel anytime'**
  String get upgradeCancelAnytime;

  /// No description provided for @upgradeDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'{feature} is a Premium feature'**
  String upgradeDialogTitle(String feature);

  /// No description provided for @upgradeDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Premium to unlock {feature} plus every other Premium benefit.'**
  String upgradeDialogBody(String feature);

  /// No description provided for @quotaExceededTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re out of {feature}'**
  String quotaExceededTitle(String feature);

  /// No description provided for @quotaExceededBody.
  ///
  /// In en, this message translates to:
  /// **'Free plans include {limit}. Upgrade to Premium for more, or wait for the {period} to reset.'**
  String quotaExceededBody(String limit, String period);

  /// No description provided for @quotaExceededBodyUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Free plans include {limit}. Upgrade to Premium for unlimited {feature}.'**
  String quotaExceededBodyUnlimited(String limit, String feature);

  /// No description provided for @plansTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your plan'**
  String get plansTitle;

  /// No description provided for @plansSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Start free. Upgrade when you want the whole book.'**
  String get plansSubtitle;

  /// No description provided for @plansCurrentBadge.
  ///
  /// In en, this message translates to:
  /// **'Your plan'**
  String get plansCurrentBadge;

  /// No description provided for @plansChoosePlan.
  ///
  /// In en, this message translates to:
  /// **'Choose {plan}'**
  String plansChoosePlan(String plan);

  /// No description provided for @plansProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing payment…'**
  String get plansProcessing;

  /// No description provided for @plansPaymentSuccess.
  ///
  /// In en, this message translates to:
  /// **'Payment confirmed — Premium is active.'**
  String get plansPaymentSuccess;

  /// No description provided for @plansPaymentPending.
  ///
  /// In en, this message translates to:
  /// **'Payment is still pending. Order status: {status}'**
  String plansPaymentPending(String status);

  /// No description provided for @plansIapNativeHint.
  ///
  /// In en, this message translates to:
  /// **'{channel} requires in-app purchase through the app store, which this version does not support yet. Please choose another payment method.'**
  String plansIapNativeHint(String channel);

  /// No description provided for @plansPlayUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Google Play purchase is unavailable. Please try again on an Android device installed from Google Play.'**
  String get plansPlayUnavailable;

  /// No description provided for @plansPurchaseCancelled.
  ///
  /// In en, this message translates to:
  /// **'Purchase cancelled.'**
  String get plansPurchaseCancelled;

  /// No description provided for @plansPurchaseFailed.
  ///
  /// In en, this message translates to:
  /// **'Google Play purchase failed: {error}'**
  String plansPurchaseFailed(String error);

  /// No description provided for @plansPurchaseTimeout.
  ///
  /// In en, this message translates to:
  /// **'Timed out waiting for Google Play confirmation. The order may complete shortly.'**
  String get plansPurchaseTimeout;

  /// No description provided for @plansPurchaseVerifyFailed.
  ///
  /// In en, this message translates to:
  /// **'Purchase completed, but order confirmation failed. It will be credited automatically later.'**
  String get plansPurchaseVerifyFailed;

  /// No description provided for @plansIosUnavailable.
  ///
  /// In en, this message translates to:
  /// **'App Store purchase is unavailable. Please try again on an iOS device.'**
  String get plansIosUnavailable;

  /// No description provided for @plansIosPurchaseCancelled.
  ///
  /// In en, this message translates to:
  /// **'Purchase cancelled.'**
  String get plansIosPurchaseCancelled;

  /// No description provided for @plansIosPurchaseFailed.
  ///
  /// In en, this message translates to:
  /// **'App Store purchase failed: {error}'**
  String plansIosPurchaseFailed(String error);

  /// No description provided for @plansIosPurchaseTimeout.
  ///
  /// In en, this message translates to:
  /// **'Timed out waiting for App Store confirmation. The order may complete shortly.'**
  String get plansIosPurchaseTimeout;

  /// No description provided for @plansIosPurchaseVerifyFailed.
  ///
  /// In en, this message translates to:
  /// **'Purchase completed, but order confirmation failed. It will be credited automatically later.'**
  String get plansIosPurchaseVerifyFailed;

  /// No description provided for @plansWhatYouUnlock.
  ///
  /// In en, this message translates to:
  /// **'What you unlock with Premium'**
  String get plansWhatYouUnlock;

  /// No description provided for @plansFreeIncludes.
  ///
  /// In en, this message translates to:
  /// **'Free includes'**
  String get plansFreeIncludes;

  /// No description provided for @planPremiumName.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get planPremiumName;

  /// No description provided for @plansFreeCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Free plan'**
  String get plansFreeCardTitle;

  /// No description provided for @plansFreePriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Free forever'**
  String get plansFreePriceLabel;

  /// No description provided for @plansPricePerMonth.
  ///
  /// In en, this message translates to:
  /// **'{amount} / month'**
  String plansPricePerMonth(String amount);

  /// No description provided for @plansBillingNote.
  ///
  /// In en, this message translates to:
  /// **'Billed monthly. Cancel anytime from this screen.'**
  String get plansBillingNote;

  /// No description provided for @plansPaymentMethods.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get plansPaymentMethods;

  /// No description provided for @plansSecureNote.
  ///
  /// In en, this message translates to:
  /// **'Payment is completed by {provider}. Card details never touch our servers.'**
  String plansSecureNote(String provider);

  /// No description provided for @plansPayNow.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount}'**
  String plansPayNow(String amount);

  /// Confirm button on the free plan card.
  ///
  /// In en, this message translates to:
  /// **'Stay on Free'**
  String get plansPayFree;

  /// No description provided for @plansOrderFailed.
  ///
  /// In en, this message translates to:
  /// **'Payment failed: {message}'**
  String plansOrderFailed(String message);

  /// No description provided for @plansChannelStripe.
  ///
  /// In en, this message translates to:
  /// **'Stripe'**
  String get plansChannelStripe;

  /// No description provided for @plansChannelApple.
  ///
  /// In en, this message translates to:
  /// **'Apple Pay'**
  String get plansChannelApple;

  /// No description provided for @plansChannelGoogle.
  ///
  /// In en, this message translates to:
  /// **'Google Play'**
  String get plansChannelGoogle;

  /// No description provided for @plansChannelPayPal.
  ///
  /// In en, this message translates to:
  /// **'PayPal'**
  String get plansChannelPayPal;

  /// No description provided for @plansChannelMock.
  ///
  /// In en, this message translates to:
  /// **'Demo mode (no charge)'**
  String get plansChannelMock;

  /// No description provided for @plansChannelUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get plansChannelUnavailable;

  /// No description provided for @plansCheckoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish payment in your browser'**
  String get plansCheckoutTitle;

  /// No description provided for @plansCheckoutHint.
  ///
  /// In en, this message translates to:
  /// **'We opened a secure {provider} page. Copy this link if it did not open:\n{url}'**
  String plansCheckoutHint(String provider, String url);

  /// No description provided for @plansWaitingPayment.
  ///
  /// In en, this message translates to:
  /// **'Waiting for confirmation…'**
  String get plansWaitingPayment;

  /// No description provided for @plansStayFree.
  ///
  /// In en, this message translates to:
  /// **'You are on the Free plan'**
  String get plansStayFree;

  /// No description provided for @homeTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s prompt'**
  String get homeTodayTitle;

  /// No description provided for @homeTodayCompleted.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get homeTodayCompleted;

  /// No description provided for @homeNoToday.
  ///
  /// In en, this message translates to:
  /// **'No prompt scheduled for today.'**
  String get homeNoToday;

  /// No description provided for @homeAnswer.
  ///
  /// In en, this message translates to:
  /// **'Answer now'**
  String get homeAnswer;

  /// No description provided for @homeTodayQuota.
  ///
  /// In en, this message translates to:
  /// **'{used} of {limit} prompts used today'**
  String homeTodayQuota(int used, int limit);

  /// No description provided for @homeTodayUsedUp.
  ///
  /// In en, this message translates to:
  /// **'That\'s today\'s prompt — Premium gets {limit} a day.'**
  String homeTodayUsedUp(String limit);

  /// No description provided for @homeStatsStories.
  ///
  /// In en, this message translates to:
  /// **'Stories'**
  String get homeStatsStories;

  /// No description provided for @homeStatsChapters.
  ///
  /// In en, this message translates to:
  /// **'Chapters'**
  String get homeStatsChapters;

  /// No description provided for @homeStatsProgress.
  ///
  /// In en, this message translates to:
  /// **'Biography'**
  String get homeStatsProgress;

  /// No description provided for @homeStatsAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio min'**
  String get homeStatsAudio;

  /// No description provided for @homeRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent stories'**
  String get homeRecent;

  /// No description provided for @homeEmptyStories.
  ///
  /// In en, this message translates to:
  /// **'No stories yet — record your first memory.'**
  String get homeEmptyStories;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @profileMembershipCard.
  ///
  /// In en, this message translates to:
  /// **'Membership'**
  String get profileMembershipCard;

  /// No description provided for @profileBenefitsEntry.
  ///
  /// In en, this message translates to:
  /// **'Plan & benefits'**
  String get profileBenefitsEntry;

  /// No description provided for @profileBenefitsEntryDesc.
  ///
  /// In en, this message translates to:
  /// **'See what you have and what Premium adds'**
  String get profileBenefitsEntryDesc;

  /// No description provided for @profileLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get profileLanguage;

  /// No description provided for @profileLogout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get profileLogout;

  /// No description provided for @profileOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get profileOrders;

  /// No description provided for @topicTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s prompt'**
  String get topicTitle;

  /// No description provided for @topicAlreadyDone.
  ///
  /// In en, this message translates to:
  /// **'You already answered or skipped this prompt.'**
  String get topicAlreadyDone;

  /// No description provided for @topicVoiceAnswer.
  ///
  /// In en, this message translates to:
  /// **'Voice answer'**
  String get topicVoiceAnswer;

  /// No description provided for @topicUploadSuccess.
  ///
  /// In en, this message translates to:
  /// **'Recording uploaded. Task ID: {taskId}'**
  String topicUploadSuccess(String taskId);

  /// No description provided for @topicSkipped.
  ///
  /// In en, this message translates to:
  /// **'Prompt skipped.'**
  String get topicSkipped;

  /// No description provided for @topicSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get topicSkip;

  /// No description provided for @topicRecordAnswer.
  ///
  /// In en, this message translates to:
  /// **'Record answer'**
  String get topicRecordAnswer;

  /// No description provided for @topicNoTopic.
  ///
  /// In en, this message translates to:
  /// **'No prompt scheduled for today.'**
  String get topicNoTopic;

  /// No description provided for @topicAnswerHint.
  ///
  /// In en, this message translates to:
  /// **'Speak or type your answer'**
  String get topicAnswerHint;

  /// No description provided for @topicRecord.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get topicRecord;

  /// No description provided for @topicSubmit.
  ///
  /// In en, this message translates to:
  /// **'Save answer'**
  String get topicSubmit;

  /// No description provided for @topicNextPromptLocked.
  ///
  /// In en, this message translates to:
  /// **'More prompts every day with Premium'**
  String get topicNextPromptLocked;

  /// No description provided for @topicDailyLimitHit.
  ///
  /// In en, this message translates to:
  /// **'Daily prompt limit reached'**
  String get topicDailyLimitHit;

  /// No description provided for @storyTitle.
  ///
  /// In en, this message translates to:
  /// **'Stories'**
  String get storyTitle;

  /// No description provided for @storyAiPolish.
  ///
  /// In en, this message translates to:
  /// **'AI polish'**
  String get storyAiPolish;

  /// No description provided for @storyAiTimeline.
  ///
  /// In en, this message translates to:
  /// **'AI timeline'**
  String get storyAiTimeline;

  /// No description provided for @storyAiPeople.
  ///
  /// In en, this message translates to:
  /// **'AI people'**
  String get storyAiPeople;

  /// No description provided for @storyExport.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get storyExport;

  /// No description provided for @biographyTitle.
  ///
  /// In en, this message translates to:
  /// **'Biography'**
  String get biographyTitle;

  /// No description provided for @biographyGenerate.
  ///
  /// In en, this message translates to:
  /// **'Generate biography'**
  String get biographyGenerate;

  /// No description provided for @featureLocked.
  ///
  /// In en, this message translates to:
  /// **'Premium feature'**
  String get featureLocked;

  /// No description provided for @storiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Your stories'**
  String get storiesTitle;

  /// No description provided for @storiesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No stories yet'**
  String get storiesEmpty;

  /// No description provided for @storyNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New story'**
  String get storyNewTitle;

  /// No description provided for @storyEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit story'**
  String get storyEditTitle;

  /// No description provided for @storyTitleField.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get storyTitleField;

  /// No description provided for @storyContentField.
  ///
  /// In en, this message translates to:
  /// **'Story'**
  String get storyContentField;

  /// No description provided for @storyStatus.
  ///
  /// In en, this message translates to:
  /// **'Status: {status}'**
  String storyStatus(String status);

  /// No description provided for @storyCreated.
  ///
  /// In en, this message translates to:
  /// **'Story #{id} created'**
  String storyCreated(String id);

  /// No description provided for @storySaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get storySaved;

  /// No description provided for @storyPolishTooltip.
  ///
  /// In en, this message translates to:
  /// **'Polish with AI (uses your monthly AI quota)'**
  String get storyPolishTooltip;

  /// No description provided for @storyPolishing.
  ///
  /// In en, this message translates to:
  /// **'Polishing with AI…'**
  String get storyPolishing;

  /// No description provided for @storyPolishQuotaNote.
  ///
  /// In en, this message translates to:
  /// **'AI clean-ups left this month'**
  String get storyPolishQuotaNote;

  /// No description provided for @biographiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Your biographies'**
  String get biographiesTitle;

  /// No description provided for @biographiesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No biography yet. Tap + to build one from your stories — Premium only.'**
  String get biographiesEmpty;

  /// No description provided for @biographiesPremiumOnlyHint.
  ///
  /// In en, this message translates to:
  /// **'AI biographies are a Premium feature'**
  String get biographiesPremiumOnlyHint;

  /// No description provided for @biographyCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create biography'**
  String get biographyCreateTitle;

  /// No description provided for @biographyDefaultTitle.
  ///
  /// In en, this message translates to:
  /// **'My life story'**
  String get biographyDefaultTitle;

  /// No description provided for @biographyTitleField.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get biographyTitleField;

  /// No description provided for @biographyStatusLine.
  ///
  /// In en, this message translates to:
  /// **'Status: {status}'**
  String biographyStatusLine(String status);

  /// No description provided for @biographyGenerating.
  ///
  /// In en, this message translates to:
  /// **'AI is writing your biography…'**
  String get biographyGenerating;

  /// No description provided for @biographyRegenerate.
  ///
  /// In en, this message translates to:
  /// **'Regenerate'**
  String get biographyRegenerate;

  /// No description provided for @biographyGenerateStarted.
  ///
  /// In en, this message translates to:
  /// **'AI generation started. Come back in a minute.'**
  String get biographyGenerateStarted;

  /// No description provided for @biographyStatusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get biographyStatusDraft;

  /// No description provided for @biographyStatusGenerating.
  ///
  /// In en, this message translates to:
  /// **'Generating'**
  String get biographyStatusGenerating;

  /// No description provided for @biographyStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get biographyStatusCompleted;

  /// No description provided for @biographyStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Generation failed'**
  String get biographyStatusFailed;

  /// No description provided for @chapterWords.
  ///
  /// In en, this message translates to:
  /// **'{count} words'**
  String chapterWords(String count);

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get actionEdit;

  /// No description provided for @profileEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get profileEditTitle;

  /// No description provided for @profileNickname.
  ///
  /// In en, this message translates to:
  /// **'Nickname'**
  String get profileNickname;

  /// No description provided for @profileIntroduction.
  ///
  /// In en, this message translates to:
  /// **'Short bio'**
  String get profileIntroduction;

  /// No description provided for @profileNoNickname.
  ///
  /// In en, this message translates to:
  /// **'No nickname yet'**
  String get profileNoNickname;

  /// No description provided for @profileDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get profileDeleteTitle;

  /// No description provided for @profileDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Deleting your account erases every story and recording. This cannot be undone.'**
  String get profileDeleteConfirm;

  /// No description provided for @profileDeleteConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Delete for good'**
  String get profileDeleteConfirmAction;

  /// No description provided for @loginTagline.
  ///
  /// In en, this message translates to:
  /// **'Turn your memories into a book'**
  String get loginTagline;

  /// No description provided for @loginEmailField.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get loginEmailField;

  /// No description provided for @loginCodeField.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get loginCodeField;

  /// No description provided for @loginDevCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Dev code: {code}'**
  String loginDevCodeHint(String code);

  /// No description provided for @loginSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get loginSendCode;

  /// No description provided for @loginPasswordField.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginPasswordField;

  /// No description provided for @loginSubmit.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginSubmit;

  /// No description provided for @loginRegisterSubmit.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get loginRegisterSubmit;

  /// No description provided for @loginSwitchToRegister.
  ///
  /// In en, this message translates to:
  /// **'New here? Create an account'**
  String get loginSwitchToRegister;

  /// No description provided for @loginSwitchToLogin.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get loginSwitchToLogin;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginTitle;

  /// No description provided for @loginRegisterTitle.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get loginRegisterTitle;

  /// No description provided for @chaptersTitle.
  ///
  /// In en, this message translates to:
  /// **'Chapters'**
  String get chaptersTitle;

  /// No description provided for @chaptersGenerating.
  ///
  /// In en, this message translates to:
  /// **'AI is writing your biography…'**
  String get chaptersGenerating;

  /// No description provided for @chaptersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No chapters yet.'**
  String get chaptersEmpty;

  /// No description provided for @chaptersWordCount.
  ///
  /// In en, this message translates to:
  /// **'{status} · {count} words'**
  String chaptersWordCount(String status, String count);

  /// No description provided for @voiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Voice recording'**
  String get voiceTitle;

  /// No description provided for @voicePermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Microphone permission denied. Enable it in system settings.'**
  String get voicePermissionDenied;

  /// No description provided for @voiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Recording unavailable: {error}'**
  String voiceUnavailable(String error);

  /// No description provided for @voiceStartTimeout.
  ///
  /// In en, this message translates to:
  /// **'Recording did not start within 8 seconds. Check the emulator microphone settings, or test on a physical device.'**
  String get voiceStartTimeout;

  /// No description provided for @voiceStartFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not start recording: {error}'**
  String voiceStartFailed(String error);

  /// No description provided for @voiceNoActiveRecording.
  ///
  /// In en, this message translates to:
  /// **'There is no active recording. Tap “Start recording” first.'**
  String get voiceNoActiveRecording;

  /// No description provided for @voiceUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Upload failed: {error}'**
  String voiceUploadFailed(String error);

  /// No description provided for @voiceStarting.
  ///
  /// In en, this message translates to:
  /// **'Starting recorder…'**
  String get voiceStarting;

  /// No description provided for @voiceRecording.
  ///
  /// In en, this message translates to:
  /// **'Recording…'**
  String get voiceRecording;

  /// No description provided for @voicePaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get voicePaused;

  /// No description provided for @voiceTapToStart.
  ///
  /// In en, this message translates to:
  /// **'Tap “Start recording” to begin'**
  String get voiceTapToStart;

  /// No description provided for @voiceStart.
  ///
  /// In en, this message translates to:
  /// **'Start recording'**
  String get voiceStart;

  /// No description provided for @voiceResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get voiceResume;

  /// No description provided for @voicePause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get voicePause;

  /// No description provided for @voiceFinishUpload.
  ///
  /// In en, this message translates to:
  /// **'Finish & upload'**
  String get voiceFinishUpload;

  /// No description provided for @voiceDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get voiceDiscard;

  /// No description provided for @voiceUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading…'**
  String get voiceUploading;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @profileRefund.
  ///
  /// In en, this message translates to:
  /// **'Apply for refund'**
  String get profileRefund;

  /// No description provided for @refundTitle.
  ///
  /// In en, this message translates to:
  /// **'Refund request'**
  String get refundTitle;

  /// No description provided for @refundOrderNoHint.
  ///
  /// In en, this message translates to:
  /// **'Order number'**
  String get refundOrderNoHint;

  /// No description provided for @refundReasonHint.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get refundReasonHint;

  /// No description provided for @refundSubmit.
  ///
  /// In en, this message translates to:
  /// **'Apply for refund'**
  String get refundSubmit;

  /// No description provided for @refundSuccess.
  ///
  /// In en, this message translates to:
  /// **'Refund request submitted. The amount will be returned via the original payment method.'**
  String get refundSuccess;

  /// No description provided for @refundFailed.
  ///
  /// In en, this message translates to:
  /// **'Refund failed: {message}'**
  String refundFailed(String message);

  /// No description provided for @storyToBiographyTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn your stories into a biography'**
  String get storyToBiographyTitle;

  /// No description provided for @storyToBiographyBody.
  ///
  /// In en, this message translates to:
  /// **'AI can organize your stories into chapters and compile them into a life biography.'**
  String get storyToBiographyBody;

  /// No description provided for @storyToBiographyButton.
  ///
  /// In en, this message translates to:
  /// **'Create biography'**
  String get storyToBiographyButton;

  /// No description provided for @biographyFromStoryHint.
  ///
  /// In en, this message translates to:
  /// **'Tip: You can create a biography from your existing stories; AI will organize them into chapters.'**
  String get biographyFromStoryHint;

  /// No description provided for @storySavedAndNext.
  ///
  /// In en, this message translates to:
  /// **'Story saved. Turn it into a biography?'**
  String get storySavedAndNext;

  /// No description provided for @actionCreateBiography.
  ///
  /// In en, this message translates to:
  /// **'Create biography'**
  String get actionCreateBiography;

  /// No description provided for @storyCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create story'**
  String get storyCreateTitle;

  /// No description provided for @storyAddImage.
  ///
  /// In en, this message translates to:
  /// **'Add image'**
  String get storyAddImage;

  /// No description provided for @storyImagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Story images'**
  String get storyImagesTitle;

  /// No description provided for @storyImageAdded.
  ///
  /// In en, this message translates to:
  /// **'Image added'**
  String get storyImageAdded;

  /// No description provided for @storyImageDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get storyImageDelete;

  /// No description provided for @storyImageFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to add image: {error}'**
  String storyImageFailed(String error);

  /// No description provided for @storiesEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Start capturing your memories today'**
  String get storiesEmptySubtitle;

  /// No description provided for @navFriends.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get navFriends;

  /// No description provided for @navChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get navChat;

  /// No description provided for @friendsTitle.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get friendsTitle;

  /// No description provided for @friendsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add friend'**
  String get friendsAdd;

  /// No description provided for @friendsAccountHint.
  ///
  /// In en, this message translates to:
  /// **'Friend account (email/phone)'**
  String get friendsAccountHint;

  /// No description provided for @friendsSendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get friendsSendRequest;

  /// No description provided for @friendsPending.
  ///
  /// In en, this message translates to:
  /// **'Pending requests'**
  String get friendsPending;

  /// No description provided for @friendsAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get friendsAccept;

  /// No description provided for @friendsReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get friendsReject;

  /// No description provided for @friendsRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get friendsRemove;

  /// No description provided for @friendsNoFriends.
  ///
  /// In en, this message translates to:
  /// **'No friends yet'**
  String get friendsNoFriends;

  /// No description provided for @friendsNoRequests.
  ///
  /// In en, this message translates to:
  /// **'No pending requests'**
  String get friendsNoRequests;

  /// No description provided for @friendAdded.
  ///
  /// In en, this message translates to:
  /// **'Friend request sent'**
  String get friendAdded;

  /// No description provided for @friendAccepted.
  ///
  /// In en, this message translates to:
  /// **'You are now friends'**
  String get friendAccepted;

  /// No description provided for @chatTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chatTitle;

  /// No description provided for @chatSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get chatSend;

  /// No description provided for @chatMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Message…'**
  String get chatMessageHint;

  /// No description provided for @chatShareStory.
  ///
  /// In en, this message translates to:
  /// **'Share story'**
  String get chatShareStory;

  /// No description provided for @shareStory.
  ///
  /// In en, this message translates to:
  /// **'Share story'**
  String get shareStory;

  /// No description provided for @chatSharedStory.
  ///
  /// In en, this message translates to:
  /// **'Shared a story'**
  String get chatSharedStory;

  /// No description provided for @chatNoMessages.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get chatNoMessages;

  /// No description provided for @chatBeFriendsFirst.
  ///
  /// In en, this message translates to:
  /// **'Become friends first to chat'**
  String get chatBeFriendsFirst;

  /// No description provided for @shareVia.
  ///
  /// In en, this message translates to:
  /// **'Share via'**
  String get shareVia;

  /// No description provided for @shareStoryFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to share: {error}'**
  String shareStoryFailed(String error);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
