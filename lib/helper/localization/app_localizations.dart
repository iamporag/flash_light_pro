import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'package:flash_light_pro/helper/localization/app_translations.dart';

// ignore_for_file: type=lint

/// Locale-aware strings backed by `assets/language/*.json`.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  static const List<Locale> supportedLocales = <Locale>[
    Locale('bn'),
    Locale('en'),
  ];

  String _t(String key, [Map<String, String>? params]) {
    var value =
        appTranslations[localeName]?[key] ?? appTranslations['en']![key] ?? key;
    if (params != null) {
      for (final entry in params.entries) {
        value = value.replaceAll('{${entry.key}}', entry.value);
      }
    }
    return value;
  }

  String get appName;
  String get appTagline;
  String get offlineFooter;
  String get screenFallbackFooter;
  String get modeTorch;
  String get modeScreen;
  String get modeSos;
  String get modeStrobe;
  String get modeMorse;
  String get modeFlashlight;
  String get modeScreenLight;
  String get modeSosSignal;
  String get modeMorsePlayback;
  String get statusTorchOn;
  String get statusScreenOn;
  String get statusSosActive;
  String get statusStrobeOn;
  String get statusMorsePaused;
  String get statusSendingMorse;
  String get statusChecking;
  String get statusTorchOff;
  String get statusTorchUnavailable;
  String get statusScreenOff;
  String get statusSosReady;
  String get statusSosNeedsTorch;
  String get statusStrobeReady;
  String get statusStrobeNeedsTorch;
  String get statusMorseReady;
  String subtitleAutoOff(String countdown);
  String get subtitleMorsePaused;
  String get subtitleTapStop;
  String get subtitleCheckingHardware;
  String get subtitleTorchReady;
  String get subtitleTorchUnavailable;
  String get subtitleScreenReady;
  String get subtitleSosReady;
  String get subtitleStrobeReady;
  String get subtitleMorseReady;
  String get hintStop;
  String get hintTorchOn;
  String get hintScreen;
  String get hintSos;
  String get hintStrobe;
  String get hintMorse;
  String announcementOn(String mode);
  String announcementOff(String mode);
  String timerCountdown(String countdown);
  String get timerOff;
  String timerPreset(int minutes);
  String get timerSheetTitle;
  String get timerSheetSubtitle;
  String timerTurningOff(String countdown);
  String timerPresetChip(int minutes);
  String get timerCustomLabel;
  String get timerSet;
  String get timerCancel;
  String get timerClose;
  String timerCustomError(int max);
  String get timerButton;
  String get flashlight;
  String get rearCameraTorch;
  String get noUsableTorch;
  String get torchStrength;
  String get torchStrengthUnsupported;
  String get screenLightWorksWithoutTorch;
  String get screenLight;
  String get screenPanelSubtitle;
  String get color;
  String get brightness;
  String get brightnessRestored;
  String get sosSignal;
  String get sosSubtitle;
  String get sosTransmitting;
  String get sosPlaysOnTorch;
  String get sosNeedsTorch;
  String get strobe;
  String get strobeSubtitle;
  String get flashSpeed;
  String speedHz(String value);
  String get photosensitivityWarning;
  String get morseTitle;
  String get morseSubtitle;
  String get message;
  String get morseHint;
  String get clearMessage;
  String get morsePreviewPlaceholder;
  String morseUnsupported(String characters);
  String get morsePlaysOnTorch;
  String get morseScreenFallback;
  String get pause;
  String get resume;
  String get stop;
  String get playMorse;
  String get typeMessage;
  String unsupportedCharacters(String characters);
  String get strobeNeedsTorchMessage;
  String get lightingError;
  String get dismiss;
  String get retry;
  String get errorUnavailable;
  String get errorCameraInUse;
  String get errorEnable;
  String get errorDisable;
  String get errorCheck;
  String get errorPlatform;
  String get errorUnexpected;
  String get exitScreenLight;
  String get hideCustomColor;
  String get customColor;
  String get screenColorWarm;
  String get screenColorNeutral;
  String get screenColorCool;
  String screenColorSemantics(String color);
  String get turnOffLight;
  String get hue;
  String get saturation;
  String get openSettings;
  String get settings;
  String get settingsSubtitle;
  String get language;
  String get languageEnglish;
  String get languageBengali;
  String get appearanceSection;
  String get motionSection;
  String get haptics;
  String get hapticsSubtitle;
  String get shakeToToggle;
  String get shakeSubtitleOn;
  String get shakeSubtitleOff;
  String get shakeSensitivity;
  String get sensitivityLow;
  String get sensitivityMedium;
  String get sensitivityHigh;
  String get shakeMonitoringActive;
  String get shakeMonitoringInactive;
  String get shakeNotificationsOff;
  String get shakeBackgroundUnsupported;
  String get keepScreenAwake;
  String get keepScreenAwakeSubtitle;
  String get backgroundSection;
  String get keepFlashlightOnBackground;
  String get keepFlashlightOnBackgroundSubtitle;
  String get keepFlashlightOnBackgroundUnsupported;
  String get backgroundNotificationsOff;
  String get reduceAnimations;
  String get reduceAnimationsSubtitle;
  String get defaultMode;
  String get defaultModeSubtitle;
  String get aboutSection;
  String get appInfo;
  String versionLabel(String version);
  String get privacyPolicy;
  String get openSourceLicenses;
  String get permissionsTitle;
  String get permissionsBody;
  String get volumeButtonsTitle;
  String get volumeButtonsBody;
  String get iosLimitationsTitle;
  String get iosLimitationsBody;
  String get madeOffline;
  String get privacyPolicyTitle;
  String get privacyIntro;
  String get privacyViewOnline;
  String get privacyLocalTitle;
  String get privacyLocalBody;
  String get privacyHardwareTitle;
  String get privacyHardwareBody;
  String get privacyAdsTitle;
  String get privacyAdsBody;
  String get privacyBillingTitle;
  String get privacyBillingBody;
  String get privacyNoAnalyticsTitle;
  String get privacyNoAnalyticsBody;
  String privacyPolicyFooter(String version);
  String get close;
  String get updateRequiredTitle;
  String get updateRequiredBody;
  String get updateRecommendedTitle;
  String get updateRecommendedBody;
  String get updateAvailableTitle;
  String get updateAvailableBody;
  String updateInstalledVersion(String version);
  String updateAvailableBuild(int build);
  String get updateVersionUnknown;
  String get updateNow;
  String get updateLater;
  String get updateOpenStore;
  String get updateTryAgain;
  String get updateDownloadingTitle;
  String get updateDownloadingBody;
  String get updateReadyTitle;
  String get updateReadyBody;
  String get updateInstallNow;
  String get updateInstallingTitle;
  String get updateInstallingBody;
  String get updateInstalledBody;
  String get updateErrorTitle;
  String get updateErrorBody;
  String get updateStoreError;
  String get updateCanceled;
  String get updateReadySnack;
  String get updateHide;
  String get updateContinueAnyway;
  String get updateCachedNotice;
  String get settingsUpdates;
  String get settingsUpdateCheck;
  String get settingsUpdateChecking;
  String get settingsUpToDate;
  String settingsUpdateAvailable(int build);
  String get settingsUpdateDownloading;
  String get settingsUpdateReady;
  String get settingsUpdateInstalling;
  String get settingsUpdateInstalled;
  String get settingsUpdateInstall;
  String get settingsUpdateAction;
  String get settingsUpdateCheckAction;
  String get settingsUpdateFailed;
  String get settingsUpdateStoreManaged;
  String get removeAdsTitle;
  String get removeAdsBody;
  String removeAdsPrice(String price);
  String get removeAdsOwned;
  String get removeAdsLoading;
  String get removeAdsPurchasing;
  String get removeAdsPending;
  String get removeAdsRestoring;
  String get removeAdsUnavailable;
  String get removeAdsPurchaseFailed;
  String get removeAdsPurchaseCanceled;
  String get removeAdsRestoreFailed;
  String get removeAdsNoPurchase;
  String get removeAdsProductNotFound;
  String get removeAdsRestore;
  String get removeAdsRetry;
  String get adLabel;
  String get privacyOptions;
  String get privacyOptionsBody;
  String get batterySection;
  String get batteryOptimizationTitle;
  String get batteryStatusOptimized;
  String get batteryStatusUnrestricted;
  String get batteryOptimizationBody;
  String get batteryAllowButton;
  String get batteryOpenSettings;
  String get batteryRequestDenied;
  String get batteryChecking;
  String get premiumBadgeUpgrade;
  String get premiumTitle;
  String get premiumDescription;
  String get premiumBenefitsTitle;
  String get premiumBenefitNoBanners;
  String get premiumBenefitNoNative;
  String get premiumBenefitNoInterstitials;
  String get premiumBenefitNoAppOpen;
  String get premiumBenefitUninterrupted;
  String get premiumBenefitLifetime;
  String get premiumOneTimePayment;
  String get premiumLifetimeAccess;
  String get premiumCta;
  String get premiumOneTimeNote;
  String get premiumOwnedBadge;
  String get premiumOwnedTitle;
  String get premiumOwnedDescription;
  String get premiumStorePriceLabel;
  String get termsAndConditions;
  String get termsEffectiveDate;
  String get termsIntro;
  String get termsViewOnline;
  String get termsLicenceTitle;
  String get termsLicenceBody;
  String get termsAdsTitle;
  String get termsAdsBody;
  String get termsSafetyTitle;
  String get termsSafetyBody;
  String get termsUseTitle;
  String get termsUseBody;
  String get termsPermissionsTitle;
  String get termsPermissionsBody;
  String get termsUpdatesTitle;
  String get termsUpdatesBody;
  String get termsIpTitle;
  String get termsIpBody;
  String get termsThirdPartyTitle;
  String get termsThirdPartyBody;
  String get termsLiabilityTitle;
  String get termsLiabilityBody;
  String get termsIndemnityTitle;
  String get termsIndemnityBody;
  String get termsLawTitle;
  String get termsLawBody;
  String get termsChangesTitle;
  String get termsChangesBody;
  String get termsFooter;
}

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => _t('appName');

  @override
  String get appTagline => _t('appTagline');

  @override
  String get offlineFooter => _t('offlineFooter');

  @override
  String get screenFallbackFooter => _t('screenFallbackFooter');

  @override
  String get modeTorch => _t('modeTorch');

  @override
  String get modeScreen => _t('modeScreen');

  @override
  String get modeSos => _t('modeSos');

  @override
  String get modeStrobe => _t('modeStrobe');

  @override
  String get modeMorse => _t('modeMorse');

  @override
  String get modeFlashlight => _t('modeFlashlight');

  @override
  String get modeScreenLight => _t('modeScreenLight');

  @override
  String get modeSosSignal => _t('modeSosSignal');

  @override
  String get modeMorsePlayback => _t('modeMorsePlayback');

  @override
  String get statusTorchOn => _t('statusTorchOn');

  @override
  String get statusScreenOn => _t('statusScreenOn');

  @override
  String get statusSosActive => _t('statusSosActive');

  @override
  String get statusStrobeOn => _t('statusStrobeOn');

  @override
  String get statusMorsePaused => _t('statusMorsePaused');

  @override
  String get statusSendingMorse => _t('statusSendingMorse');

  @override
  String get statusChecking => _t('statusChecking');

  @override
  String get statusTorchOff => _t('statusTorchOff');

  @override
  String get statusTorchUnavailable => _t('statusTorchUnavailable');

  @override
  String get statusScreenOff => _t('statusScreenOff');

  @override
  String get statusSosReady => _t('statusSosReady');

  @override
  String get statusSosNeedsTorch => _t('statusSosNeedsTorch');

  @override
  String get statusStrobeReady => _t('statusStrobeReady');

  @override
  String get statusStrobeNeedsTorch => _t('statusStrobeNeedsTorch');

  @override
  String get statusMorseReady => _t('statusMorseReady');

  @override
  String subtitleAutoOff(String countdown) {
    return _t('subtitleAutoOff', {'countdown': countdown});
  }

  @override
  String get subtitleMorsePaused => _t('subtitleMorsePaused');

  @override
  String get subtitleTapStop => _t('subtitleTapStop');

  @override
  String get subtitleCheckingHardware => _t('subtitleCheckingHardware');

  @override
  String get subtitleTorchReady => _t('subtitleTorchReady');

  @override
  String get subtitleTorchUnavailable => _t('subtitleTorchUnavailable');

  @override
  String get subtitleScreenReady => _t('subtitleScreenReady');

  @override
  String get subtitleSosReady => _t('subtitleSosReady');

  @override
  String get subtitleStrobeReady => _t('subtitleStrobeReady');

  @override
  String get subtitleMorseReady => _t('subtitleMorseReady');

  @override
  String get hintStop => _t('hintStop');

  @override
  String get hintTorchOn => _t('hintTorchOn');

  @override
  String get hintScreen => _t('hintScreen');

  @override
  String get hintSos => _t('hintSos');

  @override
  String get hintStrobe => _t('hintStrobe');

  @override
  String get hintMorse => _t('hintMorse');

  @override
  String announcementOn(String mode) {
    return _t('announcementOn', {'mode': mode});
  }

  @override
  String announcementOff(String mode) {
    return _t('announcementOff', {'mode': mode});
  }

  @override
  String timerCountdown(String countdown) {
    return _t('timerCountdown', {'countdown': countdown});
  }

  @override
  String get timerOff => _t('timerOff');

  @override
  String timerPreset(int minutes) {
    final String minutesString = intl.NumberFormat.decimalPattern(localeName)
        .format(minutes);
    return _t('timerPreset', {'minutes': minutesString});
  }

  @override
  String get timerSheetTitle => _t('timerSheetTitle');

  @override
  String get timerSheetSubtitle => _t('timerSheetSubtitle');

  @override
  String timerTurningOff(String countdown) {
    return _t('timerTurningOff', {'countdown': countdown});
  }

  @override
  String timerPresetChip(int minutes) {
    final String minutesString = intl.NumberFormat.decimalPattern(localeName)
        .format(minutes);
    return _t('timerPresetChip', {'minutes': minutesString});
  }

  @override
  String get timerCustomLabel => _t('timerCustomLabel');

  @override
  String get timerSet => _t('timerSet');

  @override
  String get timerCancel => _t('timerCancel');

  @override
  String get timerClose => _t('timerClose');

  @override
  String timerCustomError(int max) {
    final String maxString = intl.NumberFormat.decimalPattern(localeName)
        .format(max);
    return _t('timerCustomError', {'max': maxString});
  }

  @override
  String get timerButton => _t('timerButton');

  @override
  String get flashlight => _t('flashlight');

  @override
  String get rearCameraTorch => _t('rearCameraTorch');

  @override
  String get noUsableTorch => _t('noUsableTorch');

  @override
  String get torchStrength => _t('torchStrength');

  @override
  String get torchStrengthUnsupported => _t('torchStrengthUnsupported');

  @override
  String get screenLightWorksWithoutTorch => _t('screenLightWorksWithoutTorch');

  @override
  String get screenLight => _t('screenLight');

  @override
  String get screenPanelSubtitle => _t('screenPanelSubtitle');

  @override
  String get color => _t('color');

  @override
  String get brightness => _t('brightness');

  @override
  String get brightnessRestored => _t('brightnessRestored');

  @override
  String get sosSignal => _t('sosSignal');

  @override
  String get sosSubtitle => _t('sosSubtitle');

  @override
  String get sosTransmitting => _t('sosTransmitting');

  @override
  String get sosPlaysOnTorch => _t('sosPlaysOnTorch');

  @override
  String get sosNeedsTorch => _t('sosNeedsTorch');

  @override
  String get strobe => _t('strobe');

  @override
  String get strobeSubtitle => _t('strobeSubtitle');

  @override
  String get flashSpeed => _t('flashSpeed');

  @override
  String speedHz(String value) {
    return _t('speedHz', {'value': value});
  }

  @override
  String get photosensitivityWarning => _t('photosensitivityWarning');

  @override
  String get morseTitle => _t('morseTitle');

  @override
  String get morseSubtitle => _t('morseSubtitle');

  @override
  String get message => _t('message');

  @override
  String get morseHint => _t('morseHint');

  @override
  String get clearMessage => _t('clearMessage');

  @override
  String get morsePreviewPlaceholder => _t('morsePreviewPlaceholder');

  @override
  String morseUnsupported(String characters) {
    return _t('morseUnsupported', {'characters': characters});
  }

  @override
  String get morsePlaysOnTorch => _t('morsePlaysOnTorch');

  @override
  String get morseScreenFallback => _t('morseScreenFallback');

  @override
  String get pause => _t('pause');

  @override
  String get resume => _t('resume');

  @override
  String get stop => _t('stop');

  @override
  String get playMorse => _t('playMorse');

  @override
  String get typeMessage => _t('typeMessage');

  @override
  String unsupportedCharacters(String characters) {
    return _t('unsupportedCharacters', {'characters': characters});
  }

  @override
  String get strobeNeedsTorchMessage => _t('strobeNeedsTorchMessage');

  @override
  String get lightingError => _t('lightingError');

  @override
  String get dismiss => _t('dismiss');

  @override
  String get retry => _t('retry');

  @override
  String get errorUnavailable => _t('errorUnavailable');

  @override
  String get errorCameraInUse => _t('errorCameraInUse');

  @override
  String get errorEnable => _t('errorEnable');

  @override
  String get errorDisable => _t('errorDisable');

  @override
  String get errorCheck => _t('errorCheck');

  @override
  String get errorPlatform => _t('errorPlatform');

  @override
  String get errorUnexpected => _t('errorUnexpected');

  @override
  String get exitScreenLight => _t('exitScreenLight');

  @override
  String get hideCustomColor => _t('hideCustomColor');

  @override
  String get customColor => _t('customColor');

  @override
  String get screenColorWarm => _t('screenColorWarm');

  @override
  String get screenColorNeutral => _t('screenColorNeutral');

  @override
  String get screenColorCool => _t('screenColorCool');

  @override
  String screenColorSemantics(String color) {
    return _t('screenColorSemantics', {'color': color});
  }

  @override
  String get turnOffLight => _t('turnOffLight');

  @override
  String get hue => _t('hue');

  @override
  String get saturation => _t('saturation');

  @override
  String get openSettings => _t('openSettings');

  @override
  String get settings => _t('settings');

  @override
  String get settingsSubtitle => _t('settingsSubtitle');

  @override
  String get language => _t('language');

  @override
  String get languageEnglish => _t('languageEnglish');

  @override
  String get languageBengali => _t('languageBengali');

  @override
  String get appearanceSection => _t('appearanceSection');

  @override
  String get motionSection => _t('motionSection');

  @override
  String get haptics => _t('haptics');

  @override
  String get hapticsSubtitle => _t('hapticsSubtitle');

  @override
  String get shakeToToggle => _t('shakeToToggle');

  @override
  String get shakeSubtitleOn => _t('shakeSubtitleOn');

  @override
  String get shakeSubtitleOff => _t('shakeSubtitleOff');

  @override
  String get shakeSensitivity => _t('shakeSensitivity');

  @override
  String get sensitivityLow => _t('sensitivityLow');

  @override
  String get sensitivityMedium => _t('sensitivityMedium');

  @override
  String get sensitivityHigh => _t('sensitivityHigh');

  @override
  String get shakeMonitoringActive => _t('shakeMonitoringActive');

  @override
  String get shakeMonitoringInactive => _t('shakeMonitoringInactive');

  @override
  String get shakeNotificationsOff => _t('shakeNotificationsOff');

  @override
  String get shakeBackgroundUnsupported => _t('shakeBackgroundUnsupported');

  @override
  String get keepScreenAwake => _t('keepScreenAwake');

  @override
  String get keepScreenAwakeSubtitle => _t('keepScreenAwakeSubtitle');

  @override
  String get backgroundSection => _t('backgroundSection');

  @override
  String get keepFlashlightOnBackground => _t('keepFlashlightOnBackground');

  @override
  String get keepFlashlightOnBackgroundSubtitle =>
      _t('keepFlashlightOnBackgroundSubtitle');

  @override
  String get keepFlashlightOnBackgroundUnsupported =>
      _t('keepFlashlightOnBackgroundUnsupported');

  @override
  String get backgroundNotificationsOff => _t('backgroundNotificationsOff');

  @override
  String get reduceAnimations => _t('reduceAnimations');

  @override
  String get reduceAnimationsSubtitle => _t('reduceAnimationsSubtitle');

  @override
  String get defaultMode => _t('defaultMode');

  @override
  String get defaultModeSubtitle => _t('defaultModeSubtitle');

  @override
  String get aboutSection => _t('aboutSection');

  @override
  String get appInfo => _t('appInfo');

  @override
  String versionLabel(String version) {
    return _t('versionLabel', {'version': version});
  }

  @override
  String get privacyPolicy => _t('privacyPolicy');

  @override
  String get openSourceLicenses => _t('openSourceLicenses');

  @override
  String get permissionsTitle => _t('permissionsTitle');

  @override
  String get permissionsBody => _t('permissionsBody');

  @override
  String get volumeButtonsTitle => _t('volumeButtonsTitle');

  @override
  String get volumeButtonsBody => _t('volumeButtonsBody');

  @override
  String get iosLimitationsTitle => _t('iosLimitationsTitle');

  @override
  String get iosLimitationsBody => _t('iosLimitationsBody');

  @override
  String get madeOffline => _t('madeOffline');

  @override
  String get privacyPolicyTitle => _t('privacyPolicyTitle');

  @override
  String get privacyIntro => _t('privacyIntro');

  @override
  String get privacyViewOnline => _t('privacyViewOnline');

  @override
  String get privacyLocalTitle => _t('privacyLocalTitle');

  @override
  String get privacyLocalBody => _t('privacyLocalBody');

  @override
  String get privacyHardwareTitle => _t('privacyHardwareTitle');

  @override
  String get privacyHardwareBody => _t('privacyHardwareBody');

  @override
  String get privacyAdsTitle => _t('privacyAdsTitle');

  @override
  String get privacyAdsBody => _t('privacyAdsBody');

  @override
  String get privacyBillingTitle => _t('privacyBillingTitle');

  @override
  String get privacyBillingBody => _t('privacyBillingBody');

  @override
  String get privacyNoAnalyticsTitle => _t('privacyNoAnalyticsTitle');

  @override
  String get privacyNoAnalyticsBody => _t('privacyNoAnalyticsBody');

  @override
  String privacyPolicyFooter(String version) {
    return _t('privacyPolicyFooter', {'version': version});
  }

  @override
  String get close => _t('close');

  @override
  String get updateRequiredTitle => _t('updateRequiredTitle');

  @override
  String get updateRequiredBody => _t('updateRequiredBody');

  @override
  String get updateRecommendedTitle => _t('updateRecommendedTitle');

  @override
  String get updateRecommendedBody => _t('updateRecommendedBody');

  @override
  String get updateAvailableTitle => _t('updateAvailableTitle');

  @override
  String get updateAvailableBody => _t('updateAvailableBody');

  @override
  String updateInstalledVersion(String version) {
    return _t('updateInstalledVersion', {'version': version});
  }

  @override
  String updateAvailableBuild(int build) {
    return _t('updateAvailableBuild', {'build': '$build'});
  }

  @override
  String get updateVersionUnknown => _t('updateVersionUnknown');

  @override
  String get updateNow => _t('updateNow');

  @override
  String get updateLater => _t('updateLater');

  @override
  String get updateOpenStore => _t('updateOpenStore');

  @override
  String get updateTryAgain => _t('updateTryAgain');

  @override
  String get updateDownloadingTitle => _t('updateDownloadingTitle');

  @override
  String get updateDownloadingBody => _t('updateDownloadingBody');

  @override
  String get updateReadyTitle => _t('updateReadyTitle');

  @override
  String get updateReadyBody => _t('updateReadyBody');

  @override
  String get updateInstallNow => _t('updateInstallNow');

  @override
  String get updateInstallingTitle => _t('updateInstallingTitle');

  @override
  String get updateInstallingBody => _t('updateInstallingBody');

  @override
  String get updateInstalledBody => _t('updateInstalledBody');

  @override
  String get updateErrorTitle => _t('updateErrorTitle');

  @override
  String get updateErrorBody => _t('updateErrorBody');

  @override
  String get updateStoreError => _t('updateStoreError');

  @override
  String get updateCanceled => _t('updateCanceled');

  @override
  String get updateReadySnack => _t('updateReadySnack');

  @override
  String get updateHide => _t('updateHide');

  @override
  String get updateContinueAnyway => _t('updateContinueAnyway');

  @override
  String get updateCachedNotice => _t('updateCachedNotice');

  @override
  String get settingsUpdates => _t('settingsUpdates');

  @override
  String get settingsUpdateCheck => _t('settingsUpdateCheck');

  @override
  String get settingsUpdateChecking => _t('settingsUpdateChecking');

  @override
  String get settingsUpToDate => _t('settingsUpToDate');

  @override
  String settingsUpdateAvailable(int build) {
    return _t('settingsUpdateAvailable', {'build': '$build'});
  }

  @override
  String get settingsUpdateDownloading => _t('settingsUpdateDownloading');

  @override
  String get settingsUpdateReady => _t('settingsUpdateReady');

  @override
  String get settingsUpdateInstalling => _t('settingsUpdateInstalling');

  @override
  String get settingsUpdateInstalled => _t('settingsUpdateInstalled');

  @override
  String get settingsUpdateInstall => _t('settingsUpdateInstall');

  @override
  String get settingsUpdateAction => _t('settingsUpdateAction');

  @override
  String get settingsUpdateCheckAction => _t('settingsUpdateCheckAction');

  @override
  String get settingsUpdateFailed => _t('settingsUpdateFailed');

  @override
  String get settingsUpdateStoreManaged => _t('settingsUpdateStoreManaged');

  @override
  String get removeAdsTitle => _t('removeAdsTitle');

  @override
  String get removeAdsBody => _t('removeAdsBody');

  @override
  String removeAdsPrice(String price) {
    return _t('removeAdsPrice', {'price': price});
  }

  @override
  String get removeAdsOwned => _t('removeAdsOwned');

  @override
  String get removeAdsLoading => _t('removeAdsLoading');

  @override
  String get removeAdsPurchasing => _t('removeAdsPurchasing');

  @override
  String get removeAdsPending => _t('removeAdsPending');

  @override
  String get removeAdsRestoring => _t('removeAdsRestoring');

  @override
  String get removeAdsUnavailable => _t('removeAdsUnavailable');

  @override
  String get removeAdsPurchaseFailed => _t('removeAdsPurchaseFailed');

  @override
  String get removeAdsPurchaseCanceled => _t('removeAdsPurchaseCanceled');

  @override
  String get removeAdsRestoreFailed => _t('removeAdsRestoreFailed');

  @override
  String get removeAdsNoPurchase => _t('removeAdsNoPurchase');

  @override
  String get removeAdsProductNotFound => _t('removeAdsProductNotFound');

  @override
  String get removeAdsRestore => _t('removeAdsRestore');

  @override
  String get removeAdsRetry => _t('removeAdsRetry');

  @override
  String get adLabel => _t('adLabel');

  @override
  String get privacyOptions => _t('privacyOptions');

  @override
  String get privacyOptionsBody => _t('privacyOptionsBody');

  @override
  String get batterySection => _t('batterySection');

  @override
  String get batteryOptimizationTitle => _t('batteryOptimizationTitle');

  @override
  String get batteryStatusOptimized => _t('batteryStatusOptimized');

  @override
  String get batteryStatusUnrestricted => _t('batteryStatusUnrestricted');

  @override
  String get batteryOptimizationBody => _t('batteryOptimizationBody');

  @override
  String get batteryAllowButton => _t('batteryAllowButton');

  @override
  String get batteryOpenSettings => _t('batteryOpenSettings');

  @override
  String get batteryRequestDenied => _t('batteryRequestDenied');

  @override
  String get batteryChecking => _t('batteryChecking');

  @override
  String get premiumBadgeUpgrade => _t('premiumBadgeUpgrade');

  @override
  String get premiumTitle => _t('premiumTitle');

  @override
  String get premiumDescription => _t('premiumDescription');

  @override
  String get premiumBenefitsTitle => _t('premiumBenefitsTitle');

  @override
  String get premiumBenefitNoBanners => _t('premiumBenefitNoBanners');

  @override
  String get premiumBenefitNoNative => _t('premiumBenefitNoNative');

  @override
  String get premiumBenefitNoInterstitials =>
      _t('premiumBenefitNoInterstitials');

  @override
  String get premiumBenefitNoAppOpen => _t('premiumBenefitNoAppOpen');

  @override
  String get premiumBenefitUninterrupted => _t('premiumBenefitUninterrupted');

  @override
  String get premiumBenefitLifetime => _t('premiumBenefitLifetime');

  @override
  String get premiumOneTimePayment => _t('premiumOneTimePayment');

  @override
  String get premiumLifetimeAccess => _t('premiumLifetimeAccess');

  @override
  String get premiumCta => _t('premiumCta');

  @override
  String get premiumOneTimeNote => _t('premiumOneTimeNote');

  @override
  String get premiumOwnedBadge => _t('premiumOwnedBadge');

  @override
  String get premiumOwnedTitle => _t('premiumOwnedTitle');

  @override
  String get premiumOwnedDescription => _t('premiumOwnedDescription');

  @override
  String get premiumStorePriceLabel => _t('premiumStorePriceLabel');

  @override
  String get termsAndConditions => _t('termsAndConditions');

  @override
  String get termsEffectiveDate => _t('termsEffectiveDate');

  @override
  String get termsIntro => _t('termsIntro');

  @override
  String get termsViewOnline => _t('termsViewOnline');

  @override
  String get termsLicenceTitle => _t('termsLicenceTitle');

  @override
  String get termsLicenceBody => _t('termsLicenceBody');

  @override
  String get termsAdsTitle => _t('termsAdsTitle');

  @override
  String get termsAdsBody => _t('termsAdsBody');

  @override
  String get termsSafetyTitle => _t('termsSafetyTitle');

  @override
  String get termsSafetyBody => _t('termsSafetyBody');

  @override
  String get termsUseTitle => _t('termsUseTitle');

  @override
  String get termsUseBody => _t('termsUseBody');

  @override
  String get termsPermissionsTitle => _t('termsPermissionsTitle');

  @override
  String get termsPermissionsBody => _t('termsPermissionsBody');

  @override
  String get termsUpdatesTitle => _t('termsUpdatesTitle');

  @override
  String get termsUpdatesBody => _t('termsUpdatesBody');

  @override
  String get termsIpTitle => _t('termsIpTitle');

  @override
  String get termsIpBody => _t('termsIpBody');

  @override
  String get termsThirdPartyTitle => _t('termsThirdPartyTitle');

  @override
  String get termsThirdPartyBody => _t('termsThirdPartyBody');

  @override
  String get termsLiabilityTitle => _t('termsLiabilityTitle');

  @override
  String get termsLiabilityBody => _t('termsLiabilityBody');

  @override
  String get termsIndemnityTitle => _t('termsIndemnityTitle');

  @override
  String get termsIndemnityBody => _t('termsIndemnityBody');

  @override
  String get termsLawTitle => _t('termsLawTitle');

  @override
  String get termsLawBody => _t('termsLawBody');

  @override
  String get termsChangesTitle => _t('termsChangesTitle');

  @override
  String get termsChangesBody => _t('termsChangesBody');

  @override
  String get termsFooter => _t('termsFooter');
}

/// The translations for Bengali (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get appName => _t('appName');

  @override
  String get appTagline => _t('appTagline');

  @override
  String get offlineFooter => _t('offlineFooter');

  @override
  String get screenFallbackFooter => _t('screenFallbackFooter');

  @override
  String get modeTorch => _t('modeTorch');

  @override
  String get modeScreen => _t('modeScreen');

  @override
  String get modeSos => _t('modeSos');

  @override
  String get modeStrobe => _t('modeStrobe');

  @override
  String get modeMorse => _t('modeMorse');

  @override
  String get modeFlashlight => _t('modeFlashlight');

  @override
  String get modeScreenLight => _t('modeScreenLight');

  @override
  String get modeSosSignal => _t('modeSosSignal');

  @override
  String get modeMorsePlayback => _t('modeMorsePlayback');

  @override
  String get statusTorchOn => _t('statusTorchOn');

  @override
  String get statusScreenOn => _t('statusScreenOn');

  @override
  String get statusSosActive => _t('statusSosActive');

  @override
  String get statusStrobeOn => _t('statusStrobeOn');

  @override
  String get statusMorsePaused => _t('statusMorsePaused');

  @override
  String get statusSendingMorse => _t('statusSendingMorse');

  @override
  String get statusChecking => _t('statusChecking');

  @override
  String get statusTorchOff => _t('statusTorchOff');

  @override
  String get statusTorchUnavailable => _t('statusTorchUnavailable');

  @override
  String get statusScreenOff => _t('statusScreenOff');

  @override
  String get statusSosReady => _t('statusSosReady');

  @override
  String get statusSosNeedsTorch => _t('statusSosNeedsTorch');

  @override
  String get statusStrobeReady => _t('statusStrobeReady');

  @override
  String get statusStrobeNeedsTorch => _t('statusStrobeNeedsTorch');

  @override
  String get statusMorseReady => _t('statusMorseReady');

  @override
  String subtitleAutoOff(String countdown) {
    return _t('subtitleAutoOff', {'countdown': countdown});
  }

  @override
  String get subtitleMorsePaused => _t('subtitleMorsePaused');

  @override
  String get subtitleTapStop => _t('subtitleTapStop');

  @override
  String get subtitleCheckingHardware => _t('subtitleCheckingHardware');

  @override
  String get subtitleTorchReady => _t('subtitleTorchReady');

  @override
  String get subtitleTorchUnavailable => _t('subtitleTorchUnavailable');

  @override
  String get subtitleScreenReady => _t('subtitleScreenReady');

  @override
  String get subtitleSosReady => _t('subtitleSosReady');

  @override
  String get subtitleStrobeReady => _t('subtitleStrobeReady');

  @override
  String get subtitleMorseReady => _t('subtitleMorseReady');

  @override
  String get hintStop => _t('hintStop');

  @override
  String get hintTorchOn => _t('hintTorchOn');

  @override
  String get hintScreen => _t('hintScreen');

  @override
  String get hintSos => _t('hintSos');

  @override
  String get hintStrobe => _t('hintStrobe');

  @override
  String get hintMorse => _t('hintMorse');

  @override
  String announcementOn(String mode) {
    return _t('announcementOn', {'mode': mode});
  }

  @override
  String announcementOff(String mode) {
    return _t('announcementOff', {'mode': mode});
  }

  @override
  String timerCountdown(String countdown) {
    return _t('timerCountdown', {'countdown': countdown});
  }

  @override
  String get timerOff => _t('timerOff');

  @override
  String timerPreset(int minutes) {
    final String minutesString = intl.NumberFormat.decimalPattern(localeName)
        .format(minutes);
    return _t('timerPreset', {'minutes': minutesString});
  }

  @override
  String get timerSheetTitle => _t('timerSheetTitle');

  @override
  String get timerSheetSubtitle => _t('timerSheetSubtitle');

  @override
  String timerTurningOff(String countdown) {
    return _t('timerTurningOff', {'countdown': countdown});
  }

  @override
  String timerPresetChip(int minutes) {
    final String minutesString = intl.NumberFormat.decimalPattern(localeName)
        .format(minutes);
    return _t('timerPresetChip', {'minutes': minutesString});
  }

  @override
  String get timerCustomLabel => _t('timerCustomLabel');

  @override
  String get timerSet => _t('timerSet');

  @override
  String get timerCancel => _t('timerCancel');

  @override
  String get timerClose => _t('timerClose');

  @override
  String timerCustomError(int max) {
    final String maxString = intl.NumberFormat.decimalPattern(localeName)
        .format(max);
    return _t('timerCustomError', {'max': maxString});
  }

  @override
  String get timerButton => _t('timerButton');

  @override
  String get flashlight => _t('flashlight');

  @override
  String get rearCameraTorch => _t('rearCameraTorch');

  @override
  String get noUsableTorch => _t('noUsableTorch');

  @override
  String get torchStrength => _t('torchStrength');

  @override
  String get torchStrengthUnsupported => _t('torchStrengthUnsupported');

  @override
  String get screenLightWorksWithoutTorch => _t('screenLightWorksWithoutTorch');

  @override
  String get screenLight => _t('screenLight');

  @override
  String get screenPanelSubtitle => _t('screenPanelSubtitle');

  @override
  String get color => _t('color');

  @override
  String get brightness => _t('brightness');

  @override
  String get brightnessRestored => _t('brightnessRestored');

  @override
  String get sosSignal => _t('sosSignal');

  @override
  String get sosSubtitle => _t('sosSubtitle');

  @override
  String get sosTransmitting => _t('sosTransmitting');

  @override
  String get sosPlaysOnTorch => _t('sosPlaysOnTorch');

  @override
  String get sosNeedsTorch => _t('sosNeedsTorch');

  @override
  String get strobe => _t('strobe');

  @override
  String get strobeSubtitle => _t('strobeSubtitle');

  @override
  String get flashSpeed => _t('flashSpeed');

  @override
  String speedHz(String value) {
    return _t('speedHz', {'value': value});
  }

  @override
  String get photosensitivityWarning => _t('photosensitivityWarning');

  @override
  String get morseTitle => _t('morseTitle');

  @override
  String get morseSubtitle => _t('morseSubtitle');

  @override
  String get message => _t('message');

  @override
  String get morseHint => _t('morseHint');

  @override
  String get clearMessage => _t('clearMessage');

  @override
  String get morsePreviewPlaceholder => _t('morsePreviewPlaceholder');

  @override
  String morseUnsupported(String characters) {
    return _t('morseUnsupported', {'characters': characters});
  }

  @override
  String get morsePlaysOnTorch => _t('morsePlaysOnTorch');

  @override
  String get morseScreenFallback => _t('morseScreenFallback');

  @override
  String get pause => _t('pause');

  @override
  String get resume => _t('resume');

  @override
  String get stop => _t('stop');

  @override
  String get playMorse => _t('playMorse');

  @override
  String get typeMessage => _t('typeMessage');

  @override
  String unsupportedCharacters(String characters) {
    return _t('unsupportedCharacters', {'characters': characters});
  }

  @override
  String get strobeNeedsTorchMessage => _t('strobeNeedsTorchMessage');

  @override
  String get lightingError => _t('lightingError');

  @override
  String get dismiss => _t('dismiss');

  @override
  String get retry => _t('retry');

  @override
  String get errorUnavailable => _t('errorUnavailable');

  @override
  String get errorCameraInUse => _t('errorCameraInUse');

  @override
  String get errorEnable => _t('errorEnable');

  @override
  String get errorDisable => _t('errorDisable');

  @override
  String get errorCheck => _t('errorCheck');

  @override
  String get errorPlatform => _t('errorPlatform');

  @override
  String get errorUnexpected => _t('errorUnexpected');

  @override
  String get exitScreenLight => _t('exitScreenLight');

  @override
  String get hideCustomColor => _t('hideCustomColor');

  @override
  String get customColor => _t('customColor');

  @override
  String get screenColorWarm => _t('screenColorWarm');

  @override
  String get screenColorNeutral => _t('screenColorNeutral');

  @override
  String get screenColorCool => _t('screenColorCool');

  @override
  String screenColorSemantics(String color) {
    return _t('screenColorSemantics', {'color': color});
  }

  @override
  String get turnOffLight => _t('turnOffLight');

  @override
  String get hue => _t('hue');

  @override
  String get saturation => _t('saturation');

  @override
  String get openSettings => _t('openSettings');

  @override
  String get settings => _t('settings');

  @override
  String get settingsSubtitle => _t('settingsSubtitle');

  @override
  String get language => _t('language');

  @override
  String get languageEnglish => _t('languageEnglish');

  @override
  String get languageBengali => _t('languageBengali');

  @override
  String get appearanceSection => _t('appearanceSection');

  @override
  String get motionSection => _t('motionSection');

  @override
  String get haptics => _t('haptics');

  @override
  String get hapticsSubtitle => _t('hapticsSubtitle');

  @override
  String get shakeToToggle => _t('shakeToToggle');

  @override
  String get shakeSubtitleOn => _t('shakeSubtitleOn');

  @override
  String get shakeSubtitleOff => _t('shakeSubtitleOff');

  @override
  String get shakeSensitivity => _t('shakeSensitivity');

  @override
  String get sensitivityLow => _t('sensitivityLow');

  @override
  String get sensitivityMedium => _t('sensitivityMedium');

  @override
  String get sensitivityHigh => _t('sensitivityHigh');

  @override
  String get shakeMonitoringActive => _t('shakeMonitoringActive');

  @override
  String get shakeMonitoringInactive => _t('shakeMonitoringInactive');

  @override
  String get shakeNotificationsOff => _t('shakeNotificationsOff');

  @override
  String get shakeBackgroundUnsupported => _t('shakeBackgroundUnsupported');

  @override
  String get keepScreenAwake => _t('keepScreenAwake');

  @override
  String get keepScreenAwakeSubtitle => _t('keepScreenAwakeSubtitle');

  @override
  String get backgroundSection => _t('backgroundSection');

  @override
  String get keepFlashlightOnBackground => _t('keepFlashlightOnBackground');

  @override
  String get keepFlashlightOnBackgroundSubtitle =>
      _t('keepFlashlightOnBackgroundSubtitle');

  @override
  String get keepFlashlightOnBackgroundUnsupported =>
      _t('keepFlashlightOnBackgroundUnsupported');

  @override
  String get backgroundNotificationsOff => _t('backgroundNotificationsOff');

  @override
  String get reduceAnimations => _t('reduceAnimations');

  @override
  String get reduceAnimationsSubtitle => _t('reduceAnimationsSubtitle');

  @override
  String get defaultMode => _t('defaultMode');

  @override
  String get defaultModeSubtitle => _t('defaultModeSubtitle');

  @override
  String get aboutSection => _t('aboutSection');

  @override
  String get appInfo => _t('appInfo');

  @override
  String versionLabel(String version) {
    return _t('versionLabel', {'version': version});
  }

  @override
  String get privacyPolicy => _t('privacyPolicy');

  @override
  String get openSourceLicenses => _t('openSourceLicenses');

  @override
  String get permissionsTitle => _t('permissionsTitle');

  @override
  String get permissionsBody => _t('permissionsBody');

  @override
  String get volumeButtonsTitle => _t('volumeButtonsTitle');

  @override
  String get volumeButtonsBody => _t('volumeButtonsBody');

  @override
  String get iosLimitationsTitle => _t('iosLimitationsTitle');

  @override
  String get iosLimitationsBody => _t('iosLimitationsBody');

  @override
  String get madeOffline => _t('madeOffline');

  @override
  String get privacyPolicyTitle => _t('privacyPolicyTitle');

  @override
  String get privacyIntro => _t('privacyIntro');

  @override
  String get privacyViewOnline => _t('privacyViewOnline');

  @override
  String get privacyLocalTitle => _t('privacyLocalTitle');

  @override
  String get privacyLocalBody => _t('privacyLocalBody');

  @override
  String get privacyHardwareTitle => _t('privacyHardwareTitle');

  @override
  String get privacyHardwareBody => _t('privacyHardwareBody');

  @override
  String get privacyAdsTitle => _t('privacyAdsTitle');

  @override
  String get privacyAdsBody => _t('privacyAdsBody');

  @override
  String get privacyBillingTitle => _t('privacyBillingTitle');

  @override
  String get privacyBillingBody => _t('privacyBillingBody');

  @override
  String get privacyNoAnalyticsTitle => _t('privacyNoAnalyticsTitle');

  @override
  String get privacyNoAnalyticsBody => _t('privacyNoAnalyticsBody');

  @override
  String privacyPolicyFooter(String version) {
    return _t('privacyPolicyFooter', {'version': version});
  }

  @override
  String get close => _t('close');

  @override
  String get updateRequiredTitle => _t('updateRequiredTitle');

  @override
  String get updateRequiredBody => _t('updateRequiredBody');

  @override
  String get updateRecommendedTitle => _t('updateRecommendedTitle');

  @override
  String get updateRecommendedBody => _t('updateRecommendedBody');

  @override
  String get updateAvailableTitle => _t('updateAvailableTitle');

  @override
  String get updateAvailableBody => _t('updateAvailableBody');

  @override
  String updateInstalledVersion(String version) {
    return _t('updateInstalledVersion', {'version': version});
  }

  @override
  String updateAvailableBuild(int build) {
    return _t('updateAvailableBuild', {'build': '$build'});
  }

  @override
  String get updateVersionUnknown => _t('updateVersionUnknown');

  @override
  String get updateNow => _t('updateNow');

  @override
  String get updateLater => _t('updateLater');

  @override
  String get updateOpenStore => _t('updateOpenStore');

  @override
  String get updateTryAgain => _t('updateTryAgain');

  @override
  String get updateDownloadingTitle => _t('updateDownloadingTitle');

  @override
  String get updateDownloadingBody => _t('updateDownloadingBody');

  @override
  String get updateReadyTitle => _t('updateReadyTitle');

  @override
  String get updateReadyBody => _t('updateReadyBody');

  @override
  String get updateInstallNow => _t('updateInstallNow');

  @override
  String get updateInstallingTitle => _t('updateInstallingTitle');

  @override
  String get updateInstallingBody => _t('updateInstallingBody');

  @override
  String get updateInstalledBody => _t('updateInstalledBody');

  @override
  String get updateErrorTitle => _t('updateErrorTitle');

  @override
  String get updateErrorBody => _t('updateErrorBody');

  @override
  String get updateStoreError => _t('updateStoreError');

  @override
  String get updateCanceled => _t('updateCanceled');

  @override
  String get updateReadySnack => _t('updateReadySnack');

  @override
  String get updateHide => _t('updateHide');

  @override
  String get updateContinueAnyway => _t('updateContinueAnyway');

  @override
  String get updateCachedNotice => _t('updateCachedNotice');

  @override
  String get settingsUpdates => _t('settingsUpdates');

  @override
  String get settingsUpdateCheck => _t('settingsUpdateCheck');

  @override
  String get settingsUpdateChecking => _t('settingsUpdateChecking');

  @override
  String get settingsUpToDate => _t('settingsUpToDate');

  @override
  String settingsUpdateAvailable(int build) {
    return _t('settingsUpdateAvailable', {'build': '$build'});
  }

  @override
  String get settingsUpdateDownloading => _t('settingsUpdateDownloading');

  @override
  String get settingsUpdateReady => _t('settingsUpdateReady');

  @override
  String get settingsUpdateInstalling => _t('settingsUpdateInstalling');

  @override
  String get settingsUpdateInstalled => _t('settingsUpdateInstalled');

  @override
  String get settingsUpdateInstall => _t('settingsUpdateInstall');

  @override
  String get settingsUpdateAction => _t('settingsUpdateAction');

  @override
  String get settingsUpdateCheckAction => _t('settingsUpdateCheckAction');

  @override
  String get settingsUpdateFailed => _t('settingsUpdateFailed');

  @override
  String get settingsUpdateStoreManaged => _t('settingsUpdateStoreManaged');

  @override
  String get removeAdsTitle => _t('removeAdsTitle');

  @override
  String get removeAdsBody => _t('removeAdsBody');

  @override
  String removeAdsPrice(String price) {
    return _t('removeAdsPrice', {'price': price});
  }

  @override
  String get removeAdsOwned => _t('removeAdsOwned');

  @override
  String get removeAdsLoading => _t('removeAdsLoading');

  @override
  String get removeAdsPurchasing => _t('removeAdsPurchasing');

  @override
  String get removeAdsPending => _t('removeAdsPending');

  @override
  String get removeAdsRestoring => _t('removeAdsRestoring');

  @override
  String get removeAdsUnavailable => _t('removeAdsUnavailable');

  @override
  String get removeAdsPurchaseFailed => _t('removeAdsPurchaseFailed');

  @override
  String get removeAdsPurchaseCanceled => _t('removeAdsPurchaseCanceled');

  @override
  String get removeAdsRestoreFailed => _t('removeAdsRestoreFailed');

  @override
  String get removeAdsNoPurchase => _t('removeAdsNoPurchase');

  @override
  String get removeAdsProductNotFound => _t('removeAdsProductNotFound');

  @override
  String get removeAdsRestore => _t('removeAdsRestore');

  @override
  String get removeAdsRetry => _t('removeAdsRetry');

  @override
  String get adLabel => _t('adLabel');

  @override
  String get privacyOptions => _t('privacyOptions');

  @override
  String get privacyOptionsBody => _t('privacyOptionsBody');

  @override
  String get batterySection => _t('batterySection');

  @override
  String get batteryOptimizationTitle => _t('batteryOptimizationTitle');

  @override
  String get batteryStatusOptimized => _t('batteryStatusOptimized');

  @override
  String get batteryStatusUnrestricted => _t('batteryStatusUnrestricted');

  @override
  String get batteryOptimizationBody => _t('batteryOptimizationBody');

  @override
  String get batteryAllowButton => _t('batteryAllowButton');

  @override
  String get batteryOpenSettings => _t('batteryOpenSettings');

  @override
  String get batteryRequestDenied => _t('batteryRequestDenied');

  @override
  String get batteryChecking => _t('batteryChecking');

  @override
  String get premiumBadgeUpgrade => _t('premiumBadgeUpgrade');

  @override
  String get premiumTitle => _t('premiumTitle');

  @override
  String get premiumDescription => _t('premiumDescription');

  @override
  String get premiumBenefitsTitle => _t('premiumBenefitsTitle');

  @override
  String get premiumBenefitNoBanners => _t('premiumBenefitNoBanners');

  @override
  String get premiumBenefitNoNative => _t('premiumBenefitNoNative');

  @override
  String get premiumBenefitNoInterstitials =>
      _t('premiumBenefitNoInterstitials');

  @override
  String get premiumBenefitNoAppOpen => _t('premiumBenefitNoAppOpen');

  @override
  String get premiumBenefitUninterrupted => _t('premiumBenefitUninterrupted');

  @override
  String get premiumBenefitLifetime => _t('premiumBenefitLifetime');

  @override
  String get premiumOneTimePayment => _t('premiumOneTimePayment');

  @override
  String get premiumLifetimeAccess => _t('premiumLifetimeAccess');

  @override
  String get premiumCta => _t('premiumCta');

  @override
  String get premiumOneTimeNote => _t('premiumOneTimeNote');

  @override
  String get premiumOwnedBadge => _t('premiumOwnedBadge');

  @override
  String get premiumOwnedTitle => _t('premiumOwnedTitle');

  @override
  String get premiumOwnedDescription => _t('premiumOwnedDescription');

  @override
  String get premiumStorePriceLabel => _t('premiumStorePriceLabel');

  @override
  String get termsAndConditions => _t('termsAndConditions');

  @override
  String get termsEffectiveDate => _t('termsEffectiveDate');

  @override
  String get termsIntro => _t('termsIntro');

  @override
  String get termsViewOnline => _t('termsViewOnline');

  @override
  String get termsLicenceTitle => _t('termsLicenceTitle');

  @override
  String get termsLicenceBody => _t('termsLicenceBody');

  @override
  String get termsAdsTitle => _t('termsAdsTitle');

  @override
  String get termsAdsBody => _t('termsAdsBody');

  @override
  String get termsSafetyTitle => _t('termsSafetyTitle');

  @override
  String get termsSafetyBody => _t('termsSafetyBody');

  @override
  String get termsUseTitle => _t('termsUseTitle');

  @override
  String get termsUseBody => _t('termsUseBody');

  @override
  String get termsPermissionsTitle => _t('termsPermissionsTitle');

  @override
  String get termsPermissionsBody => _t('termsPermissionsBody');

  @override
  String get termsUpdatesTitle => _t('termsUpdatesTitle');

  @override
  String get termsUpdatesBody => _t('termsUpdatesBody');

  @override
  String get termsIpTitle => _t('termsIpTitle');

  @override
  String get termsIpBody => _t('termsIpBody');

  @override
  String get termsThirdPartyTitle => _t('termsThirdPartyTitle');

  @override
  String get termsThirdPartyBody => _t('termsThirdPartyBody');

  @override
  String get termsLiabilityTitle => _t('termsLiabilityTitle');

  @override
  String get termsLiabilityBody => _t('termsLiabilityBody');

  @override
  String get termsIndemnityTitle => _t('termsIndemnityTitle');

  @override
  String get termsIndemnityBody => _t('termsIndemnityBody');

  @override
  String get termsLawTitle => _t('termsLawTitle');

  @override
  String get termsLawBody => _t('termsLawBody');

  @override
  String get termsChangesTitle => _t('termsChangesTitle');

  @override
  String get termsChangesBody => _t('termsChangesBody');

  @override
  String get termsFooter => _t('termsFooter');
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
      <String>['bn', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale".',
  );
}
