import 'package:flutter/foundation.dart';

/// Debug-only switch that keeps a development device ad-supported while its
/// Google account still owns the lifetime Remove Ads purchase.
///
/// Enable it with `flutter run --dart-define=DEBUG_FORCE_ADS=true`. Only the
/// entitlement veto in `AdEligibilityManager` is skipped: consent, app state,
/// placement, and frequency rules still apply, and billing state is never
/// read, written, or cleared. The `kDebugMode` gate makes the flag inert in
/// profile and release builds, which keep honouring the real entitlement.
const bool debugForceAdsEnabled =
    bool.fromEnvironment('DEBUG_FORCE_ADS') && kDebugMode;

/// Stable uppercase marker so every override event is easy to find in logs.
const String debugAdsOverrideLog = 'DEBUG ADS OVERRIDE ACTIVE';

/// Both inputs stay explicit so the release guarantee is directly testable:
/// no release or profile build can activate the override, even if the flag
/// were somehow set.
bool canActivateDebugAdsOverride({
  required bool flagEnabled,
  required bool isDebugBuild,
}) => isDebugBuild && flagEnabled;
