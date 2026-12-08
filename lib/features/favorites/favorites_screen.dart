import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/tokens.dart';
import '../../core/ui/motion.dart';
import '../../core/ui/text_anim.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/item_card.dart';
import '../../core/widgets/state_views.dart';
import '../../data/providers.dart';
import 'favorites_controller.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(favoritesProvider);
    final sample = ref.watch(isSampleModeProvider);
    final tt = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(children: [
          const Text('찜'),
          if (sample) ...[const SizedBox(width: Gap.s), const SampleBadge()],
        ]),
      ),
      body: list.isEmpty
          ? MessageView(
              icon: Icons.favorite_border_rounded,
              title: '아직 찜한 물품이 없어요',
              body: '마음에 드는 물품의 하트를 누르면 여기에 모여요.\n로그인 없이 이 기기에만 저장돼요.',
              actionLabel: '물품 찾아보기',
              onAction: () => context.push('/search'),
            )
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 40),
              itemCount: list.length + 1,
              itemBuilder: (context, i) {
                if (i == 0) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(Gap.page, Gap.s, Gap.page, Gap.s),
                    child: Row(children: [
                      CountUpText(value: list.length, style: tt.bodySmall!.copyWith(color: AppColors.text)),
                      Text('개 · 이 기기에 저장됨', style: tt.bodySmall),
                    ]),
                  );
                }
                final entry = list[i - 1];
                return Dismissible(
                  key: ValueKey(entry.item.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: AppColors.warnSoft,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: Gap.xl),
                    child: const Icon(Icons.delete_outline_rounded, color: AppColors.warn),
                  ),
                  onDismissed: (_) {
                    ref.read(favoritesProvider.notifier).remove(entry.item.id);
                    // 스낵바는 버튼 없이 짧게 (모션 규칙)
                    showAppSnack(context, '찜을 해제했어요');
                  },
                  child: ItemRow(
                    item: entry.item,
                    trailing: IconButton(
                      tooltip: '찜 해제',
                      icon: const Icon(Icons.favorite_rounded, color: AppColors.primary),
                      onPressed: () {
                        ref.read(favoritesProvider.notifier).remove(entry.item.id);
                        showAppSnack(context, '찜을 해제했어요');
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }
}
