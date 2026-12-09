import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/links.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/motion.dart';
import '../../core/widgets/item_card.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models.dart';
import '../../data/providers.dart';

typedef _PlaceArgs = ({String placeKey, String? category, bool freeOnly});

final _placeItemsProvider = FutureProvider.autoDispose.family<List<RentalItem>, _PlaceArgs>(
  (ref, a) => ref.watch(repositoryProvider).placeItems(a.placeKey, category: a.category, freeOnly: a.freeOnly),
);

Future<void> showPlaceSheet(BuildContext context, MapPlace place, {String? category, bool freeOnly = false}) =>
    showAppSheet<void>(
      context,
      (c) => SizedBox(
        height: MediaQuery.sizeOf(c).height * 0.6,
        child: _PlaceSheet(place: place, category: category, freeOnly: freeOnly),
      ),
    );

class _PlaceSheet extends ConsumerWidget {
  const _PlaceSheet({required this.place, this.category, this.freeOnly = false});

  final MapPlace place;
  final String? category;
  final bool freeOnly;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tt = Theme.of(context).textTheme;
    final args = (placeKey: place.placeKey, category: category, freeOnly: freeOnly);
    final async = ref.watch(_placeItemsProvider(args));
    final dir = directionsUrl(name: place.institutionName ?? '대여 장소', lat: place.latitude, lng: place.longitude);

    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Gap.page, 0, Gap.page, Gap.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(place.institutionName ?? '기관 정보 없음', style: tt.titleLarge),
              if (place.address != null) ...[
                const SizedBox(height: 4),
                Text(place.address!, style: tt.bodySmall),
              ],
              const SizedBox(height: Gap.m),
              Row(children: [
                Text('물품 ${place.itemCount}개', style: tt.labelLarge),
                const SizedBox(width: Gap.s),
                Text('무료 ${place.freeCount}개', style: tt.labelLarge?.copyWith(color: AppColors.primary)),
                const Spacer(),
                if (dir != null)
                  OutlinedButton.icon(
                    onPressed: () => openDirections(context, dir, lat: place.latitude, lng: place.longitude),
                    style: OutlinedButton.styleFrom(minimumSize: const Size(0, 40)),
                    icon: const Icon(Icons.directions_rounded, size: 18),
                    label: const Text('길찾기'),
                  ),
              ]),
            ],
          ),
        ),
        const Divider(),
        async.when(
          loading: () => const ListSkeleton(count: 3),
          error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(_placeItemsProvider(args)), compact: true),
          data: (items) => items.isEmpty
              ? const MessageView(icon: Icons.inventory_2_outlined, title: '조건에 맞는 물품이 없어요', compact: true)
              : Column(children: [for (final it in items) ItemRow(item: it)]),
        ),
      ],
    );
  }
}
