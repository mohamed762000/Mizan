import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// AdMob banners (ADR 0008).
///
/// Real ad units are used only in store builds, which pass
/// `--dart-define=ADS_LIVE=true`; every other build (debug, the
/// android-release-test APK) shows Google's test ads, so tapping one while
/// testing can never count against the account.
abstract final class Ads {
  static const _live = bool.fromEnvironment('ADS_LIVE');

  static const _androidBanner = 'ca-app-pub-4471463654588927/7247885180';
  // The iOS unit was created under the Android app's ID; it goes live only
  // once the app has its own iOS app in AdMob (see ADR 0008).
  static const _iosBanner = 'ca-app-pub-4471463654588927/3141119215';
  static const _iosLiveReady = false;

  static const _androidTestBanner = 'ca-app-pub-3940256099942544/9214589741';
  static const _iosTestBanner = 'ca-app-pub-3940256099942544/2435281174';

  /// True once consent is settled and the SDK may request ads.
  static final ValueNotifier<bool> ready = ValueNotifier(false);

  /// Whether this build shows ads at all.
  static bool get supported {
    if (kIsWeb || Platform.environment.containsKey('FLUTTER_TEST')) return false;
    if (Platform.isAndroid) return true;
    if (Platform.isIOS) return !_live || _iosLiveReady;
    return false;
  }

  static String get bannerUnitId => Platform.isIOS
      ? (_live ? _iosBanner : _iosTestBanner)
      : (_live ? _androidBanner : _androidTestBanner);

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
