import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/env.dart';
import '../../core/format.dart';
import '../../core/links.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/keep_all.dart';
import '../../core/ui/motion.dart';
import '../../core/ui/text_anim.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/state_views.dart';
import '../../data/providers.dart';
import '../location/location_controller.dart';
import '../location/region_picker.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tt = Theme.of(context).textTheme;
    final origin = ref.watch(originProvider);
    final sample = ref.watch(isSampleModeProvider);
    final status = ref.watch(dataStatusProvider);

    Widget group(String title, List<Widget> children) => Padding(
          padding: const EdgeInsets.fromLTRB(Gap.page, Gap.xl, Gap.page, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: Gap.s),
                child: Text(title, style: tt.labelMedium?.copyWith(color: AppColors.textSub)),
              ),
              LineCard(padding: EdgeInsets.zero, child: Column(children: children)),
            ],
          ),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('설정')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 48),
        children: [
          if (sample)
            Padding(
              padding: const EdgeInsets.fromLTRB(Gap.page, Gap.s, Gap.page, 0),
              child: Container(
                padding: const EdgeInsets.all(Gap.l),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(Radii.card),
                  border: Border.all(color: AppColors.line),
                ),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(
                    margin: const EdgeInsets.only(top: 6), // 첫 줄 글자 중앙에 맞춤
                    width: Gap.s,
                    height: Gap.s,
                    decoration: const BoxDecoration(color: AppColors.warn, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: Gap.s),
                  Expanded(
                    child: Text(
                      keepAll(Env.preview
                          ? '공유누리 응답 샘플로 만든 미리보기예요.\n전체 데이터가 아니고, 서버 검색도 거치지 않아요.'
                          : '지금은 서버가 연결되지 않아 가상의 예시 데이터를 보여 주고 있어요.\n'
                              '실제 대여 정보가 아니에요.'),
                      style: tt.bodySmall?.copyWith(color: AppColors.textSub),
                    ),
                  ),
                ]),
              ),
            ),
          group('내 지역', [
            ListTile(
              leading: Icon(origin?.source == OriginSource.gps ? Icons.my_location_rounded : Icons.place_outlined,
                  color: AppColors.textSub),
              title: Text(origin?.label ?? '아직 정하지 않았어요'),
              subtitle: Text(keepAll(origin == null
                  ? '지역을 정하면 가까운 물품을 먼저 보여 드려요'
                  : origin.source == OriginSource.gps
                      ? '현재 위치 기준'
                      : '등록된 물품 위치의 가운데에서 거리를 재요')),
              trailing: const Text('변경'),
              onTap: () => showRegionPicker(context),
            ),
            const Divider(indent: Gap.l, endIndent: Gap.l),
            ListTile(
              leading: const Icon(Icons.gps_fixed_rounded, color: AppColors.textSub),
              title: const Text('현재 위치로 다시 찾기'),
              subtitle: Text(keepAll('위치 권한을 거부해도 지역을 골라 쓸 수 있어요')),
              onTap: () async {
                final r = await ref.read(originProvider.notifier).useCurrentLocation();
                if (context.mounted) {
                  showAppSnack(context, locateMessage(r));
                }
              },
            ),
          ]),
          group('데이터', [
            ListTile(
              leading: const Icon(Icons.account_balance_outlined, color: AppColors.textSub),
              title: const Text('출처'),
              subtitle: Text(keepAll('공유누리 공공개방자원 (행정안전부)')),
              trailing: const Icon(Icons.open_in_new_rounded, size: 18),
              onTap: () => openExternal(context, 'https://www.eshare.go.kr'),
            ),
            const Divider(indent: Gap.l, endIndent: Gap.l),
            ListTile(
              leading: const Icon(Icons.update_rounded, color: AppColors.textSub),
              title: const Text('마지막 갱신'),
              // 물품 수: Number Counter
              subtitle: status.when(
                data: (s) {
                  final st = Theme.of(context).textTheme.bodySmall!;
                  return Wrap(crossAxisAlignment: WrapCrossAlignment.end, children: [
                    Text(sample ? '예시 데이터 ' : '${formatSyncedAt(s.lastSyncedAt)} · 물품 ', style: st),
                    CountUpText(value: s.itemCount, key: ValueKey(s.itemCount), style: st.copyWith(color: AppColors.text)),
                    Text(sample ? '건' : '건 (무료 ${s.freeCount}건)', style: st),
                  ]);
                },
                loading: () => const Align(alignment: Alignment.centerLeft, child: Skeleton(width: 180, height: 12)),
                error: (_, _) => const Text('확인하지 못했어요'),
              ),
              // 위 '출처' 줄처럼 18px 아이콘을 오른쪽 끝에 맞추고, 줄 전체를 누르게 한다
              trailing: const Icon(Icons.refresh_rounded, size: 18, semanticLabel: '새로 고침'),
              onTap: () {
                ref.invalidate(dataStatusProvider);
                showAppToast(context, '새로 고쳤어요');
              },
            ),
            const Divider(indent: Gap.l, endIndent: Gap.l),
            ListTile(
              leading: const Icon(Icons.info_outline_rounded, color: AppColors.textSub),
              title: const Text('대여 가능 여부'),
              subtitle: Text(keepAll('실시간 재고는 제공되지 않아요.\n예약 전에 기관에 꼭 확인해 주세요.')),
            ),
          ]),
          group('앱 정보', [
            ListTile(
              leading: const Icon(Icons.map_outlined, color: AppColors.textSub),
              title: const Text('지도'),
              subtitle: Text(keepAll(Env.mapAttribution)),
            ),
            const Divider(indent: Gap.l, endIndent: Gap.l),
            ListTile(
              leading: const Icon(Icons.description_outlined, color: AppColors.textSub),
              title: const Text('오픈소스 라이선스'),
              onTap: () => showLicensePage(
                context: context,
                applicationName: '사지마',
                applicationVersion: Env.appVersion,
                applicationLegalese: '사지 말고, 빌려 쓰세요.\n글꼴: Pretendard (SIL Open Font License)',
              ),
            ),
            const Divider(indent: Gap.l, endIndent: Gap.l),
            const ListTile(
              leading: Icon(Icons.verified_outlined, color: AppColors.textSub),
              title: Text('버전'),
              trailing: Text(Env.appVersion),
            ),
          ]),
          Padding(
            padding: const EdgeInsets.fromLTRB(Gap.page + 4, Gap.xl, Gap.page, 0),
            child: Text(
              keepAll('사지마는 공공기관의 물품 대여 정보를 모아 보여 주는 앱이에요.\n예약·결제는 각 기관 공식 페이지에서 진행돼요.'),
              style: tt.labelSmall?.copyWith(color: AppColors.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}
