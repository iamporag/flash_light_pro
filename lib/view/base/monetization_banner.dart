import 'package:flutter/material.dart';

import 'package:flash_light_pro/data/model/ad_models.dart';
import 'package:flash_light_pro/view/base/banner_add.dart';

/// Banner slot for informational screens only. It renders nothing when
/// monetization is disabled, consent is missing, an ad-free entitlement is
/// active, a light is running, or the update flow is in progress.
class MonetizationBanner extends StatelessWidget {
  const MonetizationBanner({super.key, required this.placement});

  final AdPlacement placement;

  @override
  Widget build(BuildContext context) {
    return BannerADD(
      placement: placement,
      builder: (context, ad) =>
          Padding(padding: const EdgeInsets.only(top: 16), child: ad),
    );
  }
}
