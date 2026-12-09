import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'motion.dart';

/// 텍스트 애니메이션 10종. 텍스트가 바뀌면 다시 재생되도록 호출하는 쪽에서 key 를 텍스트로 준다.
///
/// 1. [CountUpText]   숫자가 올라가며 맞춰짐 — 점수
/// 2. [LineStagger]   한 줄씩 순서대로 — 제목·순서
/// 3. [TypewriterText] 한 글자씩 타이핑 — 질문 문구
/// 4. [WordRise]      단어가 차례로 떠오름 — 한 줄 안내
/// 5. [BlurInText]    흐림에서 선명하게 — 점수 등급
/// 6. [MaskReveal]    가려진 아래에서 밀려 올라옴 — 섹션 제목
/// 7. [PopText]       톡 커지며 등장 — 제일 좋은 시간
/// 8. [WaveText]      글자가 파도처럼 한 번 튐 — 앱 이름
/// 9. [ShimmerText]   빛이 지나가는 로딩 문구
/// 10. [RollText]     값이 바뀔 때 위로 굴러 바뀜 — 기온·미세먼지 값

/// 1. 숫자 카운트업.
class CountUpText extends StatelessWidget {
  const CountUpText({super.key, required this.value, required this.style, this.duration = const Duration(milliseconds: 900)});
  final int value;
  final TextStyle style;
  final Duration duration;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value.toDouble()),
        duration: duration,
        curve: Curves.easeOutCubic,
        builder: (_, v, _) => Text('${v.round()}', style: style.copyWith(fontFeatures: const [ui.FontFeature.tabularFigures()])),
      );
}

/// 공통: 지연 후 0→1 로 진행하는 컨트롤러.
mixin _DelayedPlay<T extends StatefulWidget> on State<T>, SingleTickerProviderStateMixin<T> {
  late final AnimationController c;
  Timer? _timer;
  Duration get playDuration;
  Duration get playDelay;

  @override
  void initState() {
    super.initState();
    c = AnimationController(vsync: this, duration: playDuration);
    _timer = Timer(playDelay, () {
      if (mounted) c.forward();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    c.dispose();
    super.dispose();
  }
}

/// 2. 한 줄씩 순서대로 나타남(위로 살짝 올라오며 fade).
class LineStagger extends StatefulWidget {
  const LineStagger({super.key, required this.children, this.delay = Duration.zero, this.step = Motion.lineStep, this.crossAxisAlignment = CrossAxisAlignment.start});
  final List<Widget> children;
  final Duration delay;
  final Duration step;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  State<LineStagger> createState() => _LineStaggerState();
}

class _LineStaggerState extends State<LineStagger> with SingleTickerProviderStateMixin, _DelayedPlay {
  static const _each = Duration(milliseconds: 420);
  @override
  Duration get playDuration => _each + widget.step * (widget.children.length - 1);
  @override
  Duration get playDelay => widget.delay;

  @override
  Widget build(BuildContext context) {
    final total = playDuration.inMilliseconds;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: widget.crossAxisAlignment,
      children: [
        for (var i = 0; i < widget.children.length; i++)
          Builder(builder: (_) {
            final start = widget.step.inMilliseconds * i / total;
            final end = (widget.step.inMilliseconds * i + _each.inMilliseconds) / total;
            final a = CurvedAnimation(parent: c, curve: Interval(start, end.clamp(0, 1), curve: Curves.easeOutCubic));
            return FadeTransition(
              opacity: a,
              child: SlideTransition(position: Tween(begin: const Offset(0, 0.35), end: Offset.zero).animate(a), child: widget.children[i]),
            );
          }),
      ],
    );
  }
}

/// 3. 타자기.
class TypewriterText extends StatefulWidget {
  const TypewriterText(this.text, {super.key, required this.style, this.delay = Duration.zero, this.perChar = const Duration(milliseconds: 55), this.textAlign});
  final String text;
  final TextStyle style;
  final Duration delay;
  final Duration perChar;
  final TextAlign? textAlign;

  @override
  State<TypewriterText> createState() => _TypewriterTextState();
}

class _TypewriterTextState extends State<TypewriterText> with SingleTickerProviderStateMixin, _DelayedPlay {
  @override
  Duration get playDuration => widget.perChar * widget.text.characters.length;
  @override
  Duration get playDelay => widget.delay;

  @override
  Widget build(BuildContext context) {
    final chars = widget.text.characters.toList();
    return AnimatedBuilder(
      animation: c,
      builder: (_, _) {
        final n = (chars.length * c.value).ceil();
        // 자리를 미리 잡아 두어 줄바꿈이 흔들리지 않게 한다.
        return Text.rich(
          TextSpan(children: [
            TextSpan(text: chars.take(n).join()),
            TextSpan(text: chars.skip(n).join(), style: const TextStyle(color: Colors.transparent)),
          ]),
          style: widget.style,
          textAlign: widget.textAlign,
        );
      },
    );
  }
}

/// 3-1. 워드마크 타자 + 마침표 도장: 글자를 한 자씩 친 뒤, 마침표가 크게 떠 있다가 빠르게 내리꽂혀
/// "쾅" 찍힌다. 닿는 순간 마침표가 눌렸다 돌아오고 글자 전체가 살짝 쿵 내려앉으며 짧게 진동한다.
/// 앱 아이콘·앱바의 "사지마." 와 같은 모양(마침표는 글자가 아니라 원).
class TypewriterMark extends StatefulWidget {
  const TypewriterMark(this.text,
      {super.key, required this.style, this.delay = Duration.zero, this.perChar = const Duration(milliseconds: 200)});
  final String text;
  final TextStyle style;
  final Duration delay;
  final Duration perChar;

  @override
  State<TypewriterMark> createState() => _TypewriterMarkState();
}

class _TypewriterMarkState extends State<TypewriterMark> with SingleTickerProviderStateMixin, _DelayedPlay {
  static const _gapMs = 150; // 마지막 글자와 마침표 사이 한 박자
  static const _dropMs = 280; // 위에서 내리꽂히는 시간(점점 빨라짐)
  static const _settleMs = 420; // 닿은 뒤 눌렸다 돌아오는 시간
  static const _dropFrom = 2.8; // 떨어지기 전 마침표 크기(배)
  late final chars = widget.text.characters.toList();
  int get _typeMs => widget.perChar.inMilliseconds * chars.length;
  int get _dotStartMs => _typeMs + _gapMs;
  bool _hit = false;

  @override
  Duration get playDuration => Duration(milliseconds: _dotStartMs + _dropMs + _settleMs);
  @override
  Duration get playDelay => widget.delay;

  @override
  void initState() {
    super.initState();
    c.addListener(_onTick);
  }

  void _onTick() {
    if (_hit) return;
    final ms = c.value * playDuration.inMilliseconds;
    if (ms >= _dotStartMs + _dropMs) {
      _hit = true;
      HapticFeedback.mediumImpact(); // 닿는 순간 한 번
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = playDuration.inMilliseconds;
    final fontSize = widget.style.fontSize ?? 22;
    final d = fontSize * 0.2; // 마침표 지름 (앱 아이콘과 같은 비율)
    return Semantics(
      label: '${widget.text}.',
      excludeSemantics: true,
      child: AnimatedBuilder(
        animation: c,
        builder: (_, _) {
          final ms = c.value * total;
          final n = (chars.length * (ms / _typeMs).clamp(0.0, 1.0)).ceil();

          // 마침표: 떨어지는 구간(크게·옅게 → 원래 크기, easeIn 으로 가속)
          final drop = ((ms - _dotStartMs) / _dropMs).clamp(0.0, 1.0);
          final fall = Curves.easeInCubic.transform(drop);
          // 닿은 뒤 구간: 한 번 눌렸다가 빠르게 잦아드는 반동(0 → 최대 → 0)
          final r = ((ms - _dotStartMs - _dropMs) / _settleMs).clamp(0.0, 1.0);
          final bump = ms < _dotStartMs + _dropMs ? 0.0 : math.sin(math.pi * r) * (1 - r);

          final dotScale = drop == 0 ? 0.0 : _dropFrom + (1 - _dropFrom) * fall;
          final dotOpacity = (fall * 1.6).clamp(0.0, 1.0);
          return Transform.translate(
            offset: Offset(0, fontSize * 0.1 * bump), // 글자 전체가 쿵 내려앉음
            child: Text.rich(
              TextSpan(children: [
                TextSpan(text: chars.take(n).join()),
                // 자리를 미리 잡아 두어 마침표 위치가 흔들리지 않게 한다.
                TextSpan(text: chars.skip(n).join(), style: const TextStyle(color: Colors.transparent)),
                WidgetSpan(
                  alignment: PlaceholderAlignment.baseline,
                  baseline: TextBaseline.alphabetic,
                  child: Padding(
                    padding: EdgeInsets.only(left: fontSize * 0.05),
                    child: Opacity(
                      opacity: dotOpacity,
                      child: Transform(
                        alignment: Alignment.bottomCenter,
                        // 닿는 순간 납작하게 퍼졌다가 돌아온다
                        transform: Matrix4.diagonal3Values(dotScale * (1 + 0.35 * bump), dotScale * (1 - 0.35 * bump), 1),
                        child: Container(
                          width: d,
                          height: d,
                          decoration: BoxDecoration(color: widget.style.color, shape: BoxShape.circle),
                        ),
                      ),
                    ),
                  ),
                ),
              ]),
              style: widget.style,
            ),
          );
        },
      ),
    );
  }
}

/// 4. 단어가 차례로 떠오름.
class WordRise extends StatefulWidget {
  const WordRise(this.text, {super.key, required this.style, this.delay = Duration.zero, this.textAlign = TextAlign.center});
  final String text;
  final TextStyle style;
  final Duration delay;
  final TextAlign textAlign;

  @override
  State<WordRise> createState() => _WordRiseState();
}

class _WordRiseState extends State<WordRise> with SingleTickerProviderStateMixin, _DelayedPlay {
  late final words = widget.text.split(' ');
  static const _step = 70, _each = 380;
  @override
  Duration get playDuration => Duration(milliseconds: _each + _step * (words.length - 1));
  @override
  Duration get playDelay => widget.delay;

  @override
  Widget build(BuildContext context) {
    final total = playDuration.inMilliseconds;
    return Wrap(
      alignment: widget.textAlign == TextAlign.center ? WrapAlignment.center : WrapAlignment.start,
      children: [
        for (var i = 0; i < words.length; i++)
          AnimatedBuilder(
            animation: c,
            builder: (_, child) {
              final t = Interval(_step * i / total, ((_step * i + _each) / total).clamp(0, 1), curve: Curves.easeOutBack).transform(c.value);
              return Opacity(opacity: t.clamp(0, 1), child: Transform.translate(offset: Offset(0, (1 - t) * 14), child: child));
            },
            child: Text(i == words.length - 1 ? words[i] : '${words[i]} ', style: widget.style),
          ),
      ],
    );
  }
}

/// 5. 흐림에서 선명하게.
class BlurInText extends StatefulWidget {
  const BlurInText(this.text, {super.key, required this.style, this.delay = Duration.zero});
  final String text;
  final TextStyle style;
  final Duration delay;

  @override
  State<BlurInText> createState() => _BlurInTextState();
}

class _BlurInTextState extends State<BlurInText> with SingleTickerProviderStateMixin, _DelayedPlay {
  @override
  Duration get playDuration => const Duration(milliseconds: 560);
  @override
  Duration get playDelay => widget.delay;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: c,
        builder: (_, child) {
          final t = Curves.easeOut.transform(c.value);
          final sigma = (1 - t) * 8;
          return Opacity(
            opacity: t,
            child: sigma < 0.05 ? child : ImageFiltered(imageFilter: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma), child: child),
          );
        },
        child: Text(widget.text, style: widget.style),
      );
}

/// 6. 가려진 아래에서 밀려 올라옴.
class MaskReveal extends StatefulWidget {
  const MaskReveal(this.text, {super.key, required this.style, this.delay = Duration.zero});
  final String text;
  final TextStyle style;
  final Duration delay;

  @override
  State<MaskReveal> createState() => _MaskRevealState();
}

class _MaskRevealState extends State<MaskReveal> with SingleTickerProviderStateMixin, _DelayedPlay {
  @override
  Duration get playDuration => const Duration(milliseconds: 520);
  @override
  Duration get playDelay => widget.delay;

  @override
  Widget build(BuildContext context) => ClipRect(
        child: SlideTransition(
          position: Tween(begin: const Offset(0, 1.05), end: Offset.zero).animate(CurvedAnimation(parent: c, curve: Curves.easeOutQuart)),
          child: Text(widget.text, style: widget.style),
        ),
      );
}

/// 7. 톡 커지며 등장.
class PopText extends StatefulWidget {
  const PopText({super.key, required this.child, this.delay = Duration.zero});
  final Widget child;
  final Duration delay;

  @override
  State<PopText> createState() => _PopTextState();
}

class _PopTextState extends State<PopText> with SingleTickerProviderStateMixin, _DelayedPlay {
  @override
  Duration get playDuration => const Duration(milliseconds: 620);
  @override
  Duration get playDelay => widget.delay;

  @override
  Widget build(BuildContext context) => ScaleTransition(
        scale: CurvedAnimation(parent: c, curve: Curves.elasticOut),
        child: FadeTransition(opacity: CurvedAnimation(parent: c, curve: const Interval(0, 0.3)), child: widget.child),
      );
}

/// 8. 글자가 파도처럼 한 번 튐.
class WaveText extends StatefulWidget {
  const WaveText(this.text, {super.key, required this.style, this.delay = Duration.zero});
  final String text;
  final TextStyle style;
  final Duration delay;

  @override
  State<WaveText> createState() => _WaveTextState();
}

class _WaveTextState extends State<WaveText> with SingleTickerProviderStateMixin, _DelayedPlay {
  late final chars = widget.text.characters.toList();
  static const _step = 60, _each = 520;
  @override
  Duration get playDuration => Duration(milliseconds: _each + _step * (chars.length - 1));
  @override
  Duration get playDelay => widget.delay;

  @override
  Widget build(BuildContext context) {
    final total = playDuration.inMilliseconds;
    final lift = (widget.style.fontSize ?? 20) * 0.45;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < chars.length; i++)
          AnimatedBuilder(
            animation: c,
            builder: (_, child) {
              final t = Interval(_step * i / total, ((_step * i + _each) / total).clamp(0, 1)).transform(c.value);
              final y = -lift * (t < 0.5 ? Curves.easeOut.transform(t * 2) : 1 - Curves.bounceOut.transform((t - 0.5) * 2));
              return Opacity(opacity: (t * 3).clamp(0, 1), child: Transform.translate(offset: Offset(0, y), child: child));
            },
            child: Text(chars[i], style: widget.style),
          ),
      ],
    );
  }
}

/// 9. 빛이 지나가는 로딩 문구(linear 반복).
class ShimmerText extends StatefulWidget {
  const ShimmerText(this.text, {super.key, required this.style});
  final String text;
  final TextStyle style;

  @override
  State<ShimmerText> createState() => _ShimmerTextState();
}

class _ShimmerTextState extends State<ShimmerText> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = widget.style.color ?? Colors.black;
    return AnimatedBuilder(
      animation: _c,
      builder: (_, child) => ShaderMask(
        blendMode: BlendMode.srcIn,
        shaderCallback: (r) {
          final x = -1.0 + 3.0 * _c.value;
          return LinearGradient(
            begin: Alignment(x - 1, 0),
            end: Alignment(x + 1, 0),
            colors: [base.withValues(alpha: 0.35), base, base.withValues(alpha: 0.35)],
            stops: const [0.3, 0.5, 0.7],
          ).createShader(r);
        },
        child: child,
      ),
      child: Text(widget.text, style: widget.style),
    );
  }
}

/// 10. 값이 바뀔 때 위로 굴러 바뀜.
class RollText extends StatelessWidget {
  const RollText(this.text, {super.key, required this.style});
  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => ClipRect(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 380),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, anim) {
            final incoming = child.key == ValueKey(text);
            final offset = Tween(begin: Offset(0, incoming ? 1 : -1), end: Offset.zero).animate(anim);
            return SlideTransition(position: offset, child: FadeTransition(opacity: anim, child: child));
          },
          layoutBuilder: (cur, prev) => Stack(alignment: Alignment.centerRight, children: [...prev, ?cur]),
          child: Text(text, key: ValueKey(text), style: style),
        ),
      );
}

// ---------------------------------------------------------------------------
// 레퍼런스(텍스트 애니메이션 10가지)에서 추가한 5종.
// Gradient Sweep 은 "그라데이션 텍스트 금지" 규칙 때문에 같은 색 밝기만 지나가는 [ShimmerText] 로 대신한다.

/// Split Letters — 글자가 하나씩 아래에서 올라온다.
class SplitLetters extends StatefulWidget {
  const SplitLetters(this.text, {super.key, required this.style, this.delay = Duration.zero});
  final String text;
  final TextStyle style;
  final Duration delay;

  @override
  State<SplitLetters> createState() => _SplitLettersState();
}

class _SplitLettersState extends State<SplitLetters> with SingleTickerProviderStateMixin, _DelayedPlay {
  late final chars = widget.text.characters.toList();
  static const _step = 40, _each = 360;
  @override
  Duration get playDuration => Duration(milliseconds: _each + _step * (chars.length - 1).clamp(0, 999));
  @override
  Duration get playDelay => widget.delay;

  @override
  Widget build(BuildContext context) {
    final total = playDuration.inMilliseconds;
    return Semantics(
      label: widget.text,
      excludeSemantics: true,
      child: Wrap(children: [
        for (var i = 0; i < chars.length; i++)
          AnimatedBuilder(
            animation: c,
            builder: (_, child) {
              final t = Interval(_step * i / total, ((_step * i + _each) / total).clamp(0, 1), curve: Curves.easeOutCubic)
                  .transform(c.value);
              return Opacity(opacity: t, child: Transform.translate(offset: Offset(0, (1 - t) * 10), child: child));
            },
            child: Text(chars[i], style: widget.style),
          ),
      ]),
    );
  }
}

/// Word Rotator — 단어가 일정 간격으로 위로 밀려 바뀐다. (검색창 예시어처럼 자리 표시용)
class WordRotator extends StatefulWidget {
  const WordRotator({super.key, required this.words, required this.style, this.interval = const Duration(milliseconds: 2200)});
  final List<String> words;
  final TextStyle style;
  final Duration interval;

  @override
  State<WordRotator> createState() => _WordRotatorState();
}

class _WordRotatorState extends State<WordRotator> {
  int _i = 0;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    if (widget.words.length > 1) {
      _t = Timer.periodic(widget.interval, (_) {
        if (mounted) setState(() => _i = (_i + 1) % widget.words.length);
      });
    }
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 다른 위젯을 밀지 않게 가장 긴 단어 높이로 고정. 읽어 주기는 첫 단어만.
    return Semantics(
      label: widget.words.first,
      excludeSemantics: true,
      child: ClipRect(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 360),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, anim) {
            final incoming = child.key == ValueKey(_i);
            return SlideTransition(
              position: Tween(begin: Offset(0, incoming ? 1 : -1), end: Offset.zero).animate(anim),
              child: FadeTransition(opacity: anim, child: child),
            );
          },
          layoutBuilder: (cur, prev) => Stack(alignment: Alignment.centerLeft, children: [...prev, ?cur]),
          child: Text(widget.words[_i], key: ValueKey(_i), style: widget.style),
        ),
      ),
    );
  }
}

/// 3D Flip — 값이 바뀔 때 가로축으로 뒤집히며 바뀐다. (지도 "N곳" 같은 갱신 수치)
class FlipText extends StatelessWidget {
  const FlipText(this.text, {super.key, required this.style});
  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
        duration: const Duration(milliseconds: 420),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, anim) {
          final incoming = child.key == ValueKey(text);
          return AnimatedBuilder(
            animation: anim,
            builder: (_, c) {
              // 들어오는 쪽은 -90°→0°, 나가는 쪽은 0°→90° (뒤로 넘어감)
              final angle = (1 - anim.value) * (incoming ? -1.5708 : 1.5708);
              return Opacity(
                opacity: anim.value < 0.5 ? anim.value * 2 : 1,
                child: Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.002)
                    ..rotateX(angle),
                  child: c,
                ),
              );
            },
            child: child,
          );
        },
        layoutBuilder: (cur, prev) => Stack(alignment: Alignment.centerLeft, children: [...prev, ?cur]),
        child: Text(text, key: ValueKey(text), style: style.copyWith(fontFeatures: const [ui.FontFeature.tabularFigures()])),
      );
}

/// Marker Highlight — 형광펜이 왼쪽에서 오른쪽으로 칠해진다.
class MarkerHighlight extends StatefulWidget {
  const MarkerHighlight(this.text,
      {super.key, required this.style, required this.color, this.delay = Duration.zero, this.duration = const Duration(milliseconds: 520)});
  final String text;
  final TextStyle style;
  final Color color;
  final Duration delay;
  final Duration duration;

  @override
  State<MarkerHighlight> createState() => _MarkerHighlightState();
}

class _MarkerHighlightState extends State<MarkerHighlight> with SingleTickerProviderStateMixin, _DelayedPlay {
  @override
  Duration get playDuration => widget.duration;
  @override
  Duration get playDelay => widget.delay;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: c,
        builder: (_, child) => CustomPaint(
          painter: _MarkerSweepPainter(Curves.easeOutCubic.transform(c.value), widget.color),
          child: child,
        ),
        child: Padding(padding: const EdgeInsets.symmetric(horizontal: 2), child: Text(widget.text, style: widget.style)),
      );
}

class _MarkerSweepPainter extends CustomPainter {
  _MarkerSweepPainter(this.t, this.color);
  final double t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0) return;
    final r = RRect.fromLTRBR(0, size.height * 0.52, size.width * t, size.height * 0.94, const Radius.circular(2));
    canvas.drawRRect(r, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_MarkerSweepPainter old) => old.t != t || old.color != color;
}

/// Underline Draw — 글자 아래 밑줄이 왼쪽에서 그려진다. (꼭 확인할 문구 하나에만)
class UnderlineDraw extends StatefulWidget {
  const UnderlineDraw(this.text,
      {super.key, required this.style, required this.color, this.delay = const Duration(milliseconds: 250), this.textAlign});
  final String text;
  final TextStyle style;
  final Color color;
  final Duration delay;
  final TextAlign? textAlign;

  @override
  State<UnderlineDraw> createState() => _UnderlineDrawState();
}

class _UnderlineDrawState extends State<UnderlineDraw> with SingleTickerProviderStateMixin, _DelayedPlay {
  @override
  Duration get playDuration => const Duration(milliseconds: 480);
  @override
  Duration get playDelay => widget.delay;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: c,
        builder: (_, child) => CustomPaint(
          foregroundPainter: _UnderlinePainter(Curves.easeOutCubic.transform(c.value), widget.color),
          child: child,
        ),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Text(widget.text, style: widget.style, textAlign: widget.textAlign),
        ),
      );
}

class _UnderlinePainter extends CustomPainter {
  _UnderlinePainter(this.t, this.color);
  final double t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0) return;
    final p = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(1, size.height - 1), Offset(1 + (size.width - 2) * t, size.height - 1), p);
  }

  @override
  bool shouldRepaint(_UnderlinePainter old) => old.t != t || old.color != color;
}
