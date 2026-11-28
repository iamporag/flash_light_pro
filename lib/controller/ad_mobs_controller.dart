import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'package:flash_light_pro/data/api/ad_mob_service.dart';
import 'package:flash_light_pro/data/repository/fullscreen_ad_presenter.dart';
import 'package:flash_light_pro/helper/ad_helper.dart';
import 'package:flash_light_pro/utils/ad_diagnostics.dart';

/// GetX owner of the Google Mobile Ads SDK.
///
/// It initializes the SDK once, holds the loaded Interstitial and App Open ads,
/// and presents them on demand. Whether an ad is allowed at all is decided by
/// the monetization policy layer above it, so this controller never requests an
/// ad on its own initiative.
class AdMobsController extends GetxController
    implements AdInitializer, FullScreenAdPresenter {
  InterstitialAd? _interstitialAd;
  AppOpenAd? _appOpenAd;

  bool _initialized = false;
  bool _loadingInterstitial = false;
  bool _loadingAppOpen = false;
  bool _closed = false;
  Future<bool>? _initializing;

  static const Duration _loadTimeout = Duration(seconds: 15);
  static const Duration _showTimeout = Duration(minutes: 3);

  String get bannerAdUnitId => AdHelper.bannerAdUnitId;
  String get interstitialAdUnitId => AdHelper.interstitialAdUnitId;
  String get appOpenAdUnitId => AdHelper.appOpenAdUnitId;

  bool get isInterstitialAdAvailable => _interstitialAd != null;
  bool get isAppOpenAdAvailable => _appOpenAd != null;

  @override
  bool get isInitialized => _initialized;

  @override
  bool get interstitialReady => _interstitialAd != null;

  @override
  bool get appOpenReady => _appOpenAd != null;

  /// Starts the SDK. Concurrent callers share one attempt, and a failure can be
  /// retried by calling again.
  @override
  Future<bool> initialize() {
    if (_initialized) return Future<bool>.value(true);
    return _initializing ??= _initialize();
  }

  Future<bool> _initialize() async {
    if (_closed) return false;
    AdDiagnostics.log(
      'ad SDK initializing',
      'testMode=${AdHelper.isTestMode}, '
          'testDevices=${AdHelper.testDeviceIds.length}',
    );
    try {
      final testDeviceIds = AdHelper.testDeviceIds;
      if (testDeviceIds.isNotEmpty) {
        await MobileAds.instance.updateRequestConfiguration(
          RequestConfiguration(testDeviceIds: testDeviceIds),
        );
      }
      await MobileAds.instance.initialize();
      _initialized = true;
      AdDiagnostics.log('ad SDK initialized');
      return true;
    } catch (error) {
      // Advertising is optional: a failed SDK start must never affect the
      // flashlight or the update flow.
      AdDiagnostics.log('ad SDK initialization failed', error);
      _initialized = false;
      return false;
    } finally {
      _initializing = null;
    }
  }

  // Sample-style, ID-free entry points for the current platform.

  Future<bool> loadInterstitialAd() =>
      loadInterstitial(AdHelper.interstitialAdUnitId);

  Future<FullScreenAdOutcome> showInterstitialAd({VoidCallback? onComplete}) =>
      showInterstitial(onPresented: onComplete);

  Future<bool> loadAppOpenAd() => loadAppOpen(AdHelper.appOpenAdUnitId);

  Future<FullScreenAdOutcome> showAppOpenAdIfAvailable() => showAppOpen();

  @override
  Future<bool> loadInterstitial(String unitId) async {
    if (_closed || unitId.isEmpty) return false;
    if (_interstitialAd != null) return true;
    if (_loadingInterstitial) {
      AdDiagnostics.log('interstitial load already in flight');
      return false;
    }

    _loadingInterstitial = true;
    AdDiagnostics.log('interstitial load started');
    final completer = Completer<InterstitialAd?>();
    void complete(InterstitialAd? ad) {
      if (!completer.isCompleted) completer.complete(ad);
    }

    try {
      await InterstitialAd.load(
        adUnitId: unitId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: complete,
          onAdFailedToLoad: (error) {
            AdDiagnostics.log(
              'interstitial load failed',
              '${error.code} ${error.domain} ${error.message}',
            );
            complete(null);
          },
        ),
      );
    } catch (error) {
      AdDiagnostics.log('interstitial load threw', error);
      complete(null);
    }

    final ad = await completer.future.timeout(
      _loadTimeout,
      onTimeout: () {
        AdDiagnostics.log('interstitial load timed out');
        return null;
      },
    );
    _loadingInterstitial = false;
    if (_closed) {
      ad?.dispose();
      return false;
    }
    if (ad != null) {
      _interstitialAd = ad;
      AdDiagnostics.log('interstitial loaded');
      return true;
    }
    return false;
  }

  @override
  Future<bool> loadAppOpen(String unitId) async {
    if (_closed || unitId.isEmpty) return false;
    if (_appOpenAd != null) return true;
    if (_loadingAppOpen) {
      AdDiagnostics.log('app open load already in flight');
      return false;
    }

    _loadingAppOpen = true;
    AdDiagnostics.log('app open load started');
    final completer = Completer<AppOpenAd?>();
    void complete(AppOpenAd? ad) {
      if (!completer.isCompleted) completer.complete(ad);
    }

    try {
      await AppOpenAd.load(
        adUnitId: unitId,
        request: const AdRequest(),
        adLoadCallback: AppOpenAdLoadCallback(
          onAdLoaded: complete,
          onAdFailedToLoad: (error) {
            AdDiagnostics.log(
              'app open load failed',
              '${error.code} ${error.domain} ${error.message}',
            );
            complete(null);
          },
        ),
      );
    } catch (error) {
      AdDiagnostics.log('app open load threw', error);
      complete(null);
    }

    final ad = await completer.future.timeout(
      _loadTimeout,
      onTimeout: () {
        AdDiagnostics.log('app open load timed out');
        return null;
      },
    );
    _loadingAppOpen = false;
    if (_closed) {
      ad?.dispose();
      return false;
    }
    if (ad != null) {
      _appOpenAd = ad;
      AdDiagnostics.log('app open loaded');
      return true;
    }
    return false;
  }

  @override
  Future<FullScreenAdOutcome> showInterstitial({
    void Function()? onPresented,
  }) async {
    final ad = _interstitialAd;
    if (ad == null) {
      AdDiagnostics.log('interstitial show skipped', 'no loaded ad');
      return FullScreenAdOutcome.unavailable;
    }
    _interstitialAd = null;

    var presented = false;
    final completer = Completer<FullScreenAdOutcome>();
    ad.fullScreenContentCallback = FullScreenContentCallback<InterstitialAd>(
      onAdShowedFullScreenContent: (_) {
        presented = true;
        AdDiagnostics.log('interstitial shown');
        onPresented?.call();
      },
      onAdImpression: (_) => AdDiagnostics.log('interstitial impression'),
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        AdDiagnostics.log('interstitial dismissed');
        if (!completer.isCompleted) {
          completer.complete(FullScreenAdOutcome.dismissed);
        }
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        AdDiagnostics.log(
          'interstitial show failed',
          '${error.code} ${error.message}',
        );
        if (!completer.isCompleted) {
          completer.complete(FullScreenAdOutcome.failedToShow);
        }
      },
    );

    try {
      await ad.show();
    } catch (error) {
      ad.dispose();
      AdDiagnostics.log('interstitial show threw', error);
      return FullScreenAdOutcome.failedToShow;
    }

    return completer.future.timeout(
      _showTimeout,
      onTimeout: () {
        AdDiagnostics.log('interstitial show timed out');
        return presented
            ? FullScreenAdOutcome.dismissed
            : FullScreenAdOutcome.failedToShow;
      },
    );
  }

  @override
  Future<FullScreenAdOutcome> showAppOpen({
    void Function()? onPresented,
  }) async {
    final ad = _appOpenAd;
    if (ad == null) {
      AdDiagnostics.log('app open show skipped', 'no loaded ad');
      return FullScreenAdOutcome.unavailable;
    }
    _appOpenAd = null;

    var presented = false;
    final completer = Completer<FullScreenAdOutcome>();
    ad.fullScreenContentCallback = FullScreenContentCallback<AppOpenAd>(
      onAdShowedFullScreenContent: (_) {
        presented = true;
        AdDiagnostics.log('app open shown');
        onPresented?.call();
      },
      onAdImpression: (_) => AdDiagnostics.log('app open impression'),
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        AdDiagnostics.log('app open dismissed');
        if (!completer.isCompleted) {
          completer.complete(FullScreenAdOutcome.dismissed);
        }
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        AdDiagnostics.log(
          'app open show failed',
          '${error.code} ${error.message}',
        );
        if (!completer.isCompleted) {
          completer.complete(FullScreenAdOutcome.failedToShow);
        }
      },
    );

    try {
      await ad.show();
    } catch (error) {
      ad.dispose();
      AdDiagnostics.log('app open show threw', error);
      return FullScreenAdOutcome.failedToShow;
    }

    return completer.future.timeout(
      _showTimeout,
      onTimeout: () {
        AdDiagnostics.log('app open show timed out');
        return presented
            ? FullScreenAdOutcome.dismissed
            : FullScreenAdOutcome.failedToShow;
      },
    );
  }

  @override
  void clearAds() {
    _interstitialAd?.dispose();
    _interstitialAd = null;
    _appOpenAd?.dispose();
    _appOpenAd = null;
    AdDiagnostics.log('fullscreen ads cleared');
  }

  @override
  void dispose() {
    clearAds();
    super.dispose();
  }

  @override
  void onClose() {
    _closed = true;
    clearAds();
    super.onClose();
  }
}