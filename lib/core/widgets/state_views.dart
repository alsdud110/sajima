import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../data/repository.dart';
import '../theme/tokens.dart';
import '../ui/keep_all.dart';

/// 스켈레톤: 실제 화면 모양의 회색 자리 + 왼쪽에서 오른쪽으로 지나가는 옅은 빛(인스타·페이스북식).
/// 빛의 위치는 화면 좌표와 시계로 정해서, 한 화면의 여러 상자가 한 줄기 빛처럼 같이 지나간다.
/// (디자인 규칙의 "그라데이션 금지"는 장식용이다. 로딩 빛은 사용자 지정 예외.)
class Skeleton extends StatefulWidget {
  const Skeleton({super.key, this.width, this.height = 14, this.radius = 8});
  final double? width;
  final double height;
  final double radius;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton> with SingleTickerProviderStateMixin {
  static const _periodMs = 1400;
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: _periodMs),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.sizeOf(context).width;
    return SizedBox(
      width: widget.width,
      height: widget.height,
      // 너비가 없으면 예전 Container 처럼 가능한 만큼 채운다(제한이 없으면 0).
      child: LimitedBox(
        maxWidth: 0,
        maxHeight: 0,
        child: ConstrainedBox(
          constraints: const BoxConstraints.expand(),
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final box = context.findRenderObject() as RenderBox?;
              final x = box != null && box.attached && box.hasSize ? box.localToGlobal(Offset.zero).dx : 0.0;
              final t = (DateTime.now().millisecondsSinceEpoch % _periodMs) / _periodMs;
              return CustomPaint(
                painter: _ShimmerPainter(t: t, globalX: x, screenW: screenW, radius: widget.radius),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ShimmerPainter extends CustomPainter {
  _ShimmerPainter({required this.t, required this.globalX, required this.screenW, required this.radius});
  final double t;
  final double globalX;
  final double screenW;
  final double radius;

  static final _hi = Color.lerp(AppColors.skeleton, AppColors.surface, 0.65)!;

  @override
  void paint(Canvas canvas, Size size) {
    final band = screenW * 0.5;
    final cx = -band + t * (screenW + band * 2) - globalX; // 이 상자 기준 빛의 중심
    final paint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(cx - band / 2, 0),
        Offset(cx + band / 2, 0),
        [AppColors.skeleton, _hi, AppColors.skeleton],
        [0, 0.5, 1],
      );
    canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)), paint);
  }

  @override
  bool shouldRepaint(_ShimmerPainter old) => old.t != t || old.globalX != globalX;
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
  // 자리가 모자라도 넘치지 않게(로딩 중 노란 줄무늬) 스크롤 없는 스크롤뷰로 잘라 보인다.
  Widget build(BuildContext context) => SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(children: List.generate(count, (_) => const ItemRowSkeleton())),
      );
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
            Text(keepAll(title), style: tt.titleMedium, textAlign: TextAlign.center),
            if (body != null) ...[
              const SizedBox(height: Gap.s),
              Text(keepAll(body!), style: tt.bodySmall, textAlign: TextAlign.center),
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
