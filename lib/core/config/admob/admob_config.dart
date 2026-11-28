import 'package:flutter/foundation.dart';

import 'package:flash_light_pro/core/config/admob/admob_ids.dart';
import 'package:flash_light_pro/core/config/admob/admob_policy.dart';
import 'package:flash_light_pro/data/model/ad_models.dart';
import 'package:flash_light_pro/helper/ad_helper.dart';

/// Central configuration for every ad format, placement limit, and test mode.
///
/// Unit IDs are resolved by [AdHelper] for each platform. A `--dart-define`
/// override can replace any single format, which keeps the ability to test
/// against a different AdMob account without editing code.
class AdConfig {
  const AdConfig({
    required this.testMode,
    required this.androidUnitIds,
    required this.iosUnitIds,
    this.testDeviceIds = const [],
    this.policy = AdMobPolicy.production,
  });

  factory AdConfig.test({List<String> testDeviceIds = const []}) {
    return AdConfig(
      testMode: true,
      androidUnitIds: {
        for (final entry in AdMobIds.testAndroid.entries)
          AdFormat.values.byName(entry.key): entry.value,
      },
      iosUnitIds: {
        for (final entry in AdMobIds.testIos.entries)
          AdFormat.values.byName(entry.key): entry.value,
      },
      testDeviceIds: testDeviceIds,
    );
  }

  /// Debug and profile builds use Google's sample IDs. Release builds use the
  /// production IDs for each platform unless `--dart-define` supplies others.
  factory AdConfig.fromEnvironment({
    AdMobPolicy policy = AdMobPolicy.production,
  }) {
    final testDeviceIds = AdHelper.testDeviceIds;

    if (AdHelper.isTestMode) {
      return AdConfig.test(
        testDeviceIds: testDeviceIds,
      ).copyWithPolicy(policy);
    }

    return AdConfig(
      testMode: false,
      androidUnitIds: AdHelper.unitIdsFor(TargetPlatform.android),
      iosUnitIds: AdHelper.unitIdsFor(TargetPlatform.iOS),
      testDeviceIds: testDeviceIds,
      policy: policy,
    );
  }

  final bool testMode;
  final Map<AdFormat, String> androidUnitIds;
  final Map<AdFormat, String> iosUnitIds;
  final List<String> testDeviceIds;
  final AdMobPolicy policy;

  Duration get interstitialMinInterval => policy.interstitialMinInterval;
  int get interstitialDailyCap => policy.interstitialDailyCap;
  Duration get appOpenCooldown => policy.appOpenCooldown;
  Duration get fullscreenCrossCooldown => policy.fullscreenCrossCooldown;
  int get interstitialActionInterval => policy.interstitialActionInterval;

  AdConfig copyWithPolicy(AdMobPolicy policy) {
    return AdConfig(
      testMode: testMode,
      androidUnitIds: androidUnitIds,
      iosUnitIds: iosUnitIds,
      testDeviceIds: testDeviceIds,
      policy: policy,
    );
  }

  bool isFormatEnabled(AdFormat format) {
    if (!policy.adsEnabled) return false;
    return switch (format) {
      AdFormat.banner => policy.bannerEnabled,
      AdFormat.native => policy.nativeEnabled,
      AdFormat.interstitial => policy.interstitialEnabled,
      AdFormat.rewarded => policy.rewardedEnabled,
      AdFormat.appOpen => policy.appOpenEnabled,
    };
  }

  String? unitIdFor(AdFormat format, {TargetPlatform? platform}) {
    if (!isFormatEnabled(format)) return null;
    final target = platform ?? defaultTargetPlatform;
    final ids = switch (target) {
      TargetPlatform.android => androidUnitIds,
      TargetPlatform.iOS => iosUnitIds,
      _ => const <AdFormat, String>{},
    };
    final id = ids[format];
    return id == null || id.isEmpty ? null : id;
  }

  bool hasUnitId(AdFormat format) => unitIdFor(format) != null;

  bool get hasAnyUnitId {
    if (!policy.adsEnabled || !policy.hasAnyFormatEnabled) return false;
    return AdFormat.values.any((format) {
      return isFormatEnabled(format) &&
          ((androidUnitIds[format] ?? '').isNotEmpty ||
              (iosUnitIds[format] ?? '').isNotEmpty);
    });
  }
}
