import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'package:flash_light_pro/controller/monetization_controller.dart';
import 'package:flash_light_pro/data/model/ad_models.dart';
import 'package:flash_light_pro/theme/app_colors.dart';
import 'package:flash_light_pro/utils/ad_diagnostics.dart';
import 'package:flash_light_pro/utils/localization.dart';
import 'package:flash_light_pro/view/base/monetization_scope.dart';

/// A single reusable AdMob banner slot.
///
/// It loads after the first frame, retries with a growing delay after a
/// failure, and renders nothing when monetization is absent or the placement is
/// currently suppressed. A loaded banner is kept while suppression is
/// transient (for example while the torch is on) so toggling never re-requests
/// an ad.
class BannerADD extends StatefulWidget {
  const BannerADD({
    super.key,
    required this.placement,
    this.adaptive = false,
    this.builder,
  });

  final AdPlacement placement;

  /// Anchor the banner to the available width instead of using 320x50.
  final bool adaptive;

  /// Wraps the loaded banner. It is not called while the slot is empty, so the
  /// surrounding padding never reserves space for an absent ad.
  final Widget Function(BuildContext context, Widget ad)? builder;

  @override
  State<BannerADD> createState() => _BannerADDState();
}

class _BannerADDState extends State<BannerADD> {
  MonetizationController? _controller;
  BannerAd? _ad;
  Timer? _retryTimer;
  bool _loading = false;
  bool _failed = false;
  bool _suppressed = false;
  int _failedAttempts = 0;
  double _lastWidth = 0;

  static const Duration _retryDelay = Duration(seconds: 30);
  static const Duration _maxRetryDelay = Duration(minutes: 5);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final controller = MonetizationScope.maybeOf(context);
    if (!identical(controller, _controller)) {
      _controller?.removeListener(_onControllerChanged);
      _controller = controller;
      controller?.addListener(_onControllerChanged);
    }
    _sync();
  }

  @override
  void dispose() {
    _controller?.removeListener(_onControllerChanged);
    _retryTimer?.cancel();
    _disposeAd();
    super.dispose();
  }

  void _onControllerChanged() {
    if (!mounted) return;
    _sync();
  }

  void _sync() {
    final controller = _controller;
    final wasSuppressed = _suppressed;

    if (controller == null) {
      _suppressed = false;
      _reset();
      return;
    }

    final eligibility = controller.placementEligibility(widget.placement);
    if (eligibility.isAllowed) {
      _suppressed = false;
      if (_failed) {
        _scheduleRetry();
      } else {
        _requestLoad(_lastWidth);
      }
    } else if (_isTransient(eligibility.reason)) {
      _suppressed = true;
      _retryTimer?.cancel();
      _retryTimer = null;
    } else {
      _suppressed = false;
      _reset();
    }

    // A banner can become visible without any other widget rebuilding (for
    // example when the SDK finishes starting). Rebuild so the layout pass runs
    // and the request can be scheduled with a real width.
    if (wasSuppressed != _suppressed && mounted) setState(() {});
  }

  /// Reasons that clear on their own without a configuration change.
  bool _isTransient(AdBlockReason? reason) {
    switch (reason) {
      case AdBlockReason.lightActive:
      case AdBlockReason.essentialInitialization:
      case AdBlockReason.appNotResumed:
      case AdBlockReason.fullscreenAdVisible:
      case AdBlockReason.purchaseFlowActive:
      case AdBlockReason.updateCheckInProgress:
      case AdBlockReason.mandatoryUpdateActive:
      case AdBlockReason.updateFlowActive:
      case AdBlockReason.frequencyCooldown:
      case AdBlockReason.adNotReady:
        return true;
      case AdBlockReason.adsNotConfigured:
      case AdBlockReason.consentNotObtained:
      case AdBlockReason.adFreeEntitlement:
      case AdBlockReason.fullscreenFormatCooldown:
      case AdBlockReason.dailyLimitReached:
      case AdBlockReason.noPendingTrigger:
      case null:
        return false;
    }
  }

  void _reset() {
    final hadAd = _ad != null || _loading;
    _retryTimer?.cancel();
    _retryTimer = null;
    _disposeAd();
    _loading = false;
    _failed = false;
    _failedAttempts = 0;
    _lastWidth = 0;
    if (hadAd && mounted) setState(() {});
  }

  void _requestLoad(double width) {
    if (!mounted || _suppressed || _ad != null || _loading || _failed) return;
    if (widget.adaptive) {
      if (width <= 0) return;
      _lastWidth = width;
    }
    _loading = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _ad != null) return;
      _load(width);
    });
  }

  Future<void> _load(double width) async {
    final controller = _controller;
    final unitId = controller?.bannerUnitId;
    if (controller == null || unitId == null) {
      _loading = false;
      return;
    }

    final eligibility = controller.placementEligibility(widget.placement);
    if (!eligibility.isAllowed && !_isTransient(eligibility.reason)) {
      _loading = false;
      _suppressed = true;
      return;
    }

    AdSize size;
    if (widget.adaptive) {
      try {
        size =
            await AdSize.getLargeAnchoredAdaptiveBannerAdSize(width.round()) ??
            AdSize.banner;
      } catch (_) {
        size = AdSize.banner;
      }
      if (!mounted || _ad != null) {
        _loading = false;
        return;
      }
    } else {
      size = AdSize.banner;
    }

    AdDiagnostics.log('banner request started', widget.placement.name);
    final ad = BannerAd(
      size: size,
      adUnitId: unitId,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (loaded) {
          if (!mounted) {
            loaded.dispose();
            return;
          }
          final current = controller.placementEligibility(widget.placement);
          if (!current.isAllowed && !_isTransient(current.reason)) {
            loaded.dispose();
            _loading = false;
            _failed = false;
            _suppressed = true;
            return;
          }
          _failedAttempts = 0;
          AdDiagnostics.log('banner loaded', widget.placement.name);
          setState(() {
            _ad = loaded as BannerAd;
            _loading = false;
          });
        },
        onAdFailedToLoad: (failedAd, error) {
          failedAd.dispose();
          AdDiagnostics.log(
            'banner load failed',
            '${widget.placement.name}: '
                '${error.code} ${error.domain} ${error.message}',
          );
          if (!mounted) return;
          setState(() {
            _loading = false;
            _failed = true;
          });
          _scheduleRetry();
        },
      ),
    );
    ad.load();
  }

  void _scheduleRetry() {
    if (!mounted || _retryTimer != null) return;
    _failedAttempts++;
    final multiplier = _failedAttempts.clamp(1, 10);
    final delay = _retryDelay * multiplier;
    final capped = delay > _maxRetryDelay ? _maxRetryDelay : delay;
    _retryTimer = Timer(capped, () {
      _retryTimer = null;
      if (!mounted) return;
      setState(() => _failed = false);
      _requestLoad(_lastWidth);
    });
  }

  void _disposeAd() {
    _ad?.dispose();
    _ad = null;
  }

  @override
  Widget build(BuildContext context) {
    if (_controller == null || _suppressed) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        if (widget.adaptive) {
          if (!_failed && constraints.maxWidth > 24) {
            _requestLoad(constraints.maxWidth - 24);
          }
        } else {
          _requestLoad(0);
        }

        final ad = _ad;
        if (ad == null) return const SizedBox.shrink();

        final content = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              context.l10n.adLabel,
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 4),
            if (widget.adaptive)
              FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: ad.size.width.toDouble(),
                  height: ad.size.height.toDouble(),
                  child: AdWidget(ad: ad),
                ),
              )
            else
              SizedBox(
                width: ad.size.width.toDouble(),
                height: ad.size.height.toDouble(),
                child: AdWidget(ad: ad),
              ),
          ],
        );

        return widget.builder?.call(context, content) ?? content;
      },
    );
  }
}