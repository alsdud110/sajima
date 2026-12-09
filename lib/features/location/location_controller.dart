import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../data/models.dart';
import '../../data/providers.dart';

enum OriginSource { gps, region }

/// 거리 계산·주변 검색의 기준점. 현재 위치이거나, 사용자가 고른 지역의 중심.
class Origin {
  const Origin({required this.lat, required this.lng, required this.label, required this.source, this.sido, this.sigungu});

  final double lat;
  final double lng;
  final String label;
  final OriginSource source;
  final String? sido;
  final String? sigungu;

  Map<String, dynamic> toJson() =>
      {'lat': lat, 'lng': lng, 'label': label, 'source': source.name, 'sido': sido, 'sigungu': sigungu};

  static Origin? fromJson(Map<String, dynamic> j) {
    final lat = (j['lat'] as num?)?.toDouble();
    final lng = (j['lng'] as num?)?.toDouble();
    if (lat == null || lng == null || lat < 33 || lat > 39 || lng < 124 || lng > 132) return null;
    return Origin(
      lat: lat,
      lng: lng,
      label: (j['label'] as String?) ?? '내 지역',
      source: j['source'] == 'gps' ? OriginSource.gps : OriginSource.region,
      sido: j['sido'] as String?,
      sigungu: j['sigungu'] as String?,
    );
  }
}

enum LocateResult { ok, serviceOff, denied, deniedForever, outOfKorea, failed }

const _prefsKey = 'origin.v1';

class LocationController extends Notifier<Origin?> {
  @override
  Origin? build() {
    final raw = ref.read(sharedPrefsProvider).getString(_prefsKey);
    if (raw == null) return null;
    try {
      return Origin.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  void _save(Origin o) {
    state = o;
    ref.read(sharedPrefsProvider).setString(_prefsKey, jsonEncode(o.toJson()));
  }

  void setRegion(Region r) {
    final lat = r.centerLat, lng = r.centerLng;
    if (lat == null || lng == null) return;
    _save(Origin(lat: lat, lng: lng, label: r.shortLabel, source: OriginSource.region, sido: r.sido, sigungu: r.sigungu));
  }

  /// 현재 위치 사용. 권한을 거부해도 앱은 지역 선택으로 계속 쓸 수 있다.
  Future<LocateResult> useCurrentLocation() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return LocateResult.serviceOff;
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.denied) return LocateResult.denied;
      if (perm == LocationPermission.deniedForever) return LocateResult.deniedForever;
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 12)),
      );
      if (pos.latitude < 33 || pos.latitude > 39 || pos.longitude < 124 || pos.longitude > 132) {
        return LocateResult.outOfKorea;
      }
      _save(Origin(lat: pos.latitude, lng: pos.longitude, label: '현재 위치', source: OriginSource.gps));
      return LocateResult.ok;
    } catch (_) {
      return LocateResult.failed;
    }
  }
}

final originProvider = NotifierProvider<LocationController, Origin?>(LocationController.new);

String locateMessage(LocateResult r) => switch (r) {
      LocateResult.ok => '현재 위치로 설정했어요',
      LocateResult.serviceOff => '기기의 위치 서비스가 꺼져 있어요.\n지역을 직접 골라 주세요.',
      LocateResult.denied => '위치 권한이 없어도 괜찮아요.\n지역을 직접 골라 주세요.',
      LocateResult.deniedForever => '위치 권한이 꺼져 있어요.\n설정에서 켜거나 지역을 직접 골라 주세요.',
      LocateResult.outOfKorea => '국내에서만 주변 검색을 할 수 있어요.\n지역을 직접 골라 주세요.',
      LocateResult.failed => '위치를 확인하지 못했어요.\n지역을 직접 골라 주세요.',
    };
