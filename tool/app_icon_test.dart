// 앱 아이콘: 앱바와 같은 조합 — 아이보리 바탕(AppColors.bg) + 먹색(AppColors.primary) "사지마" + 큰 마침표,
// Pretendard SemiBold, 자간 -1%(titleLarge 와 같음).
// 실행: flutter test tool/app_icon_test.dart
//   → assets/icon/app_icon_{1024,512,128}.png (스토어·카카오 디벨로퍼스용)
//   → android/app/src/main/res/mipmap-*/ic_launcher.png (Android 7 이하)
//   → android/app/src/main/res/mipmap-*/ic_launcher_foreground.png (Android 8+ 적응형 아이콘의 글자 층)
//     글자 층도 바탕색을 채운다: 테스트 환경에서 투명 바탕에 한글을 그리면 자모가 풀려 그려졌다.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sajima/core/theme/tokens.dart';

/// 1024 기준 글자 크기. 원형으로 잘려도 남도록 가운데에 둔다.
const _fontSize = 250.0;

/// 적응형 아이콘은 108dp 중 가운데 72dp 만 보인다 → 글자를 72/108 로 줄여 같은 비율로 보이게 한다.
const _adaptiveScale = 72 / 108;

void paintIcon(Canvas canvas, double size, {bool background = true, double scale = 1}) {
  canvas.save();
  canvas.scale(size / 1024);
  if (background) canvas.drawRect(const Rect.fromLTWH(0, 0, 1024, 1024), Paint()..color = AppColors.bg);
  // 글자는 늘 같은 크기로 조판하고 캔버스를 줄인다 (작은 글자 크기로 조판하면 한글이 자모로 풀려 그려졌다)
  canvas.translate(512, 512);
  canvas.scale(scale);
  canvas.translate(-512, -512);
  const fontSize = _fontSize;
  final tp = TextPainter(
    text: TextSpan(
      text: '사지마',
      style: TextStyle(
        fontFamily: 'Pretendard',
        fontSize: fontSize,
        fontWeight: FontWeight.w600,
        letterSpacing: -fontSize * 0.01,
        color: AppColors.primary,
        height: 1,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  // "사지마"는 정중앙, 마침표는 글자 밖 오른쪽에 붙인다 (가운데 정렬에 넣지 않는다)
  final origin = Offset((1024 - tp.width) / 2, (1024 - tp.height) / 2);
  tp.paint(canvas, origin);
  // 마침표: 글꼴의 점보다 크게 원으로 그린다. 바닥을 글자 기준선에 맞춘다.
  const dotR = fontSize * 0.1;
  final baseline = origin.dy + tp.computeDistanceToActualBaseline(TextBaseline.alphabetic);
  canvas.drawCircle(
    Offset(origin.dx + tp.width + fontSize * 0.05 + dotR, baseline - dotR),
    dotR,
    Paint()..color = AppColors.primary,
  );
  canvas.restore();
}

Future<void> _loadFont() async {
  final f = FontLoader('Pretendard');
  for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    f.addFont(rootBundle.load('assets/fonts/Pretendard-$w.otf'));
  }
  await f.load();
}

Future<void> _write(String path, int px, {bool background = true, double scale = 1, bool opaque = false}) async {
  final rec = ui.PictureRecorder();
  paintIcon(Canvas(rec), px.toDouble(), background: background, scale: scale);
  final img = await rec.endRecording().toImage(px, px);
  final Uint8List bytes;
  if (opaque) {
    final raw = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
    bytes = _rgbPng(raw!.buffer.asUint8List(), px, px);
  } else {
    final png = await img.toByteData(format: ui.ImageByteFormat.png);
    bytes = png!.buffer.asUint8List();
  }
  File(path)
    ..parent.createSync(recursive: true)
    ..writeAsBytesSync(bytes);
}

/// 알파 채널 없는 RGB PNG (App Store 는 알파가 있는 앱 아이콘을 거부한다). 바탕이 불투명이라 알파는 버린다.
Uint8List _rgbPng(Uint8List rgba, int w, int h) {
  final rows = BytesBuilder();
  for (var y = 0; y < h; y++) {
    rows.addByte(0); // 필터 없음
    for (var x = 0; x < w; x++) {
      final i = (y * w + x) * 4;
      rows.add([rgba[i], rgba[i + 1], rgba[i + 2]]);
    }
  }
  Uint8List chunk(String type, List<int> data) {
    final t = type.codeUnits;
    final len = ByteData(4)..setUint32(0, data.length);
    final crc = ByteData(4)..setUint32(0, _crc32([...t, ...data]));
    return Uint8List.fromList([...len.buffer.asUint8List(), ...t, ...data, ...crc.buffer.asUint8List()]);
  }

  final ihdr = ByteData(13)
    ..setUint32(0, w)
    ..setUint32(4, h)
    ..setUint8(8, 8) // 8bit
    ..setUint8(9, 2); // 색 형식 2 = RGB
  return Uint8List.fromList([
    0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
    ...chunk('IHDR', ihdr.buffer.asUint8List()),
    ...chunk('IDAT', ZLibEncoder().convert(rows.takeBytes())),
    ...chunk('IEND', const []),
  ]);
}

int _crc32(List<int> data) {
  var c = 0xFFFFFFFF;
  for (final b in data) {
    c ^= b;
    for (var k = 0; k < 8; k++) {
      c = (c & 1) != 0 ? 0xEDB88320 ^ (c >> 1) : c >> 1;
    }
  }
  return c ^ 0xFFFFFFFF;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('앱 아이콘 PNG', () async {
    await _loadFont();
    for (final px in [1024, 512, 128]) {
      await _write('assets/icon/app_icon_$px.png', px);
    }
    const res = 'android/app/src/main/res';
    const legacy = {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192};
    const adaptive = {'mdpi': 108, 'hdpi': 162, 'xhdpi': 216, 'xxhdpi': 324, 'xxxhdpi': 432};
    for (final e in legacy.entries) {
      await _write('$res/mipmap-${e.key}/ic_launcher.png', e.value);
    }
    for (final e in adaptive.entries) {
      await _write('$res/mipmap-${e.key}/ic_launcher_foreground.png', e.value, scale: _adaptiveScale);
    }
    // iOS: Contents.json 의 파일명 그대로 덮어쓴다 (알파 없는 RGB)
    const ios = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
    const iosSizes = {
      '20x20@1x': 20, '20x20@2x': 40, '20x20@3x': 60,
      '29x29@1x': 29, '29x29@2x': 58, '29x29@3x': 87,
      '40x40@1x': 40, '40x40@2x': 80, '40x40@3x': 120,
      '60x60@2x': 120, '60x60@3x': 180,
      '76x76@1x': 76, '76x76@2x': 152,
      '83.5x83.5@2x': 167,
      '1024x1024@1x': 1024,
    };
    for (final e in iosSizes.entries) {
      await _write('$ios/Icon-App-${e.key}.png', e.value, opaque: true);
    }
    expect(File('assets/icon/app_icon_1024.png').existsSync(), isTrue);
  });
}
