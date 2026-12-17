import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/keep_all.dart';
import '../../core/ui/motion.dart';
import '../../core/ui/text_anim.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../category/categories.dart';
import '../location/location_controller.dart';
import 'clustering.dart';
import 'map_pane.dart';
import 'place_sheet.dart';

const _defaultCenter = (37.5665, 126.9780); // 지역 미설정 시 서울시청
const _minLoadZoom = 9.0; // 메르카토르 줌 기준

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  final _map = MapPaneController();
  List<MapPlace> _places = const [];
  List<PlaceCluster> _clusters = const [];
  double _clusterZoom = -1;
  bool _loading = false;
  bool _moved = false;
  bool _tooWide = false;
  bool _listMode = false;
  Object? _error;
  bool _freeOnly = false;
  String? _category;
  (double, double) _center = _defaultCenter;
  int _req = 0;
  bool _emptyHintGone = false; // 빈 결과 안내는 잠깐만 보여 준다

  Future<void> _load() async {
    final view = _map.view;
    if (view == null) return;
    _center = (view.lat, view.lng);
    if (view.mercZoom < _minLoadZoom) {
      setState(() {
        _tooWide = true;
        _moved = false;
      });
      return;
    }
    final b = view.bounds;
    final id = ++_req;
    setState(() {
      _loading = true;
      _error = null;
      _moved = false;
      _tooWide = false;
    });
    try {
      final places = await ref.read(repositoryProvider).mapPlaces(
            b,
            category: _category,
            freeOnly: _freeOnly,
          );
      if (!mounted || id != _req) return;
      setState(() {
        _places = places;
        _loading = false;
        _emptyHintGone = false;
        _recluster(force: true);
      });
      if (places.isEmpty) {
        Future.delayed(const Duration(seconds: 4), () {
          if (mounted && id == _req) setState(() => _emptyHintGone = true);
        });
      }
    } catch (e) {
      if (!mounted || id != _req) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  /// 줌이 0.5 단위로 바뀔 때만 다시 묶는다 (지도 이동만으로는 결과가 같다).
  void _recluster({bool force = false}) {
    final view = _map.view;
    if (view == null) return;
    final bucket = (view.mercZoom * 2).round() / 2;
    if (!force && bucket == _clusterZoom) return;
    _clusterZoom = bucket;
    final scale = 256 * math.pow(2, bucket);
    _clusters = clusterPlaces(
      _places,
      project: (lat, lng) => mercator(lat, lng) * scale.toDouble(),
      zoom: bucket,
    );
  }

  /// 지도 엔진이 알려 준 새 화면. 사용자가 옮겼으면 "다시 찾기"를 띄우고, 줌이 바뀌었으면 다시 묶는다.
  void _onView(MapView view, {required bool byUser}) {
    final bucket = (view.mercZoom * 2).round() / 2;
    if ((byUser && !_moved) || bucket != _clusterZoom) {
      setState(() {
        if (byUser) _moved = true;
        _recluster();
      });
    }
  }

  void _onClusterTap(PlaceCluster c) {
    if (c.isSingle) {
      showPlaceSheet(context, c.members.first, category: _category, freeOnly: _freeOnly);
      return;
    }
    final view = _map.view;
    if (view == null) return;
    final size = MediaQuery.sizeOf(context);
    final target = fitZoom([for (final p in c.members) (p.latitude, p.longitude)], width: view.width, height: size.height * 0.6);
    // 엔진 줌 = 지금 엔진 줌 + (목표 메르카토르 줌 - 지금 메르카토르 줌). 최소 한 단계는 들어간다.
    final next = math.min(view.zoom + math.max(target - view.mercZoom, 1), 17.0);
    _map.moveTo(c.latitude, c.longitude, next);
  }

  void _zoom(double delta) {
    final view = _map.view;
    if (view == null) return;
    _map.moveTo(view.lat, view.lng, (view.zoom + delta).clamp(MapPane.minZoom, MapPane.maxZoom)); // 엔진이 줌 한계를 지킨다
    setState(() => _moved = true);
  }

  /// 현재 위치 모드면 GPS를 다시 읽는다. 저장된 좌표는 설정한 그 순간의 위치라 이동하면 어긋난다.
  Future<void> _locate(Origin o) async {
    if (o.source != OriginSource.gps) return _recenter(o);
    final r = await ref.read(originProvider.notifier).useCurrentLocation();
    if (!mounted) return;
    if (r != LocateResult.ok) showAppSnack(context, locateMessage(r));
    final now = ref.read(originProvider);
    if (now?.lat == o.lat && now?.lng == o.lng) _recenter(now); // 좌표가 바뀌었으면 ref.listen이 옮긴다
  }

  void _recenter(Origin? o) {
    if (o == null) return;
    _map.moveTo(o.lat, o.lng, 14).then((_) => _load());
  }

  Future<void> _pickCategory() async {
    final v = await showAppSheet<String>(
      context,
      (context) => SingleChildScrollView(
        child: Wrap(
          children: [
            for (final (id, label) in [('', '전체'), for (final c in AppCategory.values) (c.id, c.label)])
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: Gap.page),
                title: Text(label),
                trailing: (id.isEmpty ? _category == null : _category == id)
                    ? const Icon(Icons.check_rounded, color: AppColors.primary)
                    : null,
                onTap: () => Navigator.pop(context, id),
              ),
          ],
        ),
      ),
    );
    if (v == null || !mounted) return;
    setState(() => _category = v.isEmpty ? null : v);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final origin = ref.watch(originProvider);
    final sample = ref.watch(isSampleModeProvider);
    final tt = Theme.of(context).textTheme;
    ref.listen(originProvider, (prev, next) {
      if (next != null && (prev?.lat != next.lat || prev?.lng != next.lng)) _recenter(next);
    });

    return Scaffold(
      appBar: AppBar(
        title: Row(children: [
          const Text('지도'),
          if (_places.isNotEmpty) ...[
            const SizedBox(width: Gap.s),
            FlipText('${_places.length}곳', style: tt.labelLarge!.copyWith(color: AppColors.primary)),
          ],
          if (sample) ...[const SizedBox(width: Gap.m), const SampleBadge()],
        ]),
      ),
      body: Stack(
        children: [
          Offstage(
            offstage: _listMode,
            child: MapPane(
              controller: _map,
              initialLat: origin?.lat ?? _defaultCenter.$1,
              initialLng: origin?.lng ?? _defaultCenter.$2,
              initialZoom: 14,
              clusters: _clusters,
              origin: origin == null ? null : (origin.lat, origin.lng),
              onView: _onView,
              onReady: _load,
              onTap: _onClusterTap,
            ),
          ),
          if (_listMode) _PlaceList(places: _places, center: _center, origin: origin, category: _category, freeOnly: _freeOnly),

          // 상단 필터
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: SizedBox(
              height: 56,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: Gap.page, vertical: Gap.s),
                children: [
                  FilterChip(
                    selected: _freeOnly,
                    label: const Text('무료만'),
                    onSelected: (_) {
                      setState(() => _freeOnly = !_freeOnly);
                      _load();
                    },
                  ),
                  const SizedBox(width: Gap.s),
                  FilterChip(
                    selected: _category != null,
                    label: Text(_category == null ? '카테고리' : AppCategory.of(_category).label),
                    onSelected: (_) => _pickCategory(),
                  ),
                ],
              ),
            ),
          ),

          // 현재 위치 — 필터 줄 오른쪽 끝
          if (!_listMode && origin != null)
            Positioned(
              top: Gap.s,
              right: Gap.page,
              child: FloatingActionButton.small(
                heroTag: null,
                tooltip: origin.source == OriginSource.gps ? '현재 위치로' : '내 지역으로',
                backgroundColor: AppColors.surface,
                foregroundColor: AppColors.primary,
                elevation: 1,
                onPressed: () => _locate(origin),
                child: const Icon(Icons.my_location_rounded),
              ),
            ),

          // 확대·축소 — 오른쪽 아래, 안내 카드 위
          if (!_listMode)
            Positioned(
              right: Gap.page,
              bottom: 120,
              child: Material(
                color: AppColors.surface,
                elevation: 1,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.field)),
                clipBehavior: Clip.antiAlias,
                child: SizedBox(
                  width: 40,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: '확대',
                        color: AppColors.primary,
                        onPressed: () => _zoom(1),
                        icon: const Icon(Icons.add_rounded),
                      ),
                      const Divider(height: 1, color: AppColors.line),
                      IconButton(
                        tooltip: '축소',
                        color: AppColors.primary,
                        onPressed: () => _zoom(-1),
                        icon: const Icon(Icons.remove_rounded),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // 이 지역 재검색 / 상태
          if (!_listMode)
            Positioned(
              top: 60,
              left: 0,
              right: 0,
              child: Center(
                child: AnimatedSwitcher(
                  duration: Motion.fast,
                  child: _loading
                      ? const _Pill(key: ValueKey('loading'), icon: null, text: '찾는 중', loading: true)
                      : _moved || _tooWide
                          ? _Pill(
                              key: const ValueKey('again'),
                              icon: Icons.refresh_rounded,
                              text: _tooWide ? '지도를 조금 더 확대해 주세요' : '이 지역에서 다시 찾기',
                              onTap: _load,
                            )
                          : const SizedBox.shrink(key: ValueKey('none')),
                ),
              ),
            ),

          // 목록 ↔ 지도 — 탭바 바로 위 가운데. 지도에서는 찾은 곳 수를 같이 보여 준다(다시 찾으면 같이 바뀐다).
          if (_listMode || (_places.isNotEmpty && _error == null))
            Positioned(
              left: 0,
              right: 0,
              bottom: Gap.l,
              child: Center(
                child: _Pill(
                  icon: _listMode ? Icons.map_outlined : Icons.view_list_rounded,
                  text: _listMode ? '지도 보기' : '목록 ${_places.length}곳 보기',
                  onTap: () => setState(() => _listMode = !_listMode),
                ),
              ),
            ),

          if (!_listMode && _error != null)
            Positioned(
              left: Gap.page,
              right: Gap.page,
              bottom: Gap.xl,
              child: LineCard(child: ErrorView(error: _error!, onRetry: _load, compact: true)),
            )
          else if (!_listMode && !_loading && !_tooWide && _places.isEmpty && _req > 0 && !_moved && !_emptyHintGone)
            Positioned(
              left: Gap.page,
              right: Gap.page,
              bottom: Gap.xl,
              child: LineCard(
                child: Text(
                  _freeOnly || _category != null
                      ? '이 영역에는 조건에 맞는 물품이 없어요.\n필터를 바꾸거나 지도를 옮겨 보세요.'
                      : '이 영역에는 공유누리에 등록된 물품이 없어요.\n지도를 옮겨 보세요.',
                  style: tt.bodySmall,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({super.key, required this.icon, required this.text, this.onTap, this.loading = false});
  final IconData? icon;
  final String text;
  final VoidCallback? onTap;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.text,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.l, vertical: Gap.m - Gap.xxs),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (loading) ...[const LinearSpinner(size: 14, color: AppColors.accent), const SizedBox(width: Gap.s)],
            if (icon != null) ...[Icon(icon, size: 16, color: AppColors.accent), const SizedBox(width: Gap.s)],
            loading
                ? ShimmerText(text, style: Theme.of(context).textTheme.labelMedium!.copyWith(color: Colors.white))
                : Text(text, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Colors.white)),
          ]),
        ),
      ),
    );
  }
}

class _PlaceList extends StatelessWidget {
  const _PlaceList({required this.places, required this.center, required this.origin, this.category, this.freeOnly = false});

  final List<MapPlace> places;
  final (double, double) center;
  final Origin? origin;
  final String? category;
  final bool freeOnly;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final refLat = origin?.lat ?? center.$1;
    final refLng = origin?.lng ?? center.$2;
    final sorted = [...places]
      ..sort((a, b) => distanceMeters(refLat, refLng, a.latitude, a.longitude)
          .compareTo(distanceMeters(refLat, refLng, b.latitude, b.longitude)));
    if (sorted.isEmpty) {
      return const MessageView(
        icon: Icons.map_outlined,
        title: '지도 영역 안에 물품이 없어요',
        body: '지도 보기에서 영역을 옮긴 뒤 다시 찾아 주세요',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.only(top: 64, bottom: 88), // 아래 "지도 보기" 버튼에 가리지 않게
      itemCount: sorted.length + 1,
      separatorBuilder: (_, _) => const Divider(indent: Gap.page, endIndent: Gap.page),
      itemBuilder: (context, i) {
        if (i == sorted.length) {
          return Padding(
            padding: const EdgeInsets.all(Gap.xl),
            child: Text(keepAll('좌표가 없는 물품은 지도와 이 목록에 나오지 않아요.\n검색으로 찾을 수 있어요.'),
                textAlign: TextAlign.center, style: tt.labelSmall?.copyWith(color: AppColors.textMuted)),
          );
        }
        final p = sorted[i];
        final d = distanceMeters(refLat, refLng, p.latitude, p.longitude);
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: Gap.page, vertical: 4),
          leading: CategoryArt(category: p.topCategory, size: 48, radius: 12),
          title: Text(p.institutionName ?? '기관 정보 없음', style: tt.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text('물품 ${p.itemCount}개 · 무료 ${p.freeCount}개', style: tt.bodySmall),
          trailing: DistanceTag(text: formatDistance(d)),
          onTap: () => showPlaceSheet(context, p, category: category, freeOnly: freeOnly),
        );
      },
    );
  }
}
