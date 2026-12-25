import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/format.dart';
import '../../core/links.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/state_views.dart';
import '../../core/ui/keep_all.dart';
import '../../core/ui/motion.dart';
import '../../core/ui/text_anim.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../category/categories.dart';
import '../favorites/favorites_controller.dart';
import '../location/location_controller.dart';

class DetailScreen extends ConsumerWidget {
  const DetailScreen({super.key, required this.id, this.preview});

  final String id;

  /// 목록에서 넘어온 요약 — 상세를 받는 동안 먼저 보여 준다.
  final RentalItem? preview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(itemDetailProvider(id));
    return async.when(
      loading: () => _Scaffold(id: id, summary: preview, child: _Loading(preview: preview)),
      error: (e, _) => _Scaffold(
        id: id,
        summary: preview,
        child: ErrorView(error: e, onRetry: () => ref.invalidate(itemDetailProvider(id))),
      ),
      data: (d) => d == null
          ? _Scaffold(
              id: id,
              summary: preview,
              child: const MessageView(
                icon: Icons.inventory_2_outlined,
                title: '더 이상 공개되지 않는 물품이에요',
                body: '기관에서 공유를 끝냈거나 정보가 바뀌었을 수 있어요',
              ),
            )
          : _Scaffold(id: id, summary: d.toSummary(), detail: d, child: _Body(d: d, animateTitle: preview == null)),
    );
  }
}

class _Scaffold extends ConsumerWidget {
  const _Scaffold({required this.id, required this.child, this.summary, this.detail});

  final String id;
  final Widget child;
  final RentalItem? summary;
  final ItemDetail? detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fav = ref.watch(isFavoriteProvider(id));
    final sample = ref.watch(isSampleModeProvider);
    final d = detail;
    return Scaffold(
      appBar: AppBar(
        title: sample ? const SampleBadge() : null,
        actions: [
          if (d != null)
            IconButton(
              tooltip: '공유',
              icon: const Icon(Icons.ios_share_rounded),
              onPressed: () => SharePlus.instance.share(ShareParams(
                text: '${d.name} — ${formatFee(isFree: d.isFree, fee: d.rentalFee)}'
                    '${d.institutionName != null ? ' · ${d.institutionName}' : ''}\n'
                    '${d.reservationUrl ?? d.sourceUrl}\n\n사지마 · 사지 말고, 빌려 쓰세요.',
              )),
            ),
          if (summary != null)
            IconButton(
              tooltip: fav ? '찜 해제' : '찜하기',
              // 좋아요: 스프링으로 톡 튐
              icon: SpringPop(
                active: fav,
                child: Icon(fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    color: fav ? AppColors.heart : AppColors.text),
              ),
              onPressed: () {
                final saved = ref.read(favoritesProvider.notifier).toggle(summary!);
                showAppSnack(context, saved ? '찜 목록에 담았어요' : '찜을 해제했어요');
              },
            ),
          const SizedBox(width: Gap.xs),
        ],
      ),
      body: child,
      bottomNavigationBar: d == null ? null : _BottomActions(d: d),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading({this.preview});
  final RentalItem? preview;

  @override
  Widget build(BuildContext context) {
    // 실제 상세(_Body)와 같은 자리·크기로 그려서, 다 받아지면 그 자리에 그대로 내용이 들어온다.
    final p = preview;
    final tt = Theme.of(context).textTheme;
    final hasImage = p == null || p.imageUrl != null;
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(Gap.page, Gap.xs, Gap.page, Gap.xxxl),
      children: [
        if (hasImage) ...[
          // 목록에서 받아 둔 사진은 바로 보여 준다(캐시라 즉시 뜬다). 상세가 와도 같은 자리라 바뀌는 게 안 보인다.
          LayoutBuilder(
            builder: (context, c) => p?.imageUrl != null
                ? ItemThumb(url: p!.imageUrl, category: p.category, size: c.maxWidth, height: c.maxWidth * 0.62, radius: Radii.card)
                : Skeleton(height: c.maxWidth * 0.62, radius: Radii.card),
          ),
          const SizedBox(height: Gap.xl),
        ],
        const Skeleton(width: 96, height: 16), // 카테고리
        const SizedBox(height: Gap.s),
        if (p != null) Text(p.name, style: tt.headlineSmall) else const Skeleton(width: 220, height: 28),
        const SizedBox(height: Gap.xs),
        if (p?.institutionName != null)
          Text(p!.institutionName!, style: tt.bodyMedium?.copyWith(color: AppColors.textSub))
        else
          const Skeleton(width: 160, height: 18),
        const SizedBox(height: AppSpace.xl),
        const Skeleton(height: 188, radius: Radii.card), // 대여 꼬리표
        const SizedBox(height: Gap.xxl),
        const Skeleton(width: 72, height: 18), // 이용 정보
        const SizedBox(height: Gap.m),
        for (final w in const [220.0, 180.0, 200.0]) ...[
          Skeleton(width: w, height: 14),
          const SizedBox(height: Gap.m),
        ],
      ],
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.d, this.animateTitle = true});
  final ItemDetail d;

  /// 목록에서 들어오면 제목이 로딩 화면에 이미 떠 있다. 다시 흐려졌다 나타나면 끊겨 보여서 생략한다.
  final bool animateTitle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tt = Theme.of(context).textTheme;
    final origin = ref.watch(originProvider);
    final cat = AppCategory.of(d.category);
    final dist = origin != null && d.hasCoords ? distanceMeters(origin.lat, origin.lng, d.latitude!, d.longitude!) : null;
    final directions = directionsUrl(name: d.institutionName ?? d.name, lat: d.latitude, lng: d.longitude, address: d.address);

    // 공유누리 API 에는 대여 기간·대상·운영 시간이 없다(전화도 설명 글에서 찾은 경우만). 있는 것만 보여 주고 나머지는 한 줄로.
    final info = [
      ('대여 기간', d.rentalPeriod, null),
      ('이용 대상', d.eligibility, null),
      ('운영 시간', d.operatingHours, null),
      ('문의 전화', d.phone, telUrl(d.phone)),
    ];
    final known = info.where((e) => e.$2 != null && e.$2!.isNotEmpty).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(Gap.page, Gap.xs, Gap.page, Gap.xxxl),
      children: [
        // 기관 사진이 있을 때만 크게 보여 준다. 없으면 자리를 차지하지 않는다.
        if (d.imageUrl != null) ...[
          Semantics(
            button: true,
            label: '사진 크게 보기',
            child: GestureDetector(
              onTap: () => _ImageViewer.open(context, d.imageUrl!),
              child: LayoutBuilder(
                builder: (context, c) =>
                    ItemThumb(url: d.imageUrl, category: d.category, size: c.maxWidth, height: c.maxWidth * 0.62, radius: Radii.card),
              ),
            ),
          ),
          const SizedBox(height: Gap.xl),
        ],
        Row(children: [
          Icon(cat.icon, size: 16, color: AppColors.primary),
          const SizedBox(width: Gap.xs + Gap.xxs),
          Text(cat.label, style: tt.labelMedium?.copyWith(color: AppColors.primary)),
          if (d.originalCategory != null) ...[
            const SizedBox(width: Gap.s),
            Flexible(
              child: Text('원본 분류 ${d.originalCategory}', style: tt.labelSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ],
        ]),
        const SizedBox(height: Gap.s),
        if (animateTitle)
          BlurInText(keepAll(d.name), key: ValueKey(d.name), style: tt.headlineSmall!)
        else
          Text(keepAll(d.name), style: tt.headlineSmall),
        if (d.institutionName != null) ...[
          const SizedBox(height: Gap.xs),
          Text(d.institutionName!, style: tt.bodyMedium?.copyWith(color: AppColors.textSub)),
        ],
        const SizedBox(height: AppSpace.xl),

        // 한 순간: 대여 꼬리표
        _RentalTag(d: d),

        // 이용 정보
        const SizedBox(height: Gap.xxl),
        Text('이용 정보', style: tt.titleSmall),
        const SizedBox(height: Gap.xs),
        for (final (label, value, tel) in known)
          _KV(label: label, value: value, onTap: tel == null ? null : () => openExternal(context, tel)),
        if (known.length < info.length)
          Padding(
            padding: EdgeInsets.only(top: known.isEmpty ? Gap.xs : Gap.m),
            child: Text(keepAll('대여 기간·이용 시간 같은 조건은 기관에 문의해요'), style: tt.bodySmall),
          ),

        // 위치
        const SizedBox(height: Gap.xxl),
        const Divider(),
        const SizedBox(height: Gap.xl),
        Row(children: [
          Text('위치', style: tt.titleSmall),
          const Spacer(),
          if (dist != null) DistanceTag(text: formatDistance(dist)),
        ]),
        const SizedBox(height: Gap.s),
        Text(keepAll(d.address ?? '주소 정보가 없어요.\n기관에 문의해 주세요'), style: tt.bodyMedium),
        if (!d.hasCoords && d.address != null)
          Padding(
            padding: const EdgeInsets.only(top: Gap.xs),
            child: Text(keepAll('좌표가 없어 지도와 거리 계산에서는 빠져 있어요'), style: tt.labelSmall),
          ),
        if (directions != null || d.address != null) ...[
          const SizedBox(height: Gap.m),
          Wrap(spacing: Gap.s, runSpacing: Gap.s, children: [
            if (directions != null)
              OutlinedButton.icon(
                onPressed: () => openDirections(context, directions, lat: d.latitude, lng: d.longitude),
                icon: const Icon(Icons.directions_outlined, size: 18),
                label: const Text('길찾기'),
              ),
            if (d.address != null)
              OutlinedButton.icon(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: d.address!));
                  if (context.mounted) showAppSnack(context, '주소를 복사했어요');
                },
                icon: const Icon(Icons.copy_outlined, size: 18),
                label: const Text('주소 복사'),
              ),
          ]),
        ],

        for (final (title, text) in [('물품 소개', d.description), ('이용 시 주의사항', d.caution), ('사용 용도', d.usagePurpose)])
          if (text != null && text.isNotEmpty) ...[
            const SizedBox(height: Gap.xxl),
            Text(title, style: tt.titleSmall),
            const SizedBox(height: Gap.s),
            // 평문으로만 표시 (HTML 렌더링하지 않음). 복사돼 검색창에 붙으면 stripKeepAll 로 걸러진다
            SelectableText(keepAll(text), style: tt.bodyMedium?.copyWith(color: AppColors.textSub)),
          ],

        const SizedBox(height: Gap.xxl),
        const Divider(),
        const SizedBox(height: Gap.m),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text('출처 공유누리(행정안전부)', style: tt.labelSmall),
            TextButton(onPressed: () => openExternal(context, d.sourceUrl), child: const Text('원본 보기')),
          ],
        ),
        Text(
          [
            if (d.sourceUpdatedAt != null) '기관 정보 수정일 ${formatDate(d.sourceUpdatedAt)}',
            '사지마 갱신 ${formatSyncedAt(d.syncedAt)}',
          ].join(' · '),
          style: tt.labelSmall?.copyWith(color: AppColors.textMuted, fontFeatures: tabular),
        ),
      ],
    );
  }
}

/// 대여 꼬리표 — 주민센터 물품에 다는 종이 꼬리표처럼: 끈 구멍, 절취선, 아래에 확인 사항.
class _RentalTag extends StatelessWidget {
  const _RentalTag({required this.d});
  final ItemDetail d;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final fee = formatFee(isFree: d.isFree, fee: d.rentalFee);
    // 보증금은 API 에 없다. 설명 글에 언급이 있을 때만 줄을 보여 준다.
    final deposit = d.deposit != null
        ? formatWon(d.deposit!)
        : d.hasDepositHint
            ? '있음 · 아래 설명 참고'
            : null;
    return Semantics(
      container: true,
      label: '대여 정보',
      child: CustomPaint(
        painter: _TagPainter(),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpace.xl, AppSpace.xl, AppSpace.xl, Gap.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const SizedBox(width: Gap.xl), // 끈 구멍 자리
                  Text('대여료', style: tt.labelMedium?.copyWith(color: AppColors.textSub)),
                  const Spacer(),
                  Text('공유누리 등록 정보', style: tt.labelSmall?.copyWith(color: AppColors.textMuted)),
                ],
              ),
              const SizedBox(height: Gap.m),
              FeeTag(label: fee, isFree: d.isFree == true, large: true).scaled(context),
              if (d.isFree != true && d.rentalFee != null && !d.feeVerified)
                Padding(
                  padding: const EdgeInsets.only(top: Gap.xs),
                  child: Text(keepAll('금액 기준(1일·1회)은 기관에 확인해 주세요'), style: tt.labelSmall),
                ),
              const SizedBox(height: Gap.xl),
              const _Perforation(),
              const SizedBox(height: Gap.l),
              if (deposit != null) _KV(label: '보증금', value: deposit, emphasize: true, dense: true),
              _KV(
                label: '대여 가능 여부',
                value: d.usePossible == false ? '현재 개방 중지' : '기관 확인 필요',
                hint: d.usePossible == false ? null : '실시간 재고는 제공되지 않아요',
                dense: true,
                underline: d.usePossible != false, // 꼭 확인할 문구 하나에만 밑줄이 그려진다
              ),
            ],
          ),
        ),
      ),
    );
  }
}

extension on FeeTag {
  /// 꼬리표 안에서는 요금을 크게.
  Widget scaled(BuildContext context) {
    final style = Theme.of(context).textTheme.headlineSmall!.copyWith(fontFeatures: tabular);
    return isFree ? HighlightText(label, style: style) : Text(label, style: style);
  }
}

/// 꼬리표 외곽(가는 선) + 왼쪽 위 끈 구멍.
class _TagPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rr = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(Radii.card));
    canvas.drawRRect(rr, Paint()..color = AppColors.surface);
    canvas.drawRRect(
      rr.deflate(0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = AppColors.lineStrong,
    );
    const hole = Offset(AppSpace.xl + 6, AppSpace.xl + 9);
    canvas.drawCircle(hole, 6, Paint()..color = AppColors.bg);
    canvas.drawCircle(
      hole,
      6,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = AppColors.lineStrong,
    );
  }

  @override
  bool shouldRepaint(_TagPainter oldDelegate) => false;
}

/// 절취선
class _Perforation extends StatelessWidget {
  const _Perforation();

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 1,
        width: double.infinity,
        child: CustomPaint(painter: _DashPainter()),
      );
}

class _DashPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = AppColors.lineStrong
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 8) {
      canvas.drawLine(Offset(x, 0), Offset((x + 4).clamp(0, size.width), 0), p);
    }
  }

  @override
  bool shouldRepaint(_DashPainter oldDelegate) => false;
}

class _KV extends StatelessWidget {
  const _KV({
    required this.label,
    required this.value,
    this.hint,
    this.emphasize = false,
    this.onTap,
    this.dense = false,
    this.underline = false,
  });

  final String label;
  final String? value;
  final String? hint;
  final bool emphasize;
  final VoidCallback? onTap;
  final bool dense;
  final bool underline;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final style = tt.titleSmall!.copyWith(
      color: emphasize ? AppColors.warn : (onTap != null ? AppColors.primary : AppColors.text),
      decoration: onTap != null ? TextDecoration.underline : null,
      fontFeatures: tabular,
    );
    final Widget v = underline
        ? UnderlineDraw(value ?? '', style: style, color: AppColors.primary, textAlign: TextAlign.right)
        : Text(value ?? '', textAlign: TextAlign.right, style: style);
    return Container(
      padding: EdgeInsets.symmetric(vertical: dense ? Gap.xs + Gap.xxs : Gap.m),
      decoration: dense ? null : const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.line))),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 96, child: Text(keepAll(label), style: tt.bodySmall)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                onTap == null ? v : InkWell(onTap: onTap, child: v),
                if (hint != null) Text(keepAll(hint!), style: tt.labelSmall?.copyWith(color: AppColors.textMuted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomActions extends StatelessWidget {
  const _BottomActions({required this.d});
  final ItemDetail d;

  @override
  Widget build(BuildContext context) {
    final official = d.reservationUrl;
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(Gap.page, Gap.m, Gap.page, Gap.m),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.line)),
        ),
        child: Row(
          children: [
            if (telUrl(d.phone) != null) ...[
              OutlinedButton(
                onPressed: () => openExternal(context, telUrl(d.phone)),
                style: OutlinedButton.styleFrom(minimumSize: const Size(56, 52), padding: EdgeInsets.zero),
                child: const Icon(Icons.call_outlined),
              ),
              const SizedBox(width: Gap.s),
            ],
            Expanded(
              child: FilledButton(
                onPressed: () => openExternal(context, official ?? d.sourceUrl),
                child: Text(official != null ? '기관 예약 페이지로 가기' : '공유누리에서 예약하기'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 사진 전체 보기: 잘리지 않게 contain, 두 손가락으로 확대, 탭하면 닫힌다.
class _ImageViewer extends StatelessWidget {
  const _ImageViewer({required this.url});
  final String url;

  static void open(BuildContext context, String url) => Navigator.of(context, rootNavigator: true).push(
        PageRouteBuilder<void>(
          opaque: false,
          transitionDuration: Motion.fast,
          reverseTransitionDuration: Motion.fast,
          pageBuilder: (_, _, _) => _ImageViewer(url: url),
          transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ink,
      body: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: InteractiveViewer(
                maxScale: 4,
                child: Center(
                  child: CachedNetworkImage(
                    imageUrl: url,
                    fit: BoxFit.contain,
                    placeholder: (_, _) => const LinearSpinner(color: Colors.white),
                    errorWidget: (_, _, _) => const Icon(Icons.broken_image_outlined, color: Colors.white),
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: IconButton(
                tooltip: '닫기',
                color: Colors.white,
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
