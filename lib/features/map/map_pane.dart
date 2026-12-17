import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart' as fm;
import 'package:kakao_maps_flutter/kakao_maps_flutter.dart' as km;
import 'package:latlong2/latlong.dart' as ll;

import '../../core/config/env.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/keep_all.dart';
import '../../data/models.dart';
import 'clustering.dart';

/// 지도 엔진(카카오맵 / 타일 지도)과 화면 사이의 약속.
/// 화면은 [MapView] 만 보고, 이동은 [MapPaneController.moveTo] 로만 한다.
class MapView {
  const MapView({required this.lat, required this.lng, required this.zoom, required this.bounds, required this.width});
  final double lat;
  final double lng;

  /// 엔진 고유 줌 (이동할 때 그대로 돌려준다)
  final double zoom;
  final GeoBounds bounds;

  /// 지도 폭 (논리 px)
  final double width;

  /// 엔진과 무관한 256px 타일 기준 줌 (클러스터링·화면 맞춤용)
  double get mercZoom => mercatorZoom(bounds, width);
}

class MapPaneController {
  Future<void> Function(double lat, double lng, double zoom)? _move;
  MapView? view;

  Future<void> moveTo(double lat, double lng, double zoom) => _move?.call(lat, lng, zoom) ?? Future.value();
}

typedef MapViewCallback = void Function(MapView view, {required bool byUser});

/// 키가 있으면 카카오맵, 없으면(예시 모드·테스트) 타일 지도.
class MapPane extends StatelessWidget {
  const MapPane({
    super.key,
    required this.controller,
    required this.initialLat,
    required this.initialLng,
    required this.initialZoom,
    required this.clusters,
    required this.origin,
    required this.onView,
    required this.onReady,
    required this.onTap,
  });

  final MapPaneController controller;
  final double initialLat;
  final double initialLng;
  final double initialZoom;
  final List<PlaceCluster> clusters;
  final (double, double)? origin;
  final MapViewCallback onView;
  final VoidCallback onReady;
  final void Function(PlaceCluster c) onTap;

  /// 엔진별 줌 한계
  static const minZoom = 6.0;
  static const maxZoom = 18.0;

  @override
  Widget build(BuildContext context) => Env.hasKakaoMap ? _KakaoMapPane(pane: this) : _TileMapPane(pane: this);
}

// ---------------------------------------------------------------------------
// 타일 지도 (flutter_map)

class _TileMapPane extends StatefulWidget {
  const _TileMapPane({required this.pane});
  final MapPane pane;

  @override
  State<_TileMapPane> createState() => _TileMapPaneState();
}

class _TileMapPaneState extends State<_TileMapPane> {
  final _map = fm.MapController();

  @override
  void initState() {
    super.initState();
    widget.pane.controller._move = (lat, lng, zoom) async {
      _map.move(ll.LatLng(lat, lng), zoom.clamp(MapPane.minZoom, MapPane.maxZoom));
      _emit(_map.camera, byUser: false);
    };
  }

  void _emit(fm.MapCamera cam, {required bool byUser}) {
    final b = cam.visibleBounds;
    final view = MapView(
      lat: cam.center.latitude,
      lng: cam.center.longitude,
      zoom: cam.zoom,
      bounds: GeoBounds(south: b.south, west: b.west, north: b.north, east: b.east),
      width: cam.nonRotatedSize.width,
    );
    widget.pane.controller.view = view;
    widget.pane.onView(view, byUser: byUser);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.pane;
    final tt = Theme.of(context).textTheme;
    return fm.FlutterMap(
      mapController: _map,
      options: fm.MapOptions(
        initialCenter: ll.LatLng(p.initialLat, p.initialLng),
        initialZoom: p.initialZoom,
        minZoom: MapPane.minZoom,
        maxZoom: MapPane.maxZoom,
        interactionOptions: const fm.InteractionOptions(flags: fm.InteractiveFlag.all & ~fm.InteractiveFlag.rotate),
        onMapReady: () {
          _emit(_map.camera, byUser: false);
          p.onReady();
        },
        onPositionChanged: (camera, hasGesture) => _emit(camera, byUser: hasGesture),
      ),
      children: [
        fm.TileLayer(urlTemplate: Env.mapTileUrl, userAgentPackageName: Env.userAgentPackage, maxNativeZoom: 19),
        fm.MarkerLayer(markers: [
          for (final c in p.clusters)
            fm.Marker(
              key: ValueKey(c.key),
              point: ll.LatLng(c.latitude, c.longitude),
              width: c.isSingle ? 46 : 54,
              height: c.isSingle ? 46 : 54,
              child: GestureDetector(
                onTap: () => p.onTap(c),
                child: c.isSingle ? PlaceMarker(place: c.members.first) : ClusterBubble(count: c.itemCount),
              ),
            ),
        ]),
        if (p.origin case (final lat, final lng))
          fm.MarkerLayer(markers: [
            fm.Marker(point: ll.LatLng(lat, lng), width: _originSize, height: _originSize, child: const OriginDot()),
          ]),
        // 타일 저작자 표시 — 항상 보이게 둔다
        Align(
          alignment: Alignment.bottomLeft,
          child: Container(
            margin: const EdgeInsets.all(Gap.xs),
            padding: const EdgeInsets.symmetric(horizontal: Gap.xs, vertical: Gap.xxs),
            color: Colors.white.withValues(alpha: 0.85),
            child: Text(Env.mapAttribution, style: tt.labelSmall?.copyWith(fontSize: 10)),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 카카오맵 (kakao_maps_flutter, Kakao Maps SDK v2)
// 패키지 0.2.2 Android 구현 기준 주의점:
//  - getViewportBounds 는 위경도가 아닌 화면 픽셀을 돌려준다 → 모서리를 fromScreenPoint(물리 px)로 바꿔 쓴다.
//  - moveCamera 는 중심+줌만 지원한다(경계 맞춤 없음) → 화면 맞춤 줌은 fitZoom 으로 직접 계산한다.
//  - iOS 는 toScreenPoint 가 늘 null, 스타일 level 기본값이 11(그 아래 줌에선 마커가 안 보임) → level 0 을 준다.
//  - 마커 글자 위치를 정하기 어려워 숫자까지 그린 이미지를 스타일로 등록한다.

const _originId = 'origin';

class _KakaoMapPane extends StatefulWidget {
  const _KakaoMapPane({required this.pane});
  final MapPane pane;

  @override
  State<_KakaoMapPane> createState() => _KakaoMapPaneState();
}

class _KakaoMapPaneState extends State<_KakaoMapPane> with WidgetsBindingObserver {
  static const _layer = 'sajima';
  km.KakaoMapController? _c;
  StreamSubscription<km.CameraMoveEndEvent>? _moveSub;
  StreamSubscription<km.LabelClickEvent>? _clickSub;
  final _styles = <String>{};
  final _shown = <String, PlaceCluster>{};
  (double, double)? _shownOrigin;
  Future<void> _sync = Future.value(); // 마커 갱신을 차례로
  // 이 시각 전의 카메라 이동은 코드가 한 것으로 본다(첫 표시·moveTo). 사용자 이동만 "다시 찾기"를 띄운다.
  DateTime _programmaticUntil = DateTime.now().add(const Duration(seconds: 2));
  // 권한 팝업 등으로 앱이 잠깐 가려지면 카카오 지도 화면이 검게 멈춘다(플러그인에 resume 이 없다).
  // 돌아오면 지도 뷰를 새로 만든다. _gen 이 바뀌면 KakaoMap 이 다시 생성된다.
  int _gen = 0;
  bool _wasHidden = false;
  Size _size = Size.zero;
  double _dpr = 1;
  // 카카오 SDK 는 마커 비트맵을 (화면 밀도 / 2) 배로 또 키운다(로그: app display scale 1.75 @ dpr 3.5).
  // 그래서 비트맵은 기기 배율이 아니라 2배로 그려야 화면에서 의도한 dp 크기가 된다.
  static const _bmpScale = 2.0;
  Object? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.pane.controller._move = _moveTo;
  }

  @override
  void didUpdateWidget(_KakaoMapPane old) {
    super.didUpdateWidget(old);
    widget.pane.controller._move = _moveTo;
    if (!identical(old.pane.clusters, widget.pane.clusters) || old.pane.origin != widget.pane.origin) {
      _queueSync();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive || state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      _wasHidden = true;
    } else if (state == AppLifecycleState.resumed && _wasHidden) {
      _wasHidden = false;
      _recreate();
    }
  }

  void _recreate() {
    if (!mounted || _c == null) return;
    _moveSub?.cancel();
    _clickSub?.cancel();
    _moveSub = null;
    _clickSub = null;
    _c?.dispose();
    _c = null; // 옛 지도 뷰는 KakaoMap 위젯이 바뀌며 사라진다
    _styles.clear();
    _shown.clear();
    _shownOrigin = null;
    _sync = Future.value();
    _programmaticUntil = DateTime.now().add(const Duration(seconds: 2));
    setState(() => _gen++);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _moveSub?.cancel();
    _clickSub?.cancel();
    _c?.dispose();
    super.dispose();
  }

  Future<void> _onCreated(km.KakaoMapController c) async {
    _c = c;
    try {
      await c.setPoiClickable(isClickable: false); // 지도 POI 탭이 마커 탭을 가로채지 않게
      // 패키지 기본 레이어 id 는 Android 에 없는 레이어라 마커가 안 붙는다. 우리 레이어를 따로 만든다.
      await c.addMarkerLayer(layerId: _layer, clickable: true);
      _moveSub = c.onCameraMoveEndStream.listen((_) {
        final byUser = DateTime.now().isAfter(_programmaticUntil);
        _emit(byUser: byUser);
      });
      _clickSub = c.onLabelClickedStream.listen((e) {
        final cluster = _shown[e.labelId];
        if (cluster != null) widget.pane.onTap(cluster);
      });
      await _emit(byUser: false);
      _queueSync();
      widget.pane.onReady();
    } catch (e) {
      debugPrint('kakao map setup failed: $e');
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _moveTo(double lat, double lng, double zoom) async {
    final c = _c;
    if (c == null) return;
    _programmaticUntil = DateTime.now().add(const Duration(milliseconds: 800));
    await c.moveCamera(
      cameraUpdate: km.CameraUpdate(
        position: km.LatLng(latitude: lat, longitude: lng),
        zoomLevel: zoom.round().clamp(MapPane.minZoom.toInt(), MapPane.maxZoom.toInt()),
        type: 0,
      ),
    );
  }

  Future<void> _emit({required bool byUser}) async {
    final c = _c;
    if (c == null || _size.isEmpty) return;
    try {
      final center = await c.getCenter();
      final zoom = await c.getZoomLevel();
      if (center == null || zoom == null) return;
      // fromScreenPoint 는 패키지 버그로 Android 에서 늘 실패한다(Dart 는 {dx,dy}, Android 는 {point:{dx,dy}} 를 기대).
      // toScreenPoint 로 중심과 그 동쪽 한 점을 화면에 찍어 배율을 구하고, 화면 모서리를 메르카토르로 되돌린다.
      final double north, west, south, east;
      if (Platform.isIOS) {
        // iOS 구현은 반대로 toScreenPoint 가 늘 null 이고 fromScreenPoint(논리 pt)가 된다.
        final nw = await c.fromScreenPoint(point: Offset.zero);
        final se = await c.fromScreenPoint(point: Offset(_size.width, _size.height));
        if (nw == null || se == null || !mounted) return;
        (north, west, south, east) = (nw.latitude, nw.longitude, se.latitude, se.longitude);
      } else {
        const dLng = 0.01;
        final p0 = await c.toScreenPoint(position: center);
        final p1 = await c.toScreenPoint(
            position: km.LatLng(latitude: center.latitude, longitude: center.longitude + dLng));
        if (p0 == null || p1 == null || !mounted) return;
        final m0 = mercator(center.latitude, center.longitude);
        final pxPerMerc = (p1.dx - p0.dx) / (mercator(center.latitude, center.longitude + dLng).dx - m0.dx);
        if (!pxPerMerc.isFinite || pxPerMerc <= 0) return;
        (double, double) at(Offset screen) => inverseMercator(m0 + (screen - p0) / pxPerMerc);
        (north, west) = at(Offset.zero);
        (south, east) = at(Offset(_size.width * _dpr, _size.height * _dpr));
      }
      final view = MapView(
        lat: center.latitude,
        lng: center.longitude,
        zoom: zoom.toDouble(),
        bounds: GeoBounds(south: south, west: west, north: north, east: east),
        width: _size.width,
      );
      widget.pane.controller.view = view;
      widget.pane.onView(view, byUser: byUser);
    } catch (e) {
      debugPrint('kakao map view failed: $e');
    }
  }

  void _queueSync() {
    _sync = _sync.then((_) => _syncMarkers()).catchError((Object e) => debugPrint('kakao marker sync failed: $e'));
  }

  Future<void> _syncMarkers() async {
    final c = _c;
    if (c == null || !mounted) return;
    final next = {for (final cl in widget.pane.clusters) cl.key: cl};

    final gone = [for (final k in _shown.keys) if (!next.containsKey(k)) k];
    if (gone.isNotEmpty) await c.removeMarkers(ids: gone, layerId: _layer);
    for (final k in gone) {
      _shown.remove(k);
    }

    final added = [for (final e in next.entries) if (!_shown.containsKey(e.key)) e.value];
    final options = <km.MarkerOption>[];
    for (final cl in added) {
      final style = await _ensureStyle(cl);
      options.add(km.MarkerOption(
        id: cl.key,
        latLng: km.LatLng(latitude: cl.latitude, longitude: cl.longitude),
        styleId: style,
        rank: cl.isSingle ? (cl.freeCount == cl.itemCount ? 2 : 1) : 3,
      ));
    }
    if (options.isNotEmpty) await c.addMarkers(markerOptions: options, layerId: _layer);
    _shown.addAll({for (final cl in added) cl.key: cl});

    final origin = widget.pane.origin;
    if (origin != _shownOrigin) {
      if (_shownOrigin != null) await c.removeMarker(id: _originId, layerId: _layer);
      if (origin case (final lat, final lng)) {
        await _register(_originId, () => _paintOrigin(_bmpScale));
        await c.addMarker(
          markerOption: km.MarkerOption(
              id: _originId, latLng: km.LatLng(latitude: lat, longitude: lng), styleId: _originId, rank: 10),
          layerId: _layer,
        );
      }
      _shownOrigin = origin;
    }
  }

  Future<String> _ensureStyle(PlaceCluster cl) async {
    if (cl.isSingle) {
      final p = cl.members.first;
      final free = p.freeCount == p.itemCount;
      final id = 'p:${p.itemCount}:${free ? 1 : 0}';
      await _register(id, () => _paintPlace(p.itemCount, free, _bmpScale));
      return id;
    }
    final label = cl.itemCount > 999 ? '999+' : '${cl.itemCount}';
    final id = 'c:$label';
    await _register(id, () => _paintCluster(label, _bmpScale));
    return id;
  }

  Future<void> _register(String id, Future<Uint8List> Function() paint) async {
    if (_styles.contains(id)) return;
    final bytes = await paint();
    await _c!.registerMarkerStyles(styles: [
      km.MarkerStyle(styleId: id, perLevels: [km.MarkerPerLevelStyle.fromBytes(bytes: bytes, level: 0)]),
    ]);
    _styles.add(id);
  }

  @override
  Widget build(BuildContext context) {
    _dpr = MediaQuery.devicePixelRatioOf(context);
    if (_error != null) {
      return ColoredBox(
        color: AppColors.tile,
        child: Center(child: Text(keepAll('지도를 불러오지 못했어요'))),
      );
    }
    return LayoutBuilder(builder: (context, box) {
      _size = box.biggest;
      final p = widget.pane;
      final last = p.controller.view; // 다시 만들 때는 보던 자리 그대로
      return km.KakaoMap(
        key: ValueKey(_gen),
        initialPosition: km.LatLng(latitude: last?.lat ?? p.initialLat, longitude: last?.lng ?? p.initialLng),
        initialLevel: (last?.zoom ?? p.initialZoom).round(),
        onMapCreated: _onCreated,
      );
    });
  }
}

// ---------------------------------------------------------------------------
// 카카오맵 마커 이미지 (위젯 마커와 같은 모양을 캔버스로 그린다)

Future<Uint8List> _paintCircle({
  required double size,
  required double dpr,
  required Color fill,
  required Color border,
  required double borderWidth,
  String? text,
  Color textColor = AppColors.text,
}) async {
  final rec = ui.PictureRecorder();
  final canvas = Canvas(rec)..scale(dpr);
  final center = Offset(size / 2, size / 2);
  final r = size / 2;
  canvas.drawCircle(center, r, Paint()..color = border);
  canvas.drawCircle(center, r - borderWidth, Paint()..color = fill);
  if (text != null) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'Pretendard',
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: textColor,
          fontFeatures: const [ui.FontFeature.tabularFigures()],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }
  final px = (size * dpr).ceil();
  final img = await rec.endRecording().toImage(px, px);
  final data = await img.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

Future<Uint8List> _paintPlace(int count, bool allFree, double dpr) => _paintCircle(
      size: 40,
      dpr: dpr,
      fill: allFree ? AppColors.accent : AppColors.surface,
      border: AppColors.primary,
      borderWidth: 2,
      text: '$count',
    );

Future<Uint8List> _paintCluster(String label, double dpr) => _paintCircle(
      size: 48,
      dpr: dpr,
      fill: AppColors.primary,
      border: AppColors.surface,
      borderWidth: 3,
      text: label,
      textColor: AppColors.surface,
    );

/// 내 위치: 옅은 먹색 원(범위감) + 흰 테두리 + 작은 먹점. 그림자·그라데이션 없이 평면으로.
const _originSize = 40.0;

void _drawOrigin(Canvas canvas, double size) {
  final c = Offset(size / 2, size / 2);
  canvas.drawCircle(c, size / 2, Paint()..color = AppColors.primary.withValues(alpha: 0.12));
  canvas.drawCircle(
      c,
      size / 2 - 0.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = AppColors.primary.withValues(alpha: 0.28));
  canvas.drawCircle(c, 9, Paint()..color = AppColors.surface);
  canvas.drawCircle(c, 6, Paint()..color = AppColors.primary);
}

Future<Uint8List> _paintOrigin(double dpr) async {
  final rec = ui.PictureRecorder();
  _drawOrigin(Canvas(rec)..scale(dpr), _originSize);
  final px = (_originSize * dpr).ceil();
  final img = await rec.endRecording().toImage(px, px);
  final data = await img.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

// ---------------------------------------------------------------------------
// 타일 지도용 위젯 마커

class PlaceMarker extends StatelessWidget {
  const PlaceMarker({super.key, required this.place});
  final MapPlace place;

  @override
  Widget build(BuildContext context) {
    final allFree = place.freeCount == place.itemCount;
    return Semantics(
      label: '${place.institutionName ?? '기관'} 물품 ${place.itemCount}개',
      button: true,
      child: Container(
        decoration: BoxDecoration(
          color: allFree ? AppColors.accent : AppColors.surface,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.primary, width: 2),
        ),
        alignment: Alignment.center,
        child: Text(
          '${place.itemCount}',
          style: Theme.of(context).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600, color: AppColors.text),
        ),
      ),
    );
  }
}

class ClusterBubble extends StatelessWidget {
  const ClusterBubble({super.key, required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
      ),
      alignment: Alignment.center,
      child: Text(
        count > 999 ? '999+' : '$count',
        style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class OriginDot extends StatelessWidget {
  const OriginDot({super.key});

  @override
  Widget build(BuildContext context) => CustomPaint(size: const Size.square(_originSize), painter: _OriginPainter());
}

class _OriginPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) => _drawOrigin(canvas, size.shortestSide);

  @override
  bool shouldRepaint(_OriginPainter old) => false;
}
