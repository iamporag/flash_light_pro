enum FullScreenAdOutcome { dismissed, failedToShow, unavailable }

/// Presentation boundary for interstitial and app-open ads. Tests use a fake
/// implementation so frequency, lifecycle, and suppression rules can be
/// verified without the platform channel.
abstract class FullScreenAdPresenter {
  bool get interstitialReady;

  bool get appOpenReady;

  Future<bool> loadInterstitial(String unitId);

  Future<bool> loadAppOpen(String unitId);

  Future<FullScreenAdOutcome> showInterstitial({void Function()? onPresented});

  Future<FullScreenAdOutcome> showAppOpen({void Function()? onPresented});

  /// Drops any loaded fullscreen ads without making the presenter unusable.
  void clearAds();

  void dispose();
}