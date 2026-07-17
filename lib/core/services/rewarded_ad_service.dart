import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Google's official test rewarded ad unit — used in debug builds so
/// development never shows (or accidentally rewards from) real ads.
const _testRewardedUnitId = 'ca-app-pub-3940256099942544/5224354917';

/// Loads and shows a rewarded interstitial, preloading the next one after
/// each show/failure so a fresh ad is usually ready by the time the user
/// asks for it.
class RewardedAdService {
  RewardedAd? _ad;
  bool _isLoading = false;

  String get _unitId => kDebugMode
      ? _testRewardedUnitId
      : dotenv.env['ADMOB_REWARDED_UNIT_ID_ANDROID'] ?? _testRewardedUnitId;

  bool get isReady => _ad != null;

  Future<void> preload() async {
    if (_isLoading || _ad != null) return;
    _isLoading = true;
    await RewardedAd.load(
      adUnitId: _unitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _ad = ad;
          _isLoading = false;
        },
        onAdFailedToLoad: (error) {
          _isLoading = false;
          debugPrint('Ödüllü reklam yüklenemedi: $error');
        },
      ),
    );
  }

  /// Shows the rewarded ad if one is ready (loading one on demand
  /// otherwise). Returns true only if the user actually earned the reward.
  Future<bool> show() async {
    if (_ad == null) {
      await preload();
      if (_ad == null) return false;
    }

    final ad = _ad!;
    _ad = null;
    final completer = Completer<bool>();

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        preload();
        if (!completer.isCompleted) completer.complete(false);
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        preload();
        if (!completer.isCompleted) completer.complete(false);
      },
    );

    ad.show(onUserEarnedReward: (ad, reward) {
      if (!completer.isCompleted) completer.complete(true);
    });

    return completer.future;
  }

  void dispose() {
    _ad?.dispose();
    _ad = null;
  }
}
