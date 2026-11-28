/// Boundary around SDK initialization so the monetization controller can be
/// tested, and started, without touching the Google Mobile Ads platform
/// channel directly.
abstract class AdInitializer {
  bool get isInitialized;

  Future<bool> initialize();
}