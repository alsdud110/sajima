import 'package:flutter_test/flutter_test.dart';
import 'package:sajima/data/models.dart';
import 'package:sajima/features/map/clustering.dart';

MapPlace _p(String k, double lat, double lng, {int n = 1, int free = 0}) =>
    MapPlace(placeKey: k, latitude: lat, longitude: lng, itemCount: n, freeCount: free);

// 시험용 단순 투영: 1도 = 1000px
Offset _proj(double lat, double lng) => Offset(lng * 1000, -lat * 1000);

void main() {
  test('가까운 장소는 한 클러스터로, 개수 합산', () {
    final cs = clusterPlaces(
      [_p('a', 37.50001, 127.00001, n: 3, free: 1), _p('b', 37.50002, 127.00002, n: 2, free: 2), _p('c', 37.9, 127.9)],
      project: _proj,
      zoom: 12,
    );
    expect(cs.length, 2);
    final big = cs.firstWhere((c) => !c.isSingle);
    expect(big.itemCount, 5);
    expect(big.freeCount, 3);
    expect(big.members.map((m) => m.placeKey), containsAll(['a', 'b']));
  });

  test('disableAtZoom 이상이면 묶지 않음', () {
    final cs = clusterPlaces([_p('a', 37.5, 127.0), _p('b', 37.5, 127.0)], project: _proj, zoom: 16);
    expect(cs.length, 2);
    expect(cs.every((c) => c.isSingle), isTrue);
  });

  test('빈 목록', () => expect(clusterPlaces([], project: _proj, zoom: 10), isEmpty));
}
