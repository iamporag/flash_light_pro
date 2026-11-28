import 'package:flash_light_pro/controller/monetization/ad_eligibility_manager.dart';
import 'package:flash_light_pro/controller/monetization/ad_free_entitlement_service.dart';
import 'package:flash_light_pro/controller/monetization/consent_manager.dart';
import 'package:flash_light_pro/data/repository/consent_gateway.dart';
import 'package:flash_light_pro/core/config/admob/admob_config.dart';
import 'package:flash_light_pro/core/config/admob/admob_ids.dart';
import 'package:flash_light_pro/core/config/admob/debug_ad_override.dart';
import 'package:flash_light_pro/data/model/ad_models.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

class _Harness {
  _Harness({
    AdConfig? config,
    MutableAdContext? context,
    FakeConsentGateway? consentGateway,
    FakeAdFreeStore? adFreeStore,
    FakeBillingGateway? billing,
    FakeAdFrequencyStore? frequencyStore,
    DateTime Function()? clock,
    this.forceAdsInDebug = false,
  }) : context = context ?? MutableAdContext(),
       consentGateway = consentGateway ?? FakeConsentGateway(),
       adFreeStore = adFreeStore ?? FakeAdFreeStore(),
       billing = billing ?? FakeBillingGateway(),
       frequencyStore = frequencyStore ?? FakeAdFrequencyStore(),
       clock = clock ?? (() => DateTime(2026, 1, 1, 12)),
       config = config ?? AdConfig.test();

  final AdConfig config;
  final MutableAdContext context;
  final FakeConsentGateway consentGateway;
  final FakeAdFreeStore adFreeStore;
  final FakeBillingGateway billing;
  final FakeAdFrequencyStore frequencyStore;
  final DateTime Function() clock;
  final bool forceAdsInDebug;

  late final ConsentManager consent;
  late final AdFreeEntitlementService entitlement;
  late final AdEligibilityManager eligibility;

  Future<void> setUp() async {
    consent = ConsentManager(gateway: consentGateway);
    await consent.initialize();

    entitlement = AdFreeEntitlementService(
      store: adFreeStore,
      gateway: billing,
    );
    await entitlement.initialize(reconcileSilently: false);

    eligibility = AdEligibilityManager(
      config: config,
      contextProvider: context.call,
      entitlement: entitlement,
      consent: consent,
      frequencyStore: frequencyStore,
      clock: clock,
      forceAdsInDebug: forceAdsInDebug,
    );
    await eligibility.loadPersistedState();
  }

  Future<void> reachTrigger() async {
    await eligibility.clickFrequency.register(AdActionId.openSettings);
    await eligibility.clickFrequency.register(AdActionId.openLicenses);
    await eligibility.clickFrequency.register(AdActionId.closeLicenses);
  }
}

AdEligibility check(
  AdEligibilityManager manager,
  AdPlacement placement, {
  bool ready = false,
}) {
  return manager.check(placement, ready: ready);
}

void main() {
  group('configuration and consent', () {
    test('missing ad unit ids block every placement', () async {
      final harness = _Harness(
        config: const AdConfig(
          testMode: false,
          androidUnitIds: {},
          iosUnitIds: {},
        ),
      );
      await harness.setUp();

      expect(
        check(harness.eligibility, AdPlacement.settingsNative).reason,
        AdBlockReason.adsNotConfigured,
      );
    });

    test('no ad is allowed before consent', () async {
      final harness = _Harness(
        consentGateway: FakeConsentGateway(
          info: const ConsentInfo(
            canRequestAds: false,
            formAvailable: false,
            privacyOptionsRequired: false,
          ),
        ),
      );
      await harness.setUp();

      expect(
        check(harness.eligibility, AdPlacement.settingsNative).reason,
        AdBlockReason.consentNotObtained,
      );
    });

    test('consent errors leave ads blocked', () async {
      final gateway = FakeConsentGateway()..throwOnRequest = true;
      final consent = ConsentManager(gateway: gateway);
      await consent.initialize();

      final harness = _Harness(consentGateway: gateway);
      await harness.setUp();

      expect(consent.canRequestAds, isFalse);
      expect(consent.phase, ConsentPhase.failed);
      expect(
        check(harness.eligibility, AdPlacement.settingsNative).reason,
        AdBlockReason.consentNotObtained,
      );
    });

    test('a release build always respects the owned entitlement', () async {
      final store = FakeAdFreeStore(owned: true);
      final harness = _Harness(adFreeStore: store, forceAdsInDebug: false);
      await harness.setUp();

      expect(harness.entitlement.isAdFree, isTrue);
      expect(store.owned, isTrue);
      expect(store.saves, 0);
      expect(harness.eligibility.debugAdsOverride, isFalse);
      expect(harness.eligibility.adFreeBlocksAds, isTrue);
      expect(
        check(harness.eligibility, AdPlacement.settingsNative).reason,
        AdBlockReason.adFreeEntitlement,
      );
    });
  });

  group('debug ads override', () {
    test(
      'a debug build can request test ads despite the entitlement',
      () async {
        final store = FakeAdFreeStore(owned: true);
        final harness = _Harness(adFreeStore: store, forceAdsInDebug: true);
        await harness.setUp();

        // The purchase is still owned; only the ad veto is bypassed.
        expect(harness.entitlement.isAdFree, isTrue);
        expect(store.owned, isTrue);
        expect(store.saves, 0);
        expect(harness.eligibility.debugAdsOverride, isTrue);
        expect(harness.eligibility.adFreeBlocksAds, isFalse);
        expect(
          harness.config.unitIdFor(
            AdFormat.banner,
            platform: TargetPlatform.android,
          ),
          AdMobIds.testAndroid['banner'],
        );
        expect(
          check(harness.eligibility, AdPlacement.settingsNative).isAllowed,
          isTrue,
        );
        expect(
          check(harness.eligibility, AdPlacement.torchBanner).isAllowed,
          isTrue,
        );
      },
    );

    test('the override never relaxes consent', () async {
      final harness = _Harness(
        adFreeStore: FakeAdFreeStore(owned: true),
        forceAdsInDebug: true,
        consentGateway: FakeConsentGateway(
          info: const ConsentInfo(
            canRequestAds: false,
            formAvailable: false,
            privacyOptionsRequired: false,
          ),
        ),
      );
      await harness.setUp();

      expect(
        check(harness.eligibility, AdPlacement.settingsNative).reason,
        AdBlockReason.consentNotObtained,
      );
    });

    test('the override keeps app-state and frequency vetoes', () async {
      final harness = _Harness(
        adFreeStore: FakeAdFreeStore(owned: true),
        forceAdsInDebug: true,
      );
      await harness.setUp();

      harness.context.lightActive = true;
      expect(
        check(harness.eligibility, AdPlacement.settingsNative).reason,
        AdBlockReason.lightActive,
      );

      harness.context.lightActive = false;
      harness.context.purchaseFlowActive = true;
      expect(
        check(harness.eligibility, AdPlacement.appOpen, ready: true).reason,
        AdBlockReason.purchaseFlowActive,
      );

      harness.context.purchaseFlowActive = false;
      await harness.eligibility.recordImpression(AdPlacement.appOpen);
      expect(
        check(harness.eligibility, AdPlacement.appOpen, ready: true).reason,
        AdBlockReason.frequencyCooldown,
      );
    });

    test('the override emits the explicit marker in diagnostics', () async {
      final logs = <String>[];
      final originalDebugPrint = debugPrint;
      debugPrint = (String? message, {int? wrapWidth}) {
        if (message != null) logs.add(message);
      };
      addTearDown(() => debugPrint = originalDebugPrint);

      final harness = _Harness(
        adFreeStore: FakeAdFreeStore(owned: true),
        forceAdsInDebug: true,
      );
      await harness.setUp();
      check(harness.eligibility, AdPlacement.settingsNative);

      expect(debugAdsOverrideLog, 'DEBUG ADS OVERRIDE ACTIVE');
      expect(
        logs.where((line) => line.contains('DEBUG ADS OVERRIDE ACTIVE')),
        isNotEmpty,
      );
    });

    test('no build can activate the override without both conditions', () {
      expect(
        canActivateDebugAdsOverride(flagEnabled: true, isDebugBuild: false),
        isFalse,
      );
      expect(
        canActivateDebugAdsOverride(flagEnabled: false, isDebugBuild: true),
        isFalse,
      );
      expect(
        canActivateDebugAdsOverride(flagEnabled: false, isDebugBuild: false),
        isFalse,
      );
      expect(
        canActivateDebugAdsOverride(flagEnabled: true, isDebugBuild: true),
        isTrue,
      );
    });
  });

  group('app state', () {
    late _Harness harness;

    setUp(() async {
      harness = _Harness();
      await harness.setUp();
    });

    test('the default state allows a settings native ad', () {
      expect(
        check(harness.eligibility, AdPlacement.settingsNative).isAllowed,
        isTrue,
      );
    });

    test('an active light blocks every format', () async {
      harness.context.lightActive = true;

      for (final placement in AdPlacement.values) {
        expect(
          check(harness.eligibility, placement).reason,
          AdBlockReason.lightActive,
          reason: '$placement',
        );
      }
    });

    test('mandatory updates outrank every other ad request', () async {
      harness.context.mandatoryUpdateActive = true;

      expect(
        check(harness.eligibility, AdPlacement.appOpen, ready: true).reason,
        AdBlockReason.mandatoryUpdateActive,
      );
      expect(
        check(
          harness.eligibility,
          AdPlacement.interstitialAction,
          ready: true,
        ).reason,
        AdBlockReason.mandatoryUpdateActive,
      );
    });

    test('an update check, update flow, or init blocks ads', () async {
      harness.context.updateCheckInProgress = true;
      expect(
        check(harness.eligibility, AdPlacement.settingsNative).reason,
        AdBlockReason.updateCheckInProgress,
      );

      harness.context.updateCheckInProgress = false;
      harness.context.updateFlowActive = true;
      expect(
        check(harness.eligibility, AdPlacement.settingsNative).reason,
        AdBlockReason.updateFlowActive,
      );

      harness.context.updateFlowActive = false;
      harness.context.essentialInitialization = true;
      expect(
        check(harness.eligibility, AdPlacement.settingsNative).reason,
        AdBlockReason.essentialInitialization,
      );
    });

    test('a backgrounded or covered app blocks ads', () async {
      harness.context.appResumed = false;
      expect(
        check(harness.eligibility, AdPlacement.settingsNative).reason,
        AdBlockReason.appNotResumed,
      );

      harness.context.appResumed = true;
      harness.context.fullscreenAdVisible = true;
      expect(
        check(harness.eligibility, AdPlacement.settingsNative).reason,
        AdBlockReason.fullscreenAdVisible,
      );
    });

    test('a fullscreen placement must be confirmed ready', () async {
      await harness.reachTrigger();

      expect(
        check(harness.eligibility, AdPlacement.interstitialAction).reason,
        AdBlockReason.adNotReady,
      );
      expect(
        check(
          harness.eligibility,
          AdPlacement.interstitialAction,
          ready: true,
        ).isAllowed,
        isTrue,
      );
    });
  });

  group('frequency', () {
    test('an interstitial impression starts the two minute cooldown', () async {
      var now = DateTime(2026, 1, 1, 12);
      final harness = _Harness(clock: () => now);
      await harness.setUp();
      await harness.reachTrigger();

      await harness.eligibility.recordImpression(
        AdPlacement.interstitialAction,
      );

      now = now.add(const Duration(minutes: 1, seconds: 59));
      await harness.reachTrigger();
      expect(
        check(
          harness.eligibility,
          AdPlacement.interstitialAction,
          ready: true,
        ).reason,
        AdBlockReason.frequencyCooldown,
      );

      now = now.add(const Duration(seconds: 1));
      expect(
        check(
          harness.eligibility,
          AdPlacement.interstitialAction,
          ready: true,
        ).isAllowed,
        isTrue,
      );
    });

    test('five interstitials in one day block the sixth', () async {
      var now = DateTime(2026, 1, 1, 12);
      final store = FakeAdFrequencyStore();
      final harness = _Harness(clock: () => now, frequencyStore: store);
      await harness.setUp();

      for (var i = 0; i < 5; i++) {
        await harness.reachTrigger();
        await harness.eligibility.recordImpression(
          AdPlacement.interstitialAction,
        );
        now = now.add(const Duration(minutes: 3));
      }

      await harness.reachTrigger();
      expect(
        check(
          harness.eligibility,
          AdPlacement.interstitialAction,
          ready: true,
        ).reason,
        AdBlockReason.dailyLimitReached,
      );
      expect(harness.eligibility.frequencyState.interstitialCount, 5);
      expect(store.state.interstitialCount, 5);
    });

    test('app-open is allowed on the first eligible session', () async {
      final harness = _Harness(context: MutableAdContext(firstSession: true));
      await harness.setUp();

      expect(
        check(harness.eligibility, AdPlacement.appOpen, ready: true).isAllowed,
        isTrue,
      );
    });

    test('app-open respects the four hour cooldown', () async {
      var now = DateTime(2026, 1, 1, 12);
      final harness = _Harness(clock: () => now);
      await harness.setUp();

      await harness.eligibility.recordImpression(AdPlacement.appOpen);

      now = now.add(const Duration(hours: 3));
      expect(
        check(harness.eligibility, AdPlacement.appOpen, ready: true).reason,
        AdBlockReason.frequencyCooldown,
      );

      now = now.add(const Duration(hours: 1));
      expect(
        check(harness.eligibility, AdPlacement.appOpen, ready: true).isAllowed,
        isTrue,
      );
    });

    test(
      'a second fullscreen format waits for the separation window',
      () async {
        var now = DateTime(2026, 1, 1, 12);
        final harness = _Harness(clock: () => now);
        await harness.setUp();
        await harness.reachTrigger();

        await harness.eligibility.recordImpression(
          AdPlacement.interstitialAction,
        );

        now = now.add(const Duration(seconds: 29));
        expect(
          check(harness.eligibility, AdPlacement.appOpen, ready: true).reason,
          AdBlockReason.fullscreenFormatCooldown,
        );
      },
    );

    test('a purchase flow blocks fullscreen ads', () async {
      final harness = _Harness();
      await harness.setUp();
      harness.context.purchaseFlowActive = true;

      expect(
        check(harness.eligibility, AdPlacement.appOpen, ready: true).reason,
        AdBlockReason.purchaseFlowActive,
      );
      expect(
        check(harness.eligibility, AdPlacement.torchBanner).reason,
        AdBlockReason.purchaseFlowActive,
      );
    });

    test('persisted frequency data is enforced after a restart', () async {
      final now = DateTime(2026, 1, 1, 12);
      final store = FakeAdFrequencyStore();
      final first = _Harness(clock: () => now, frequencyStore: store);
      await first.setUp();
      await first.eligibility.recordImpression(AdPlacement.appOpen);

      final restarted = _Harness(clock: () => now, frequencyStore: store);
      await restarted.setUp();

      expect(
        check(restarted.eligibility, AdPlacement.appOpen, ready: true).reason,
        AdBlockReason.frequencyCooldown,
      );
    });
  });
}
