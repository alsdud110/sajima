import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../features/category/categories.dart';
import '../config/env.dart';
import '../theme/tokens.dart';
import 'state_views.dart';

/// 공식 이미지가 없을 때 쓰는 카테고리 플레이스홀더 (실물 사진처럼 보이지 않게 아이콘만, 단일 중립색).
class CategoryArt extends StatelessWidget {
  const CategoryArt({super.key, required this.category, this.size = 72, this.height, this.radius = Radii.small});

  final String category;
  final double size;

  /// 지정하면 가로 [size] × 세로 [height] 띠로 그린다.
  final double? height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final c = AppCategory.of(category);
    final h = height ?? size;
    final short = size < h ? size : h;
    return Container(
      width: size,
      height: h,
      decoration: BoxDecoration(color: AppColors.tile, borderRadius: BorderRadius.circular(radius)),
      alignment: Alignment.center,
      child: Icon(c.icon, size: (short * 0.36).clamp(16, 40), color: AppColors.textMuted),
    );
  }
}

/// 물품 사진이 없을 때. 카테고리 아이콘을 쓰면 사진처럼 오해해서(복사기에 카메라 아이콘) 문구로 알린다.
class NoImage extends StatelessWidget {
  const NoImage({super.key, this.size = 72, this.height, this.radius = Radii.small});

  final double size;
  final double? height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final h = height ?? size;
    final short = size < h ? size : h;
    return Container(
      width: size,
      height: h,
      decoration: BoxDecoration(color: AppColors.tile, borderRadius: BorderRadius.circular(radius)),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(Gap.xs),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          '이미지 없음',
          style: TextStyle(fontSize: (short * 0.16).clamp(11, 14), color: AppColors.textMuted),
        ),
      ),
    );
  }
}

/// 원격 이미지 + 없거나 못 받으면 "이미지 없음".
class ItemThumb extends StatelessWidget {
  const ItemThumb({super.key, required this.url, required this.category, this.size = 72, this.height, this.radius = Radii.small});

  final String? url;
  final String category;
  final double size;
  final double? height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final fallback = NoImage(size: size, height: height, radius: radius);
    final u = url;
    if (u == null || !(u.startsWith('https://') || u.startsWith('http://'))) return fallback;
    final h = height ?? size;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: CachedNetworkImage(
        imageUrl: u,
        width: size,
        height: h,
        fit: BoxFit.cover,
        placeholder: (_, _) => Skeleton(width: size, height: h, radius: radius),
        errorWidget: (_, _, _) => fallback,
      ),
    );
  }
}

/// 시그니처: 인주 형광펜. 글자 아래쪽 절반에만 칠한다.
/// "무료"와 홈 헤드라인 한 단어에만 쓴다.
class HighlightText extends StatelessWidget {
  const HighlightText(this.text, {super.key, required this.style});
  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _MarkerPainter(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Gap.xxs),
        child: Text(text, style: style),
      ),
    );
  }
}

class _MarkerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final top = size.height * 0.52;
    final r = RRect.fromLTRBR(0, top, size.width, size.height * 0.94, const Radius.circular(2));
    canvas.drawRRect(r, Paint()..color = AppColors.accent);
  }

  @override
  bool shouldRepaint(_MarkerPainter oldDelegate) => false;
}

/// 요금 표시. 무료는 형광펜, 유료는 숫자만.
class FeeTag extends StatelessWidget {
  const FeeTag({super.key, required this.label, required this.isFree, this.large = false});

  final String label;
  final bool isFree;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final base = (large ? Theme.of(context).textTheme.titleMedium : Theme.of(context).textTheme.labelLarge)!;
    final style = base.copyWith(color: AppColors.text, fontWeight: FontWeight.w600, fontFeatures: tabular);
    return isFree ? HighlightText(label, style: style) : Text(label, style: style);
  }
}

class DistanceTag extends StatelessWidget {
  const DistanceTag({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) return const SizedBox.shrink();
    return Text(
      text,
      style: Theme.of(context).textTheme.labelMedium?.copyWith(color: AppColors.textSub, fontFeatures: tabular),
    );
  }
}

/// 섹션 제목 + 오른쪽 액션
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.subtitle, this.action, this.onAction});

  final String title;
  final String? subtitle;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Gap.page, Gap.xxxl, Gap.page - Gap.s, Gap.s),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: tt.titleLarge),
                if (subtitle != null) ...[
                  const SizedBox(height: Gap.xs),
                  Text(subtitle!, style: tt.bodySmall?.copyWith(fontFeatures: tabular)),
                ],
              ],
            ),
          ),
          if (action != null) TextButton(onPressed: onAction, child: Text(action!)),
        ],
      ),
    );
  }
}

/// "예시 데이터" 표시 — 예시 모드에서 모든 탭 상단에 보인다. 조용한 글자 + 점 하나.
class SampleBadge extends StatelessWidget {
  const SampleBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: '서버가 연결되지 않아 가상의 예시 데이터를 보여 주고 있어요',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 6, height: 6, decoration: const BoxDecoration(color: AppColors.warn, shape: BoxShape.circle)),
          const SizedBox(width: Gap.xs + Gap.xxs),
          Text(Env.preview ? '미리보기' : '예시 데이터', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.warn)),
        ],
      ),
    );
  }
}

/// 둥근 테두리 카드 (그림자 없이 선으로만 구분)
class LineCard extends StatelessWidget {
  const LineCard({super.key, required this.child, this.onTap, this.padding = const EdgeInsets.all(Gap.xl)});

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.card),
        side: const BorderSide(color: AppColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
    );
  }
}
