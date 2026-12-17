import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/tokens.dart';
import '../../core/ui/keep_all.dart';
import '../../core/ui/motion.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import 'location_controller.dart';

Future<void> showRegionPicker(BuildContext context) => showAppSheet<void>(
      context,
      (c) => SizedBox(height: MediaQuery.sizeOf(c).height * 0.76, child: const RegionPicker()),
    );

/// 지역 선택: 현재 위치 또는 시도 → 시군구. 데이터가 있는 시군구만 보여 준다.
class RegionPicker extends ConsumerStatefulWidget {
  const RegionPicker({super.key});

  @override
  ConsumerState<RegionPicker> createState() => _RegionPickerState();
}

class _RegionPickerState extends ConsumerState<RegionPicker> {
  String? _sido;
  bool _locating = false;

  Future<void> _useGps() async {
    setState(() => _locating = true);
    final r = await ref.read(originProvider.notifier).useCurrentLocation();
    if (!mounted) return;
    setState(() => _locating = false);
    showAppSnack(context, locateMessage(r));
    if (r == LocateResult.ok) Navigator.of(context).pop();
  }

  void _pick(Region r) {
    ref.read(originProvider.notifier).setRegion(r);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final async = ref.watch(regionsProvider);
    final current = ref.watch(originProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Gap.page, Gap.m, Gap.page, Gap.m),
          child: Row(
            children: [
              if (_sido != null)
                IconButton(
                  onPressed: () => setState(() => _sido = null),
                  icon: const Icon(Icons.arrow_back_rounded),
                  tooltip: '시·도 다시 고르기',
                ),
              Expanded(child: Text(_sido ?? '어느 지역에서 빌릴까요', style: tt.titleLarge)),
            ],
          ),
        ),
        if (_sido == null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Gap.page),
            child: OutlinedButton.icon(
              onPressed: _locating ? null : _useGps,
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              icon: _locating
                  ? const LinearSpinner(size: 18, color: AppColors.primary)
                  : const Icon(Icons.my_location_rounded, size: 18, color: AppColors.primary),
              label: Text(_locating ? '위치 확인 중…' : '현재 위치 사용'),
            ),
          ),
        const SizedBox(height: Gap.s),
        Expanded(
          child: async.when(
            // 실제 줄(지역 이름 … 건수 >)과 같은 모양
            loading: () => ListView.builder(
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 12,
              itemBuilder: (_, i) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: Gap.page, vertical: Gap.l + Gap.xs),
                child: Row(children: [
                  Skeleton(width: 72.0 + (i * 37 % 5) * 16, height: 16),
                  const Spacer(),
                  const Skeleton(width: 48, height: 14),
                ]),
              ),
            ),
            error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(regionsProvider)),
            data: (regions) {
              final usable = regions.where((r) => r.centerLat != null && r.centerLng != null).toList();
              if (usable.isEmpty) {
                return const MessageView(icon: Icons.map_outlined, title: '아직 지역 정보가 없어요', body: '데이터 수집이 끝나면 고를 수 있어요');
              }
              if (_sido == null) {
                final bySido = <String, int>{};
                for (final r in usable) {
                  bySido[r.sido] = (bySido[r.sido] ?? 0) + r.itemCount;
                }
                final list = bySido.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
                return ListView(
                  children: [
                    for (final e in list)
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: Gap.page),
                        title: Text(e.key, style: tt.titleSmall),
                        subtitle: e.value < 200 ? Text(keepAll('등록된 물품이 적은 지역이에요'), style: tt.labelSmall) : null,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('${e.value}건', style: tt.labelMedium?.copyWith(color: AppColors.textSub)),
                            const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
                          ],
                        ),
                        onTap: () => setState(() => _sido = e.key),
                      ),
                  ],
                );
              }
              final list = usable.where((r) => r.sido == _sido).toList()
                ..sort((a, b) => a.sigungu.compareTo(b.sigungu));
              return ListView(
                children: [
                  for (final r in list)
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: Gap.page),
                      selected: current?.sido == r.sido && current?.sigungu == r.sigungu,
                      selectedColor: AppColors.primary,
                      title: Text(r.sigungu, style: tt.titleSmall),
                      trailing: Text('${r.itemCount}건 · 무료 ${r.freeCount}',
                          style: tt.labelMedium?.copyWith(color: AppColors.textSub)),
                      onTap: () => _pick(r),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
