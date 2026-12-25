import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/item_card.dart';
import '../../core/widgets/state_views.dart';
import '../../core/ui/keep_all.dart';
import '../../core/ui/motion.dart';
import '../../core/ui/splash.dart';
import '../../core/ui/text_anim.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../category/categories.dart';
import '../location/location_controller.dart';
import '../location/region_picker.dart';
import '../search/synonyms.dart';
import 'recent_items.dart';

class NearbyResult {
  const NearbyResult(this.items, this.radiusM, this.total);
  final List<RentalItem> items;
  final int radiusM;
  final int total;
}

/// 가까운 반경부터 넓혀 가며 찾는다 (데이터가 적은 지역에서도 빈 화면이 되지 않게).
Future<NearbyResult?> _nearby(Ref ref,
    {required bool freeOnly, required List<int> radii, required int limit, int fetch = 0, bool diverse = false}) async {
  final o = ref.watch(originProvider);
  if (o == null) return null;
  final repo = ref.watch(repositoryProvider);
  for (final r in radii) {
    final page = await repo.search(SearchRequest(freeOnly: freeOnly, lat: o.lat, lng: o.lng, radiusM: r, limit: fetch > limit ? fetch : limit));
    if (page.items.isNotEmpty) {
      final items = diverse ? diversify(page.items, take: limit) : page.items.take(limit).toList();
      return NearbyResult(items, r, page.totalCount);
    }
  }
  return NearbyResult(const [], radii.last, 0);
}

final nearbyFreeProvider = FutureProvider.autoDispose<NearbyResult?>(
  (ref) => _nearby(ref, freeOnly: true, radii: const [3000, 10000, 30000], limit: 10, fetch: 60, diverse: true),
);
final nearbyAllProvider = FutureProvider.autoDispose<NearbyResult?>(
  (ref) => _nearby(ref, freeOnly: false, radii: const [5000, 30000, 100000], limit: 8),
);

/// 가까운 순 목록에서 한 기관·한 카테고리가 줄을 다 차지하지 않게 고른다(가까운 공구대여소 하나가 도배하던 문제).
/// 카테고리마다 1개씩 가까운 순으로 돌아가며 뽑고(1바퀴), 모자라면 2개, 3개… 순으로 넓힌다. 한 기관은 최대 2개.
/// 결과는 뽑은 순서라서 앞쪽 카드부터 여러 종류가 보인다.
List<RentalItem> diversify(List<RentalItem> items, {required int take, int perPlace = 2}) {
  final picked = <int>[];
  final used = <int>{};
  final byPlace = <String, int>{};
  String placeOf(RentalItem it) => it.institutionName ?? it.address ?? it.id;

  for (var cap = 1; picked.length < take && cap <= take; cap++) {
    final byCat = <String, int>{};
    for (final i in picked) {
      byCat[items[i].category] = (byCat[items[i].category] ?? 0) + 1;
    }
    for (var i = 0; i < items.length && picked.length < take; i++) {
      if (used.contains(i)) continue;
      final it = items[i];
      if ((byCat[it.category] ?? 0) >= cap || (byPlace[placeOf(it)] ?? 0) >= perPlace) continue;
      picked.add(i);
      used.add(i);
      byCat[it.category] = (byCat[it.category] ?? 0) + 1;
      byPlace[placeOf(it)] = (byPlace[placeOf(it)] ?? 0) + 1;
    }
  }
  // 기관 제한 때문에 모자라면 남은 것을 가까운 순으로 채운다.
  for (var i = 0; i < items.length && picked.length < take; i++) {
    if (used.add(i)) picked.add(i);
  }
  return [for (final i in picked) items[i]];
}

String _radiusLabel(int m) => m >= 1000 ? '반경 ${m ~/ 1000}km' : '반경 ${m}m';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final origin = ref.watch(originProvider);
    final sample = ref.watch(isSampleModeProvider);

    // 머티리얼 원형 당겨서-새로고침 대신 버튼 + LinearSpinner (모션 규칙)
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _TopBar(origin: origin, sample: sample)),
            const SliverToBoxAdapter(child: _Hero()),
            const SliverToBoxAdapter(child: _PopularChips()),
            const SliverToBoxAdapter(child: _CategoryGrid()),
            const SliverToBoxAdapter(child: _RecentItems()),
            if (origin == null)
              const SliverToBoxAdapter(child: _SetupCard())
            else ...[
              SliverToBoxAdapter(child: _NearbyFree(origin: origin)),
              SliverToBoxAdapter(child: _NearbyList(origin: origin)),
            ],
            const SliverToBoxAdapter(child: _SourceFooter()),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.origin, required this.sample});
  final Origin? origin;
  final bool sample;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Gap.page, Gap.m, Gap.xs, 0),
      child: Row(
        children: [
          // 스플래시처럼 마침표까지. 스플래시가 걷힌 뒤에 글자가 흩어졌다 모인다(카테고리 제목과 같은 애니메이션).
          SplitLetters('사지마.',
              style: tt.titleLarge!.copyWith(color: AppColors.primary),
              delay: SplashGate.remaining + const Duration(milliseconds: 150)),
          if (sample) ...[const SizedBox(width: Gap.m), const SampleBadge()],
          const Spacer(),
          TextButton.icon(
            onPressed: () => showRegionPicker(context),
            icon: Icon(origin?.source == OriginSource.gps ? Icons.my_location_rounded : Icons.place_outlined, size: 18),
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(origin?.label ?? '지역 설정', style: tt.labelLarge?.copyWith(color: AppColors.text)),
                const Icon(Icons.expand_more_rounded, size: 20, color: AppColors.textSub),
              ],
            ),
          ),
          if (origin != null) const _RefreshButton(),
        ],
      ),
    );
  }
}

/// 새로고침: 도는 동안 LinearSpinner, 끝나면 토스트.
class _RefreshButton extends ConsumerStatefulWidget {
  const _RefreshButton();

  @override
  ConsumerState<_RefreshButton> createState() => _RefreshButtonState();
}

class _RefreshButtonState extends ConsumerState<_RefreshButton> {
  bool _busy = false;

  Future<void> _refresh() async {
    setState(() => _busy = true);
    ref.invalidate(nearbyFreeProvider);
    ref.invalidate(nearbyAllProvider);
    ref.invalidate(dataStatusProvider);
    final ok = await ref.read(nearbyAllProvider.future).then((_) => true, onError: (_) => false);
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) showAppToast(context, '새로 고쳤어요');
  }

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: '새로 고침',
        onPressed: _busy ? null : _refresh,
        icon: _busy
            ? const LinearSpinner(size: 18, color: AppColors.textSub)
            : const Icon(Icons.refresh_rounded, color: AppColors.textSub),
      );
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Gap.page, Gap.l, Gap.page, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 시그니처 한 순간: "빌려"에 형광펜. 두 줄이 순서대로 올라온다.
          Semantics(
            label: '사지 말고, 빌려 쓰세요.',
            excludeSemantics: true,
            child: LineStagger(children: [
              Text('사지 말고,', style: tt.displaySmall),
              Row(mainAxisSize: MainAxisSize.min, children: [
                MarkerHighlight('빌려', style: tt.displaySmall!, color: AppColors.accent, delay: const Duration(milliseconds: 520)),
                Text(' 쓰세요.', style: tt.displaySmall),
              ]),
            ]),
          ),
          const SizedBox(height: Gap.xxl),
          Material(
            color: AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Radii.field),
              side: const BorderSide(color: AppColors.lineStrong),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(Radii.field),
              onTap: () => context.push('/search'),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Gap.l, vertical: Gap.l),
                child: Row(
                  children: [
                    const Icon(Icons.search_rounded, color: AppColors.primary),
                    const SizedBox(width: Gap.m),
                    Expanded(
                      child: WordRotator(
                        words: const ['무엇을 빌릴까요', '예) 충전드릴', '예) 캠핑 텐트', '예) 유모차', '예) 사다리'],
                        style: tt.bodyLarge!.copyWith(color: AppColors.textMuted),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PopularChips extends StatelessWidget {
  const _PopularChips();

  @override
  Widget build(BuildContext context) {
    final words = popularSearches();
    return SizedBox(
      height: 56,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(Gap.page, Gap.m, Gap.page, 0),
        scrollDirection: Axis.horizontal,
        itemCount: words.length,
        separatorBuilder: (_, _) => const SizedBox(width: Gap.s),
        itemBuilder: (context, i) {
          final q = words[i];
          return ActionChip(
            label: Text(q),
            onPressed: () => context.push(Uri(path: '/search', queryParameters: {'q': q}).toString()),
          );
        },
      ),
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid();

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Gap.page - Gap.xs, Gap.xxl, Gap.page - Gap.xs, 0),
      child: GridView.count(
        crossAxisCount: MediaQuery.sizeOf(context).width >= 600 ? 10 : 5, // 태블릿은 한 줄(5칸이면 칸이 너무 커진다)
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: Gap.xs,
        childAspectRatio: 0.8,
        children: [
          for (final c in AppCategory.values)
            InkWell(
              borderRadius: BorderRadius.circular(Radii.small),
              onTap: () => context.push('/category/${c.id}'),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // 색 타일 대신 가는 선 하나 — 크롬은 조용하게
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      border: Border.all(color: AppColors.line),
                      borderRadius: BorderRadius.circular(Radii.field),
                    ),
                    child: Icon(c.icon, color: AppColors.primary, size: 28),
                  ),
                  const SizedBox(height: Gap.s),
                  Text(c.label, style: tt.labelSmall?.copyWith(color: AppColors.text), maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _SetupCard extends ConsumerWidget {
  const _SetupCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Gap.page, Gap.xxxl, Gap.page, 0),
      child: Container(
        padding: const EdgeInsets.all(AppSpace.xl),
        decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(Radii.card)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('어디 근처에서 빌릴까요', style: tt.titleMedium),
            const SizedBox(height: Gap.xs),
            Text(keepAll('지역을 정하면 가까운 무료 대여 물품부터 보여 드려요'), style: tt.bodySmall),
            const SizedBox(height: Gap.l),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () async {
                      final r = await ref.read(originProvider.notifier).useCurrentLocation();
                      if (!context.mounted) return;
                      if (r != LocateResult.ok) {
                        showAppSnack(context, locateMessage(r));
                        showRegionPicker(context);
                      }
                    },
                    icon: const Icon(Icons.my_location_rounded, size: 18),
                    label: const Text('현재 위치'),
                  ),
                ),
                const SizedBox(width: Gap.s),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => showRegionPicker(context),
                    style: OutlinedButton.styleFrom(minimumSize: const Size(0, 52), backgroundColor: AppColors.surface),
                    child: const Text('지역 고르기'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _NearbyFree extends ConsumerWidget {
  const _NearbyFree({required this.origin});
  final Origin origin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(nearbyFreeProvider);
    final where = origin.source == OriginSource.gps ? '내 주변' : '${origin.label} 주변';
    final data = async.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: '$where 무료 대여',
          subtitle: data != null && data.total > 0 ? '${_radiusLabel(data.radiusM)} · ${data.total}건' : null,
          action: '모두 보기',
          onAction: () => context.push('/search?free=1&sort=distance'),
        ),
        SizedBox(
          height: 204,
          child: async.when(
            loading: () => ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: Gap.page),
              children: [
                for (var i = 0; i < 3; i++) ...[
                  if (i > 0) const SizedBox(width: Gap.l),
                  const _TileSkeleton(),
                ],
              ],
            ),
            error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(nearbyFreeProvider), compact: true),
            data: (d) => (d == null || d.items.isEmpty)
                ? const MessageView(
                    icon: Icons.inventory_2_outlined,
                    title: '가까운 무료 물품이 아직 없어요',
                    body: '이 지역은 공유누리에 등록된 물품이 적어요.\n지도에서 다른 지역을 둘러보세요.',
                    compact: true,
                  )
                : ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: Gap.page),
                    itemCount: d.items.length,
                    separatorBuilder: (_, _) => const SizedBox(width: Gap.l),
                    itemBuilder: (_, i) => ItemTile(item: d.items[i]),
                  ),
          ),
        ),
      ],
    );
  }
}

/// 최근 본 물품 — 없으면 아무것도 그리지 않는다
class _RecentItems extends ConsumerWidget {
  const _RecentItems();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(recentItemsProvider);
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: '최근 본 물품',
          action: '지우기',
          onAction: () => ref.read(recentItemsProvider.notifier).clear(),
        ),
        SizedBox(
          height: 204,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: Gap.page),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(width: Gap.l),
            itemBuilder: (_, i) => ItemTile(item: items[i]),
          ),
        ),
      ],
    );
  }
}

/// ItemTile 과 같은 모양의 자리(사진·이름·기관·요금)
class _TileSkeleton extends StatelessWidget {
  const _TileSkeleton();

  @override
  Widget build(BuildContext context) => const SizedBox(
        width: 148,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Skeleton(width: 148, height: 112, radius: Radii.small),
          SizedBox(height: Gap.m),
          Skeleton(width: 120, height: 16),
          SizedBox(height: Gap.s),
          Skeleton(width: 96, height: 12),
          SizedBox(height: Gap.m),
          Skeleton(width: 64, height: 14),
        ]),
      );
}

class _NearbyList extends ConsumerWidget {
  const _NearbyList({required this.origin});
  final Origin origin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(nearbyAllProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: '가까운 대여 물품',
          subtitle: '대여 가능 여부는 기관에 확인해 주세요',
          action: '더 보기',
          onAction: () => context.push('/search?sort=distance'),
        ),
        async.when(
          loading: () => const ListSkeleton(count: 4),
          error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(nearbyAllProvider), compact: true),
          data: (d) => (d == null || d.items.isEmpty)
              ? const MessageView(icon: Icons.inventory_2_outlined, title: '주변에 등록된 물품이 없어요', compact: true)
              : Column(children: [for (final it in d.items) ItemRow(item: it)]),
        ),
      ],
    );
  }
}

class _SourceFooter extends ConsumerWidget {
  const _SourceFooter();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(dataStatusProvider).value;
    final sample = ref.watch(isSampleModeProvider);
    final tt = Theme.of(context).textTheme;
    final text = sample
        ? '지금은 가상의 예시 데이터를 보여 주고 있어요'
        : '출처: 공유누리(행정안전부) · 마지막 갱신 ${formatSyncedAt(status?.lastSyncedAt)}';
    return Padding(
      padding: const EdgeInsets.fromLTRB(Gap.page, Gap.xxl, Gap.page, Gap.xxxl),
      child: Text(keepAll(text), style: tt.labelSmall?.copyWith(color: AppColors.textMuted)),
    );
  }
}
