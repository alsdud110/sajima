import '../core/format.dart';
import 'models.dart';
import 'repository.dart';

/// 예시 데이터 모드 — 개발·테스트 전용.
/// Supabase 설정이 없을 때만 쓰이며, 화면에 "예시 데이터" 배지가 항상 보인다.
/// 기관·물품은 모두 가상이다. 실제 공유누리 데이터가 아니다.
class SampleRepository implements RentalRepository {
  /// [items]를 주면 가상 데이터 대신 그것을 쓴다 (미리보기 모드: tool/preview_from_samples.ts).
  SampleRepository({this.latency = const Duration(milliseconds: 250), List<ItemDetail>? items})
      : _items = items ?? _sample;

  final Duration latency;
  final List<ItemDetail> _items;

  @override
  bool get isSample => true;

  static final List<ItemDetail> _sample = _build();

  static List<ItemDetail> _build() {
    // (이름, 카테고리, 무료, 요금, 기관 index, 보증금 힌트, 키워드)
    const places = [
      ('(예시) 중구 공구도서관', '서울특별시 중구 예시로 10', 37.5651, 126.9895, '서울특별시', '중구'),
      ('(예시) 종로 육아나눔터', '서울특별시 종로구 예시길 22', 37.5735, 126.9790, '서울특별시', '종로구'),
      ('(예시) 마포 캠핑대여소', '서울특별시 마포구 예시대로 5', 37.5563, 126.9236, '서울특별시', '마포구'),
      ('(예시) 용산 주민센터', '서울특별시 용산구 예시로 3', 37.5326, 126.9905, '서울특별시', '용산구'),
      ('(예시) 성동 공유창고', '서울특별시 성동구 예시길 8', 37.5634, 127.0369, '서울특별시', '성동구'),
      ('(예시) 해운대 나눔센터', '부산광역시 해운대구 예시로 1', 35.1631, 129.1635, '부산광역시', '해운대구'),
    ];
    const rows = [
      ('충전드릴 세트', 'tools', true, 0, 0, true, '드릴 충전드릴 공구'),
      ('해머드릴', 'tools', false, 2000, 0, true, '드릴 해머드릴'),
      ('임팩드릴', 'tools', true, 0, 4, false, '드릴 임팩드릴'),
      ('접이식 사다리 2단', 'tools', true, 0, 0, false, '사다리'),
      ('작업용 사다리 3m', 'tools', false, 1000, 4, false, '사다리'),
      ('공구세트 42종', 'tools', true, 0, 0, false, '공구 공구세트'),
      ('고압세척기', 'tools', false, 3000, 4, true, '세척기'),
      ('휴대용 유모차', 'baby', true, 0, 1, false, '유모차 아기'),
      ('주니어 카시트', 'baby', true, 0, 1, true, '카시트'),
      ('아기 바운서', 'baby', true, 0, 1, false, '바운서 아기'),
      ('원터치 텐트 4인용', 'camping', false, 5000, 2, true, '텐트 캠핑'),
      ('그늘막 텐트', 'camping', true, 0, 2, false, '텐트 그늘막'),
      ('캠핑의자 2개 세트', 'camping', false, 1000, 2, false, '의자 캠핑의자'),
      ('캠핑 랜턴', 'camping', true, 0, 2, false, '랜턴'),
      ('배드민턴 라켓 세트', 'sports', true, 0, 3, false, '배드민턴'),
      ('빔프로젝터', 'digital', true, 0, 3, true, '프로젝터 빔'),
      ('노트북', 'digital', false, 5000, 3, true, '노트북'),
      ('수동 휠체어', 'living', true, 0, 3, false, '휠체어'),
      ('스팀 다리미', 'living', true, 0, 4, false, '다리미'),
      ('침구청소기', 'living', true, 0, 4, false, '청소기'),
      ('행사용 천막 3x3', 'event', false, 10000, 4, true, '천막 몽골텐트'),
      ('무선 마이크 앰프', 'event', true, 0, 3, false, '마이크 앰프 스피커'),
      ('어린이 자전거', 'mobility', true, 0, 1, false, '자전거'),
      ('예초기', 'farm', false, 3000, 4, true, '예초기 제초기'),
      ('휴대용 유모차', 'baby', true, 0, 5, false, '유모차'),
      ('충전드릴', 'tools', true, 0, 5, false, '드릴'),
      ('원터치 텐트', 'camping', true, 0, 5, false, '텐트'),
    ];
    var n = 0;
    return [
      for (final r in rows)
        () {
          final p = places[r.$5];
          n++;
          final id = '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';
          return ItemDetail(
            id: id,
            sourceResourceId: 'SAMPLE${n.toString().padLeft(4, '0')}',
            name: r.$1,
            category: r.$2,
            originalCategory: '예시 분류',
            institutionName: p.$1,
            address: p.$2,
            latitude: p.$3,
            longitude: p.$4,
            sido: p.$5,
            sigungu: p.$6,
            isFree: r.$3,
            rentalFee: r.$3 ? 0 : r.$4,
            feeVerified: false,
            hasDepositHint: r.$6,
            usePossible: true,
            phone: null,
            description: '예시 데이터입니다. 실제 대여 정보가 아닙니다.\n검색어: ${r.$7}',
            caution: r.$6 ? '(예시) 반납 시 파손 여부를 확인하며, 보증금이 있을 수 있습니다.' : null,
            sourceUrl: 'https://www.eshare.go.kr',
            sourceUpdatedAt: '2026-12-01',
            syncedAt: DateTime.now().toUtc().toIso8601String(),
          );
        }(),
    ];
  }

  static String _placeKey(ItemDetail d) =>
      '${d.latitude!.toStringAsFixed(4)},${d.longitude!.toStringAsFixed(4)}|${d.institutionName ?? ''}';

  bool _matches(ItemDetail d, List<String> terms, String? category, bool freeOnly) {
    if (category != null && d.category != category) return false;
    if (freeOnly && d.isFree != true) return false;
    if (terms.isEmpty) return true;
    final hay = '${d.name} ${d.description ?? ''} ${d.institutionName ?? ''}'.toLowerCase().replaceAll(' ', '');
    return terms.any((t) => hay.contains(t.toLowerCase().replaceAll(' ', '')));
  }

  @override
  Future<SearchPage> search(SearchRequest req) async {
    await Future<void>.delayed(latency);
    final hasOrigin = req.lat != null && req.lng != null;
    var list = <RentalItem>[];
    for (final d in _items) {
      if (!_matches(d, req.terms, req.category, req.freeOnly)) continue;
      if (req.sido != null && d.sido != req.sido) continue;
      if (req.sigungu != null && d.sigungu != req.sigungu) continue;
      final dist = hasOrigin && d.hasCoords ? distanceMeters(req.lat!, req.lng!, d.latitude!, d.longitude!) : null;
      if (req.radiusM != null && hasOrigin && (dist == null || dist > req.radiusM!)) continue;
      list.add(d.toSummary().copyWith(distanceM: dist));
    }
    final first = req.terms.isEmpty ? null : req.terms.first;
    int byDist(RentalItem a, RentalItem b) => (a.distanceM ?? double.infinity).compareTo(b.distanceM ?? double.infinity);
    switch (req.sort) {
      case SearchSort.distance:
        list.sort(byDist);
      case SearchSort.fee:
        int rank(RentalItem i) => i.isFree == true ? 0 : (i.rentalFee != null ? 1 : 2);
        list.sort((a, b) {
          final r = rank(a).compareTo(rank(b));
          if (r != 0) return r;
          final f = (a.rentalFee ?? 1 << 30).compareTo(b.rentalFee ?? 1 << 30);
          return f != 0 ? f : byDist(a, b);
        });
      case SearchSort.relevance:
        int score(RentalItem i) => first != null && i.name.contains(first) ? 0 : 1;
        list.sort((a, b) {
          final s = score(a).compareTo(score(b));
          return s != 0 ? s : byDist(a, b);
        });
    }
    final total = list.length;
    list = list.skip(req.offset).take(req.limit).toList();
    return SearchPage(items: list, totalCount: total);
  }

  @override
  Future<List<MapPlace>> mapPlaces(GeoBounds b, {List<String> terms = const [], String? category, bool freeOnly = false}) async {
    await Future<void>.delayed(latency);
    final groups = <String, List<ItemDetail>>{};
    for (final d in _items) {
      if (!d.hasCoords || !b.contains(d.latitude!, d.longitude!)) continue;
      if (!_matches(d, terms, category, freeOnly)) continue;
      groups.putIfAbsent(_placeKey(d), () => []).add(d);
    }
    return [
      for (final e in groups.entries)
        MapPlace(
          placeKey: e.key,
          latitude: e.value.first.latitude!,
          longitude: e.value.first.longitude!,
          institutionName: e.value.first.institutionName,
          address: e.value.first.address,
          itemCount: e.value.length,
          freeCount: e.value.where((d) => d.isFree == true).length,
          topCategory: e.value.first.category,
        ),
    ];
  }

  @override
  Future<List<RentalItem>> placeItems(String placeKey,
      {List<String> terms = const [], String? category, bool freeOnly = false}) async {
    await Future<void>.delayed(latency);
    return [
      for (final d in _items)
        if (d.hasCoords && _placeKey(d) == placeKey && _matches(d, terms, category, freeOnly)) d.toSummary(),
    ];
  }

  @override
  Future<ItemDetail?> detail(String id) async {
    await Future<void>.delayed(latency);
    for (final d in _items) {
      if (d.id == id) return d;
    }
    return null;
  }

  @override
  Future<List<Region>> regions() async {
    await Future<void>.delayed(latency);
    final m = <String, List<ItemDetail>>{};
    for (final d in _items) {
      if (d.sido == null || d.sigungu == null || !d.hasCoords) continue; // 실제 데이터는 비어 있을 수 있다
      m.putIfAbsent('${d.sido}|${d.sigungu}', () => []).add(d);
    }
    return [
      for (final e in m.entries)
        Region(
          sido: e.value.first.sido!,
          sigungu: e.value.first.sigungu!,
          itemCount: e.value.length,
          freeCount: e.value.where((d) => d.isFree == true).length,
          centerLat: e.value.map((d) => d.latitude!).reduce((a, b) => a + b) / e.value.length,
          centerLng: e.value.map((d) => d.longitude!).reduce((a, b) => a + b) / e.value.length,
        ),
    ]..sort((a, b) => a.label.compareTo(b.label));
  }

  @override
  Future<DataStatus> status() async => DataStatus(
        lastSyncedAt: null,
        itemCount: _items.length,
        freeCount: _items.where((d) => d.isFree == true).length,
        withCoords: _items.where((d) => d.hasCoords).length,
      );
}
