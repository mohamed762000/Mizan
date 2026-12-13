import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// AdMob banners (ADR 0008).
///
/// Every build uses the real ad units, by the owner's choice. Never tap an
/// ad in the app while testing: AdMob can suspend the account for it.
abstract final class Ads {
  static const _androidBanner = 'ca-app-pub-4471463654588927/7247885180';
  static const _iosBanner = 'ca-app-pub-4471463654588927/5410003991';

  /// True once consent is settled and the SDK may request ads.
  static final ValueNotifier<bool> ready = ValueNotifier(false);

  /// Whether this build shows ads at all.
  static bool get supported {
    if (kIsWeb || Platform.environment.containsKey('FLUTTER_TEST')) return false;
    return Platform.isAndroid || Platform.isIOS;
  }

  static String get bannerUnitId =>
      Platform.isIOS ? _iosBanner : _androidBanner;

  static bool _started = false;

  /// Asks for consent where the law requires it (Google's own form), then
  /// starts the SDK. Safe to call more than once.
  static Future<void> start() async {
    if (!supported || _started) return;
    _started = true;
    final gathered = Completer<void>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () => ConsentForm.loadAndShowConsentFormIfRequired((_) => gathered.complete()),
      (_) => gathered.complete(),
    );
    await gathered.future;
    if (!await ConsentInformation.instance.canRequestAds()) return;
    await MobileAds.instance.initialize();
    ready.value = true;
  }

  /// Whether Settings must offer a way to change the ad privacy choices.
  static Future<bool> privacyOptionsRequired() async {
    if (!supported) return false;
    return await ConsentInformation.instance.getPrivacyOptionsRequirementStatus() ==
        PrivacyOptionsRequirementStatus.required;
  }

  static void showPrivacyOptions() => ConsentForm.showPrivacyOptionsForm((_) {});
}
