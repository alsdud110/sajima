import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import 'text_anim.dart';

/// 앱 시작 스플래시: 아이보리 바탕에 "사지마"를 한 자씩 치고, 마침표가 뿅 커진 뒤 서서히 사라진다.
/// 시스템 스플래시(Android 12+)는 아이콘 없이 같은 아이보리만 보여서 이어지듯 보인다.
/// 그 사이 아래에서는 앱이 평소처럼 뜨고 데이터를 받는다.
class SplashGate extends StatefulWidget {
  const SplashGate({super.key, required this.child});
  final Widget child;

  /// main 에서만 켠다. 위젯 테스트는 꺼진 채로 앱을 바로 쓴다.
  static bool play = false;

  /// 스플래시가 다 걷히는 시각. 그 뒤에 재생해야 보이는 애니메이션(앱바 워드마크)이 기다린다.
  static DateTime goneAt = DateTime.now();

  /// 지금부터 스플래시가 걷힐 때까지 남은 시간(이미 걷혔으면 0).
  static Duration get remaining {
    final d = goneAt.difference(DateTime.now());
    return d.isNegative ? Duration.zero : d;
  }

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> {
  // 타자(200ms 뒤 3자×200ms) + 마침표 도장(150+280+420ms) + 다 보이고 멈춤(700ms)
  static const _hold = Duration(milliseconds: 2350);
  static const _fade = Duration(milliseconds: 320);
  bool _visible = false;
  bool _mounted = false;
  Timer? _timer;
  bool _started = false; // 첫 화면이 그려진 뒤에 타자를 시작한다

  @override
  void initState() {
    super.initState();
    // late 로 두면 첫 build 때 읽혀서, 아래에서 play 를 끈 뒤라 스플래시가 아예 안 뜬다. 여기서 바로 읽는다.
    _visible = _mounted = SplashGate.play;
    if (_visible) {
      SplashGate.play = false; // 한 번만
      SplashGate.goneAt = DateTime.now().add(_hold + _fade + const Duration(milliseconds: 100)); // 첫 프레임 여유
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _started = true);
        _timer = Timer(_hold, _hide);
      });
    }
  }

  void _hide() {
    if (!mounted) return;
    setState(() => _visible = false);
    _timer = Timer(_fade, () {
      if (mounted) setState(() => _mounted = false);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_mounted) return widget.child;
    // 앱 아이콘·앱바 워드마크와 같은 굵기(600)
    final style = Theme.of(context).textTheme.headlineMedium!.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600);
    return Stack(children: [
      widget.child,
      Positioned.fill(
        child: IgnorePointer(
          ignoring: !_visible,
          child: AnimatedOpacity(
            opacity: _visible ? 1 : 0,
            duration: _fade,
            curve: Curves.easeIn,
            child: ColoredBox(
              color: AppColors.bg,
              child: Center(
                child: _started
                    ? TypewriterMark('사지마', style: style, delay: const Duration(milliseconds: 200))
                    : const SizedBox.shrink(),
              ),
            ),
          ),
        ),
      ),
    ]);
  }
}
