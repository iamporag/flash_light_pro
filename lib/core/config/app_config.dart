/// Single entry point for immutable application configuration.
///
/// UI strings are deliberately absent: `assets/language/en.json` and
/// `assets/language/bn.json` are the only translation sources, and
/// `AppLocalizations` accessors are the only way screens read text.
library;

export 'package:flash_light_pro/core/config/admob/admob_config.dart';
export 'package:flash_light_pro/core/config/admob/admob_ids.dart';
export 'package:flash_light_pro/core/config/admob/admob_policy.dart';
export 'package:flash_light_pro/core/config/app_info.dart';
export 'package:flash_light_pro/core/config/feature_config.dart';
export 'package:flash_light_pro/core/config/purchase_config.dart';
export 'package:flash_light_pro/theme/app_colors.dart';