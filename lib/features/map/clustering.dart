import 'dart:ui';

import '../../data/models.dart';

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
