import 'dart:math' as math;
import 'dart:ui';

import '../../data/models.dart';

/// 웹 메르카토르 0~1 좌표 (x: 서→동, y: 북→남).
Offset mercator(double lat, double lng) {
  final s = math.sin(lat.clamp(-85.0, 85.0) * math.pi / 180);
  return Offset((lng + 180) / 360, 0.5 - math.log((1 + s) / (1 - s)) / (4 * math.pi));
}

/// [mercator] 의 역변환 → (위도, 경도).
(double, double) inverseMercator(Offset m) {
  final n = math.pi * (1 - 2 * m.dy);
  final lat = math.atan((math.exp(n) - math.exp(-n)) / 2) * 180 / math.pi;
  return (lat, m.dx * 360 - 180);
}

/// 화면 폭과 보이는 경계로 구한 "256px 타일 기준" 줌. 지도 엔진의 줌 단위가 달라도 같은 값이 나온다.
double mercatorZoom(GeoBounds b, double widthPx) {
  final span = mercator(b.north, b.east).dx - mercator(b.south, b.west).dx;
  if (span <= 0 || widthPx <= 0) return 0;
  return math.log(widthPx / (span * 256)) / math.ln2;
}

/// [points] 가 [width]×[height] 화면 안(여백 [padding])에 다 들어오는 메르카토르 줌.
double fitZoom(List<(double, double)> points, {required double width, required double height, double padding = 80}) {
  final ms = [for (final (lat, lng) in points) mercator(lat, lng)];
  final dx = ms.map((o) => o.dx).reduce(math.max) - ms.map((o) => o.dx).reduce(math.min);
  final dy = ms.map((o) => o.dy).reduce(math.max) - ms.map((o) => o.dy).reduce(math.min);
  final w = math.max(width - padding * 2, 1.0), h = math.max(height - padding * 2, 1.0);
  final zx = dx <= 0 ? 30.0 : math.log(w / (dx * 256)) / math.ln2;
  final zy = dy <= 0 ? 30.0 : math.log(h / (dy * 256)) / math.ln2;
  return math.min(zx, zy);
}

/// 지도 마커 묶음. members 가 하나면 기관 마커, 여럿이면 클러스터.
class PlaceCluster {
  PlaceCluster(this.members)
      : latitude = members.map((p) => p.latitude).reduce((a, b) => a + b) / members.length,
        longitude = members.map((p) => p.longitude).reduce((a, b) => a + b) / members.length,
        itemCount = members.fold(0, (s, p) => s + p.itemCount),
        freeCount = members.fold(0, (s, p) => s + p.freeCount);

  final List<MapPlace> members;
  final double latitude;
  final double longitude;
  final int itemCount;
  final int freeCount;

  bool get isSingle => members.length == 1;
  String get key => isSingle ? members.first.placeKey : 'c:${members.first.placeKey}:${members.length}';
}

/// 격자 클러스터링. [project] 는 (위도, 경도) → 해당 줌의 월드 픽셀 좌표.
/// 월드 픽셀 기준이라 지도를 옮겨도 결과가 같고, 줌이 바뀔 때만 다시 계산하면 된다.
/// [cellPx] 안에 들어오는 장소끼리 묶는다. [disableAtZoom] 이상이면 묶지 않는다.
List<PlaceCluster> clusterPlaces(
  List<MapPlace> places, {
  required Offset Function(double lat, double lng) project,
  required double zoom,
  double cellPx = 64,
  double disableAtZoom = 16,
}) {
  if (zoom >= disableAtZoom) return [for (final p in places) PlaceCluster([p])];
  final cells = <(int, int), List<MapPlace>>{};
  for (final p in places) {
    final o = project(p.latitude, p.longitude);
    cells.putIfAbsent((o.dx ~/ cellPx, o.dy ~/ cellPx), () => []).add(p);
  }
  return [for (final group in cells.values) PlaceCluster(group)];
}
