import 'package:flutter/material.dart';

import '../../data/repository.dart';
import '../theme/tokens.dart';

/// 스켈레톤 (부드럽게 깜빡임)
class Skeleton extends StatefulWidget {
  const Skeleton({super.key, this.width, this.height = 14, this.radius = 8});
  final double? width;
  final double height;
  final double radius;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
    ..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(begin: 0.55, end: 1.0).animate(_c),
      child: Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(color: AppColors.skeleton, borderRadius: BorderRadius.circular(widget.radius)),
      ),
    );
  }
}

class ItemRowSkeleton extends StatelessWidget {
  const ItemRowSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: Gap.page, vertical: Gap.l),
      child: Row(
        children: [
          Skeleton(width: 64, height: 64, radius: Radii.small),
          SizedBox(width: Gap.l),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Skeleton(width: 160, height: 16),
                SizedBox(height: Gap.s),
                Skeleton(width: 112, height: 12),
                SizedBox(height: Gap.s),
                Skeleton(width: 70, height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ListSkeleton extends StatelessWidget {
  const ListSkeleton({super.key, this.count = 5});
  final int count;

  @override
  Widget build(BuildContext context) => Column(children: List.generate(count, (_) => const ItemRowSkeleton()));
}

/// 빈 화면 / 결과 없음 / 오류 공통 레이아웃
class MessageView extends StatelessWidget {
  const MessageView({
    super.key,
    required this.icon,
    required this.title,
    this.body,
    this.actionLabel,
    this.onAction,
    this.secondaryLabel,
    this.onSecondary,
    this.compact = false,
  });

  final IconData icon;
  final String title;
  final String? body;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: Gap.xxl, vertical: compact ? Gap.xl : 56),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.textMuted, size: 28),
            const SizedBox(height: Gap.m),
            Text(title, style: tt.titleMedium, textAlign: TextAlign.center),
            if (body != null) ...[
              const SizedBox(height: Gap.s),
              Text(body!, style: tt.bodySmall, textAlign: TextAlign.center),
            ],
            if (actionLabel != null) ...[
              const SizedBox(height: Gap.xl),
              FilledButton(
                onPressed: onAction,
                style: FilledButton.styleFrom(minimumSize: const Size(160, 48)),
                child: Text(actionLabel!),
              ),
            ],
            if (secondaryLabel != null) ...[
              const SizedBox(height: Gap.s),
              TextButton(onPressed: onSecondary, child: Text(secondaryLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.onRetry, this.compact = false});
  final Object error;
  final VoidCallback onRetry;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    // AppException 이 아닌 예외는 내부 정보일 수 있어 일반 문구로 대체
    final e = error;
    final safe = e is AppException ? e.message : '잠시 후 다시 시도해 주세요';
    return MessageView(
      icon: Icons.wifi_off_rounded,
      title: '정보를 불러오지 못했어요',
      body: safe,
      actionLabel: '다시 시도',
      onAction: onRetry,
      compact: compact,
    );
  }
}
