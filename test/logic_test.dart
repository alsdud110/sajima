import 'package:flutter_test/flutter_test.dart';
import 'package:sajima/core/format.dart';
import 'package:sajima/data/models.dart';
import 'package:sajima/data/sample_repository.dart';
import 'package:sajima/features/location/location_controller.dart';
import 'package:sajima/features/search/synonyms.dart';

void main() {
  group('expandQuery 동의어', () {
    test('드릴 → 전동·충전·임팩드릴 포함, 입력어가 맨 앞', () {
      final t = expandQuery('드릴');
      expect(t.first, '드릴');
      expect(t, containsAll(['전동드릴', '충전드릴', '임팩드릴']));
    });
    test('텐트 → 그늘막', () => expect(expandQuery('텐트'), contains('그늘막')));
    test('유모차 → 휴대용유모차', () => expect(expandQuery('유모차'), contains('휴대용유모차')));
    test('사다리 → 접이식·작업용', () => expect(expandQuery('사다리'), containsAll(['접이식사다리', '작업용사다리'])));
    test('공백·대소문자 무시: "전동 드릴"도 드릴 그룹', () => expect(expandQuery('전동 드릴'), contains('충전드릴')));
    test('한 글자 "톱"은 정확히 같을 때만 (노트북에 걸리지 않음)', () {
      expect(expandQuery('톱'), contains('체인톱'));
      expect(expandQuery('노트북'), isNot(contains('체인톱')));
    });
    test('사전에 없는 말은 그대로', () => expect(expandQuery('플라밍고'), ['플라밍고']));
    test('빈 문자열', () => expect(expandQuery('   '), isEmpty));
    test('최대 12개', () => expect(expandQuery('캠핑의자').length, lessThanOrEqualTo(12)));
  });

  group('format', () {
    test('거리', () {
      expect(formatDistance(null), '');
      expect(formatDistance(0), '50m 이내');
      expect(formatDistance(347), '350m');
      expect(formatDistance(1234), '1.2km');
      expect(formatDistance(23456), '23km');
    });
    test('요금 — 모르는 값을 0원으로 바꾸지 않음', () {
      expect(formatFee(isFree: true, fee: 0), '무료');
      expect(formatFee(isFree: false, fee: 2000), '2,000원');
      expect(formatFee(isFree: false, fee: null), '유료 · 요금 문의');
      expect(formatFee(isFree: null, fee: null), '요금 확인 필요');
    });
    test('하버사인 — 서울시청↔광화문 약 1km 안쪽', () {
      final d = distanceMeters(37.5665, 126.9780, 37.5759, 126.9768);
      expect(d, inInclusiveRange(900, 1150));
    });
  });

  group('RPC 응답 파싱 (snake_case)', () {
    test('search_items 한 줄', () {
      final it = RentalItem.fromJson({
        'id': 'a1b2c3d4-0000-4000-8000-000000000001',
        'name': '충전드릴',
        'category': 'tools',
        'is_free': false,
        'rental_fee': 2000,
        'fee_verified': false,
        'has_deposit_hint': true,
        'institution_name': '시험구청',
        'latitude': 37.5,
        'longitude': 127,
        'distance_m': 812.4,
        'total_count': 99,
      });
      expect(it.rentalFee, 2000);
      expect(it.hasDepositHint, isTrue);
      expect(it.longitude, 127.0);
      expect(it.distanceM, closeTo(812.4, 0.01));
    });
    test('item_detail 의 null 필드', () {
      final d = ItemDetail.fromJson({
        'id': 'x',
        'source_resource_id': 'R1',
        'name': 'n',
        'source_url': 'https://www.eshare.go.kr',
        'phone': null,
        'deposit': null,
        'is_free': null,
      });
      expect(d.phone, isNull);
      expect(d.deposit, isNull);
      expect(d.category, 'etc');
      expect(d.hasCoords, isFalse);
    });
  });

  group('Origin 저장값 검증', () {
    test('국내 좌표만 허용', () {
      expect(Origin.fromJson({'lat': 37.5, 'lng': 127.0, 'label': '중구', 'source': 'region'}), isNotNull);
      expect(Origin.fromJson({'lat': 0, 'lng': 0}), isNull);
      expect(Origin.fromJson({'lat': null, 'lng': 127}), isNull);
    });
  });

  group('SampleRepository', () {
    final repo = SampleRepository(latency: Duration.zero);
    const cityHall = (37.5665, 126.9780);

    test('예시 모드로 표시됨', () => expect(repo.isSample, isTrue));

    test('동의어 검색 + 가까운 순', () async {
      final page = await repo.search(SearchRequest(terms: expandQuery('드릴'), lat: cityHall.$1, lng: cityHall.$2));
      expect(page.items, isNotEmpty);
      expect(page.items.every((i) => i.name.contains('드릴')), isTrue);
      final d = page.items.map((i) => i.distanceM!).toList();
      expect(d, orderedEquals([...d]..sort()));
    });

    test('무료만 + 반경', () async {
      final page = await repo.search(const SearchRequest(freeOnly: true, lat: 37.5665, lng: 126.9780, radiusM: 3000));
      expect(page.items.every((i) => i.isFree == true && i.distanceM! <= 3000), isTrue);
    });

    test('저렴한 순: 무료 → 유료(금액 오름차순)', () async {
      final page = await repo.search(const SearchRequest(sort: SearchSort.fee, limit: 100));
      final fees = page.items.map((i) => i.isFree == true ? 0 : i.rentalFee!).toList();
      expect(fees, orderedEquals([...fees]..sort()));
    });

    test('페이지 나눔', () async {
      final p1 = await repo.search(const SearchRequest(limit: 5));
      final p2 = await repo.search(const SearchRequest(limit: 5, offset: 5));
      expect(p1.totalCount, greaterThan(10));
      expect(p1.items.map((e) => e.id).toSet().intersection(p2.items.map((e) => e.id).toSet()), isEmpty);
    });

    test('지도 영역 → 장소 묶음 → 장소 물품', () async {
      final places = await repo.mapPlaces(const GeoBounds(south: 37.4, west: 126.8, north: 37.7, east: 127.2));
      expect(places, isNotEmpty);
      expect(places.every((p) => p.latitude > 37.4 && p.latitude < 37.7), isTrue);
      final items = await repo.placeItems(places.first.placeKey);
      expect(items.length, places.first.itemCount);
    });

    test('지역 목록 · 상세 · 없는 id', () async {
      final regions = await repo.regions();
      expect(regions.any((r) => r.sido == '부산광역시'), isTrue);
      final first = (await repo.search(const SearchRequest(limit: 1))).items.first;
      expect((await repo.detail(first.id))?.name, first.name);
      expect(await repo.detail('nope'), isNull);
    });
  });
}
