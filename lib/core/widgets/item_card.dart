import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/models.dart';
import '../../features/home/recent_items.dart';
import '../format.dart';
import '../theme/tokens.dart';
import '../ui/keep_all.dart';
import 'common.dart';

void openItem(BuildContext context, RentalItem item) {
  ProviderScope.containerOf(context, listen: false).read(recentItemsProvider.notifier).add(item);
  context.push('/item/${item.id}', extra: item);
}

/// 목록 한 줄 카드
class ItemRow extends StatelessWidget {
  const ItemRow({super.key, required this.item, this.trailing});

  final RentalItem item;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final fee = formatFee(isFree: item.isFree, fee: item.rentalFee);
    final place = [item.institutionName, item.sigungu].whereType<String>().join(' · ');
    return InkWell(
      onTap: () => openItem(context, item),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: Gap.l),
        margin: const EdgeInsets.symmetric(horizontal: Gap.page),
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.line))),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ItemThumb(url: item.imageUrl, category: item.category, size: 64),
            const SizedBox(width: Gap.l),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(keepAll(item.name), style: tt.titleSmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                  if (place.isNotEmpty) ...[
                    const SizedBox(height: Gap.xs),
                    Text(place, style: tt.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                  const SizedBox(height: Gap.s),
                  Wrap(
                    spacing: Gap.m,
                    runSpacing: Gap.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      FeeTag(label: fee, isFree: item.isFree == true),
                      if (item.distanceM != null) DistanceTag(text: formatDistance(item.distanceM)),
                      if (item.hasDepositHint)
                        Text('보증금 있음', style: tt.labelSmall?.copyWith(color: AppColors.warn)),
                    ],
                  ),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

/// 가로 스크롤용 세로 카드 (홈 "내 주변 무료")
class ItemTile extends StatelessWidget {
  const ItemTile({super.key, required this.item, this.width = 148});

  final RentalItem item;
  final double width;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return SizedBox(
      width: width,
      child: InkWell(
        borderRadius: BorderRadius.circular(Radii.small),
        onTap: () => openItem(context, item),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ItemThumb(url: item.imageUrl, category: item.category, size: width, height: width * 0.75, radius: Radii.small),
            const SizedBox(height: Gap.m),
            Text(keepAll(item.name), style: tt.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: Gap.xxs),
            Text(item.institutionName ?? '', style: tt.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: Gap.s),
            Row(
              children: [
                FeeTag(label: formatFee(isFree: item.isFree, fee: item.rentalFee), isFree: item.isFree == true),
                const SizedBox(width: Gap.s),
                if (item.distanceM != null) Flexible(child: DistanceTag(text: formatDistance(item.distanceM))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
