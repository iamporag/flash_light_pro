import 'dart:io';

import 'package:flutter/foundation.dart';

import 'package:flash_light_pro/core/config/admob/admob_ids.dart';
import 'package:flash_light_pro/data/model/ad_models.dart';

/// Platform-branching access to the AdMob unit IDs.
///
/// The literal IDs stay in [AdMobIds]; this helper picks the right one for the
/// current platform, so a screen or controller never has to ask which OS it is
/// on. `--dart-define` overrides still win per format, which is what makes it
/// possible to point a build at another AdMob account without editing code.
abstract final class AdHelper {
  static const String _androidBannerId = String.fromEnvironment(
    'ADMOB_ANDROID_BANNER_ID',
  );
  static const String _androidNativeId = String.fromEnvironment(
    'ADMOB_ANDROID_NATIVE_ID',
  );
  static const String _androidInterstitialId = String.fromEnvironment(
    'ADMOB_ANDROID_INTERSTITIAL_ID',
  );
  static const String _androidRewardedId = String.fromEnvironment(
    'ADMOB_ANDROID_REWARDED_ID',
  );
  static const String _androidAppOpenId = String.fromEnvironment(
    'ADMOB_ANDROID_APP_OPEN_ID',
  );
  static const String _iosBannerId = String.fromEnvironment(
    'ADMOB_IOS_BANNER_ID',
  );
  static const String _iosNativeId = String.fromEnvironment(
    'ADMOB_IOS_NATIVE_ID',
  );
  static const String _iosInterstitialId = String.fromEnvironment(
    'ADMOB_IOS_INTERSTITIAL_ID',
  );
  static const String _iosRewardedId = String.fromEnvironment(
    'ADMOB_IOS_REWARDED_ID',
  );
  static const String _iosAppOpenId = String.fromEnvironment(
    'ADMOB_IOS_APP_OPEN_ID',
  );

  static const bool _forceTestMode = bool.fromEnvironment('ADMOB_TEST_MODE');

  /// Debug builds and the explicit `ADMOB_TEST_MODE` opt-in use Google's
  /// sample units, so a development device never generates production traffic.
  static bool get isTestMode => kDebugMode || (_forceTestMode && !kReleaseMode);

  /// Device IDs that always receive test ads, comma separated.
  static List<String> get testDeviceIds => _splitIds(
    const String.fromEnvironment('ADMOB_TEST_DEVICE_IDS'),
  );

  static String get bannerAdUnitId => unitIdFor(AdFormat.banner);
  static String get nativeAdUnitId => unitIdFor(AdFormat.native);
  static String get interstitialAdUnitId => unitIdFor(AdFormat.interstitial);
  static String get rewardedAdUnitId => unitIdFor(AdFormat.rewarded);
  static String get appOpenAdUnitId => unitIdFor(AdFormat.appOpen);

  static TargetPlatform get currentPlatform {
    if (Platform.isAndroid) return TargetPlatform.android;
    if (Platform.isIOS) return TargetPlatform.iOS;
    return defaultTargetPlatform;
  }

  /// The single ID for [format] on [platform], or an empty string when the
  /// format is not configured there. Callers must treat an empty ID as
  /// "do not request this ad".
  static String unitIdFor(
    AdFormat format, {
    TargetPlatform? platform,
    bool? testMode,
  }) {
    final target = platform ?? currentPlatform;
    final ids = (testMode ?? isTestMode)
        ? testIdsFor(target)
        : _productionIdsFor(target);
    return ids[format] ?? '';
  }

  /// Every unit ID for [platform] in the current build type.
  static Map<AdFormat, String> unitIdsFor(TargetPlatform platform) =>
      isTestMode ? testIdsFor(platform) : _productionIdsFor(platform);

  static Map<AdFormat, String> _productionIdsFor(TargetPlatform platform) {
    return switch (platform) {
      TargetPlatform.android => _merge(
        _androidOverrides,
        const {
          AdFormat.banner: AdMobIds.banner,
          AdFormat.native: AdMobIds.native,
          AdFormat.interstitial: AdMobIds.interstitial,
          AdFormat.rewarded: AdMobIds.rewarded,
          AdFormat.appOpen: AdMobIds.appOpen,
        },
      ),
      // The project has no published iOS units yet, so only explicit overrides
      // can enable iOS production ads. An empty ID disables the format rather
      // than requesting one.
      TargetPlatform.iOS => _merge(_iosOverrides, const {}),
      _ => const {},
    };
  }

  /// Google's published sample units for [platform].
  static Map<AdFormat, String> testIdsFor(TargetPlatform platform) {
    final raw = switch (platform) {
      TargetPlatform.android => AdMobIds.testAndroid,
      TargetPlatform.iOS => AdMobIds.testIos,
      _ => const <String, String>{},
    };
    return {
      for (final entry in raw.entries)
        AdFormat.values.byName(entry.key): entry.value,
    };
  }

  static const Map<AdFormat, String> _androidOverrides = {
    AdFormat.banner: _androidBannerId,
    AdFormat.native: _androidNativeId,
    AdFormat.interstitial: _androidInterstitialId,
    AdFormat.rewarded: _androidRewardedId,
    AdFormat.appOpen: _androidAppOpenId,
  };

  static const Map<AdFormat, String> _iosOverrides = {
    AdFormat.banner: _iosBannerId,
    AdFormat.native: _iosNativeId,
    AdFormat.interstitial: _iosInterstitialId,
    AdFormat.rewarded: _iosRewardedId,
    AdFormat.appOpen: _iosAppOpenId,
  };

  /// `--dart-define` overrides win per format; otherwise the default is used.
  static Map<AdFormat, String> _merge(
    Map<AdFormat, String> overrides,
    Map<AdFormat, String> defaults,
  ) {
    final formats = {...defaults.keys, ...overrides.keys};
    return {
      for (final format in formats)
        if (_pick(overrides, defaults, format) case final id?) format: id,
    };
  }

  static String? _pick(
    Map<AdFormat, String> overrides,
    Map<AdFormat, String> defaults,
    AdFormat format,
  ) {
    final override = overrides[format];
    if (override != null && override.isNotEmpty) return override;
    final fallback = defaults[format];
    return fallback == null || fallback.isEmpty ? null : fallback;
  }

  static List<String> _splitIds(String raw) {
    return raw
        .split(',')
        .map((id) => id.trim())
        .where((id) => id.isNotEmpty)
        .toList(growable: false);
  }
}