import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/tokens.dart';
import '../../core/ui/keep_all.dart';
import '../../core/ui/motion.dart';
import '../../core/ui/text_anim.dart';
import '../../core/widgets/common.dart';
import '../../data/providers.dart';
import '../location/location_controller.dart';
import '../location/region_picker.dart';

/// 첫 실행 여부. main() 에서 저장값으로 채운다. (테스트처럼 main 을 거치지 않으면 완료로 본다)
abstract final class OnboardingGate {
  static const prefsKey = 'onboarded.v1';
  static bool done = true;
}

/// 온보딩 3장: ① 앱이 하는 일 ② 빌리기 전 기관 확인 ③ 지역(선택).
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pager = PageController();
  int _page = 0;
  static const _count = 3;

  @override
  void dispose() {
    _pager.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    OnboardingGate.done = true;
    await ref.read(sharedPrefsProvider).setBool(OnboardingGate.prefsKey, true);
    if (mounted) context.go('/');
  }

  void _next() => _pager.nextPage(duration: const Duration(milliseconds: 320), curve: Motion.curve);

  Future<void> _useGps() async {
    final r = await ref.read(originProvider.notifier).useCurrentLocation();
    if (!mounted) return;
    if (r == LocateResult.ok) {
      await _finish();
    } else {
      showAppSnack(context, locateMessage(r));
    }
  }

  Future<void> _pickRegion() async {
    await showRegionPicker(context);
    if (!mounted) return;
    if (ref.read(originProvider) != null) await _finish();
  }

  Future<void> _later() async {
    showAppSnack(context, '지역은 홈에서 언제든 정할 수 있어요');
    await _finish();
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final last = _page == _count - 1;
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 진행 표시: 가는 선 세 칸 + 건너뛰기
            Padding(
              padding: const EdgeInsets.fromLTRB(Gap.page, Gap.m, Gap.s, 0),
              child: Row(
                children: [
                  for (var i = 0; i < _count; i++) ...[
                    Expanded(
                      child: AnimatedContainer(
                        duration: Motion.fast,
                        height: 3,
                        decoration: BoxDecoration(
                          color: i <= _page ? AppColors.primary : AppColors.line,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    if (i < _count - 1) const SizedBox(width: Gap.xs),
                  ],
                  const SizedBox(width: Gap.s),
                  SizedBox(
                    width: 72,
                    height: 48, // 마지막 장에서 버튼이 빠져도 높이가 흔들리지 않게
                    child: last ? null : TextButton(onPressed: _finish, child: const Text('건너뛰기')),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pager,
                onPageChanged: (i) => setState(() => _page = i),
                children: const [_IntroPage(), _CheckPage(), _RegionPage()],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Gap.page, 0, Gap.page, Gap.l),
              child: last
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        FilledButton.icon(
                          onPressed: _useGps,
                          icon: const Icon(Icons.my_location_rounded, size: 18),
                          label: const Text('현재 위치로 시작'),
                        ),
                        const SizedBox(height: Gap.s),
                        OutlinedButton(
                          onPressed: _pickRegion,
                          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                          child: const Text('지역 고르기'),
                        ),
                        const SizedBox(height: Gap.xs),
                        TextButton(onPressed: _later, child: Text('나중에 정할게요', style: tt.labelLarge?.copyWith(color: AppColors.textSub))),
                      ],
                    )
                  : FilledButton(
                      onPressed: _next,
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                      child: const Text('다음'),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PageFrame extends StatelessWidget {
  const _PageFrame({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        // 내용이 짧으면 광학 중심(정중앙보다 조금 위)에 두어 아래쪽 빈 띠를 없앤다
        builder: (context, box) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(Gap.page, Gap.xl, Gap.page, Gap.xl),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight - Gap.xl * 2),
            child: Align(
              alignment: const Alignment(-1, -0.25),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
            ),
          ),
        ),
      );
}

/// ① 앱 이름은 파도처럼 한 번, 슬로건은 한 줄씩.
class _IntroPage extends StatelessWidget {
  const _IntroPage();

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return _PageFrame(children: [
      WaveText('사지마', style: tt.titleLarge!.copyWith(color: AppColors.primary)),
      const SizedBox(height: Gap.xl),
      LineStagger(delay: const Duration(milliseconds: 300), children: [
        Text('사지 말고,', style: tt.displaySmall),
        Row(mainAxisSize: MainAxisSize.min, children: [
          HighlightText('빌려', style: tt.displaySmall!),
          Text(' 쓰세요.', style: tt.displaySmall),
        ]),
        const SizedBox(height: Gap.xl),
        Text(keepAll('주민센터·도서관 같은 공공기관이 빌려주는 물품을 한곳에서 찾아요'), style: tt.bodyLarge?.copyWith(color: AppColors.textSub)),
        const SizedBox(height: Gap.s),
        Text(keepAll('공구, 캠핑, 육아, 행사용품, 농기계까지'), style: tt.bodyMedium?.copyWith(color: AppColors.textMuted)),
      ]),
    ]);
  }
}

/// ② 대여 가능 여부는 실시간이 아니라는 안내 — 꼭 확인할 문구에 밑줄이 그려진다.
class _CheckPage extends StatelessWidget {
  const _CheckPage();

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return _PageFrame(children: [
      Text('빌리기 전에', style: tt.displaySmall),
      UnderlineDraw('기관에 확인해요', style: tt.displaySmall!, color: AppColors.primary, delay: const Duration(milliseconds: 380)),
      const SizedBox(height: Gap.xl),
      Text(
        // 문장마다 줄을 바꾸고, 문장 안에서는 단어 단위로만 접힌다
        keepAll('사지마는 공유누리(행정안전부)에 등록된 정보를 보여 줘요.\n실시간 재고는 없어서 예약 전에 기관에 꼭 확인해 주세요.'),
        style: tt.bodyLarge?.copyWith(color: AppColors.textSub),
      ),
      const SizedBox(height: Gap.xxl),
      // 실제 상세 화면의 꼬리표를 축소해 보여 준다 (지어낸 데이터 아님: 화면 구성 예시)
      LineCard(
        child: Column(children: [
          Row(children: [
            Text('대여료', style: tt.bodySmall),
            const Spacer(),
            HighlightText('무료', style: tt.titleMedium!.copyWith(fontFeatures: tabular)),
          ]),
          const SizedBox(height: Gap.m),
          Row(children: [
            Text('대여 가능 여부', style: tt.bodySmall),
            const Spacer(),
            Text('기관 확인 필요', style: tt.titleSmall),
          ]),
        ]),
      ),
    ]);
  }
}

/// ③ 지역 — 질문은 타자기로.
class _RegionPage extends StatelessWidget {
  const _RegionPage();

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return _PageFrame(children: [
      Semantics(
        label: '어디 근처에서 빌릴까요',
        excludeSemantics: true,
        child: TypewriterText('어디 근처에서\n빌릴까요', style: tt.displaySmall!, delay: const Duration(milliseconds: 200)),
      ),
      const SizedBox(height: Gap.xl),
      Text(keepAll('가까운 무료 물품부터 보여 드려요.\n위치는 이 기기에만 저장돼요.'), style: tt.bodyLarge?.copyWith(color: AppColors.textSub)),
    ]);
  }
}
