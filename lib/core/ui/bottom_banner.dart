import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../theme/tokens.dart';

/// AdMob '사지마_배너' 광고 단위. 앱 ID는 AndroidManifest·Info.plist에 있다.
const _bannerAndroid = 'ca-app-pub-7446781962805745/4412592419';
const _bannerIos = 'ca-app-pub-7446781962805745/2716367362';

// Google이 공개한 테스트 배너. 출시 빌드가 아니면 늘 이것을 쓴다(개발 중 진짜 광고를 누르면 계정이 정지될 수 있다).
const _testAndroid = 'ca-app-pub-3940256099942544/6300978111';
const _testIos = 'ca-app-pub-3940256099942544/2934735716';

/// 출시 빌드도 테스트 광고로 볼 때: --dart-define=TEST_ADS=true
const _testAds = !kReleaseMode || bool.fromEnvironment('TEST_ADS');

String? bannerUnitId({bool test = _testAds}) => switch (defaultTargetPlatform) {
      TargetPlatform.android => test ? _testAndroid : _bannerAndroid,
      TargetPlatform.iOS => test ? _testIos : _bannerIos,
      _ => null,
    };

/// 화면 아래에 고정하는 표준 배너(320×50). 탭 화면과 검색·카테고리 목록에서 쓴다.
/// 불러오는 동안 자리를 잡아 두어 화면이 밀리지 않고, 못 불러오면 자리를 없앤다.
class BottomBanner extends StatefulWidget {
  const BottomBanner({super.key});

  /// 테스트와 스토어 스크린샷에서는 끈다.
  static bool enabled = true;

  /// 배너 50 + 위아래 여백 + 윗선
  static const height = 50 + Gap.xs * 2 + 1;

  @override
  State<BottomBanner> createState() => _BottomBannerState();
}

class _BottomBannerState extends State<BottomBanner> {
  static Future<InitializationStatus>? _init;
  BannerAd? _ad;
  bool _loaded = false;
  late bool _failed = !BottomBanner.enabled || bannerUnitId() == null;

  @override
  void initState() {
    super.initState();
    if (!_failed) unawaited(_load());
  }

  void _fail(Object error) {
    debugPrint('banner load failed: $error');
    if (mounted) setState(() => _failed = true);
  }

  Future<void> _load() async {
    try {
      await (_init ??= MobileAds.instance.initialize());
      if (!mounted) return;
      _ad = BannerAd(
        adUnitId: bannerUnitId()!,
        size: AdSize.banner,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (_) {
            if (mounted) setState(() => _loaded = true);
          },
          onAdFailedToLoad: (ad, e) {
            ad.dispose();
            _ad = null;
            _fail(e.message);
          },
        ),
      );
      await _ad!.load();
    } catch (e) {
      _init = null;
      _fail(e);
    }
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) return const SizedBox.shrink();
    return Container(
      height: BottomBanner.height,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.bg,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: _loaded ? SizedBox(width: 320, height: 50, child: AdWidget(ad: _ad!)) : null,
    );
  }
}

/// 아래에 배너가 있는 화면임을 알린다. 스낵바·토스트가 광고를 가리지 않게 그만큼 위에 뜬다.
class BannerInset extends InheritedWidget {
  const BannerInset({super.key, required super.child});

  static double of(BuildContext context) =>
      BottomBanner.enabled && context.getInheritedWidgetOfExactType<BannerInset>() != null ? BottomBanner.height : 0;

  @override
  bool updateShouldNotify(BannerInset oldWidget) => false;
}
