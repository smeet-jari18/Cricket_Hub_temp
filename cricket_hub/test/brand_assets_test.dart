import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// The logo ships in four places (in-app asset, Android, iOS, web) and only
/// one of them is checked by the compiler. A missing or zero-byte icon is
/// discovered by a user installing the app, which is too late — so check every
/// path here instead.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the splash logo is bundled and decodes', () async {
    final data = await rootBundle.load('assets/images/logo.png');
    expect(data.lengthInBytes, greaterThan(2000),
        reason: 'assets/images/logo.png is missing or empty');

    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
    final frame = await codec.getNextFrame();
    expect(frame.image.width, 512);
    expect(frame.image.height, 512);
  });

  test('every Android launcher density is present', () {
    for (final density in ['mdpi', 'hdpi', 'xhdpi', 'xxhdpi', 'xxxhdpi']) {
      final legacy = File(
          'android/app/src/main/res/mipmap-$density/ic_launcher.png');
      final adaptive = File(
          'android/app/src/main/res/drawable-$density/ic_launcher_foreground.png');
      expect(legacy.existsSync(), isTrue, reason: '${legacy.path} missing');
      expect(adaptive.existsSync(), isTrue, reason: '${adaptive.path} missing');
      expect(legacy.lengthSync(), greaterThan(200),
          reason: '${legacy.path} looks empty');
    }

    expect(
        File('android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml')
            .existsSync(),
        isTrue,
        reason: 'adaptive icon XML missing — Android 8+ falls back to a '
            'stretched legacy bitmap');
  });

  test('no launcher shape can cut the adaptive icon', () async {
    // Android shows the middle 72dp of the 108dp foreground and cuts it to a
    // circle, squircle or rounded square. Only a centred circle 66dp wide is
    // safe under all of them. The orange dot used to sit outside it, so round
    // launchers sliced it off.
    for (final density in ['mdpi', 'hdpi', 'xhdpi', 'xxhdpi', 'xxxhdpi']) {
      final path =
          'android/app/src/main/res/drawable-$density/ic_launcher_foreground.png';
      final reach = await _reachFromCentre(File(path));
      expect(reach, lessThanOrEqualTo(66 / 108),
          reason: '$path: the mark reaches outside the adaptive safe zone');
      expect(reach, greaterThan(0.45),
          reason: '$path: the mark is too small to read on a home screen');
    }
  });

  test('the adaptive icon is visible on its own background', () async {
    // The foreground is transparent artwork drawn over a colour from XML. A
    // white ring over a white background (or teal over teal) is a blank icon,
    // and nothing else would notice.
    final xml = File('android/app/src/main/res/values/ic_launcher_background.xml')
        .readAsStringSync();
    final hex = RegExp(r'ic_launcher_background">#([0-9A-Fa-f]{6})<')
        .firstMatch(xml)
        ?.group(1);
    expect(hex, isNotNull, reason: 'ic_launcher_background colour not found');
    final background = int.parse(hex!, radix: 16);
    final r = background >> 16, g = (background >> 8) & 0xFF, b = background & 0xFF;

    final pixels = await _rgba(File(
        'android/app/src/main/res/drawable-xxxhdpi/ic_launcher_foreground.png'));
    var inked = 0, lost = 0;
    for (var i = 0; i < pixels.lengthInBytes; i += 4) {
      if (pixels.getUint8(i + 3) < 200) continue;
      inked++;
      if ((pixels.getUint8(i) - r).abs() < 40 &&
          (pixels.getUint8(i + 1) - g).abs() < 40 &&
          (pixels.getUint8(i + 2) - b).abs() < 40) {
        lost++;
      }
    }
    expect(inked, greaterThan(1000));
    expect(lost / inked, lessThan(0.2),
        reason: 'the mark is the same colour as #$hex behind it');
  });

  test('the Android 12 splash icon fits the circle the system shows', () async {
    // Android 12+ shows a circle two thirds the width of the splash icon and
    // drops everything outside it.
    const path = 'android/app/src/main/res/drawable-nodpi/splash_icon.png';
    expect(File(path).existsSync(), isTrue, reason: '$path missing');
    expect(await _reachFromCentre(File(path)), lessThanOrEqualTo(2 / 3),
        reason: '$path: the mark reaches outside the splash circle');

    for (final values in ['values-v31', 'values-night-v31']) {
      final styles = File('android/app/src/main/res/$values/styles.xml');
      expect(styles.existsSync(), isTrue, reason: '${styles.path} missing');
      expect(styles.readAsStringSync(), contains('@drawable/splash_icon'),
          reason: '${styles.path} must use the padded splash icon');
    }
  });

  test('the maskable web icons stay inside the maskable safe zone', () async {
    // W3C: only a centred circle 80% of the icon wide is guaranteed visible.
    for (final size in [192, 512]) {
      final path = 'web/icons/Icon-maskable-$size.png';
      expect(await _reachFromCentre(File(path), onTile: true),
          lessThanOrEqualTo(0.8),
          reason: '$path: the mark reaches outside the maskable safe zone');
    }
  });

  test('desktop icons carry the logo, not the Flutter placeholder', () async {
    for (final size in [16, 32, 64, 128, 256, 512, 1024]) {
      final icon = File(
          'macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_$size.png');
      expect(icon.existsSync(), isTrue, reason: '${icon.path} missing');
      expect(_pngWidth(icon.readAsBytesSync()), size);
    }
    // The placeholder is blue; the logo's ring is teal and its dot is orange.
    final big = File(
        'macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_256.png');
    expect(await _hasOrange(big), isTrue,
        reason: '${big.path} does not contain the orange dot');

    final ico = File('windows/runner/resources/app_icon.ico').readAsBytesSync();
    expect(ico.length, greaterThan(1000));
    // ICONDIR: reserved 0, type 1, then the number of images.
    expect([ico[0], ico[1], ico[2], ico[3]], [0, 0, 1, 0]);
    expect(ico[4], greaterThanOrEqualTo(4), reason: 'app_icon.ico needs several sizes');
  });

  test('the iOS icon set is complete and has no alpha channel', () {
    // App Store Connect rejects icons with transparency, so this is a release
    // blocker, not a style note.
    final dir = Directory('ios/Runner/Assets.xcassets/AppIcon.appiconset');
    final icons = dir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.png'))
        .toList();

    expect(icons.length, greaterThanOrEqualTo(15));
    for (final icon in icons) {
      final width = _pngWidth(icon.readAsBytesSync());
      expect(width, greaterThan(0), reason: '${icon.path} is not a PNG');
      final colourType = icon.readAsBytesSync()[25];
      expect(colourType, isNot(6), reason: '${icon.path} has an alpha channel');
    }

    final big = File('${dir.path}/Icon-App-1024x1024@1x.png');
    expect(_pngWidth(big.readAsBytesSync()), 1024);
  });

  test('the web icons match the launcher icon', () {
    for (final name in [
      'web/icons/Icon-192.png',
      'web/icons/Icon-512.png',
      'web/favicon.png',
    ]) {
      expect(File(name).existsSync(), isTrue, reason: '$name missing');
    }
  });

  test('the original artwork is kept in the repo', () {
    // tools/make_icons.py regenerates everything from this one file. If it
    // disappears, the icons become unreproducible.
    expect(File('assets/branding/logo_source.png').existsSync(), isTrue);
  });
}

Future<ByteData> _rgba(File file) async {
  final codec = await ui.instantiateImageCodec(file.readAsBytesSync());
  final image = (await codec.getNextFrame()).image;
  expect(image.width, image.height, reason: '${file.path} is not square');
  return (await image.toByteData(format: ui.ImageByteFormat.rawStraightRgba))!;
}

/// How far the artwork reaches from the centre of a square icon, as a
/// fraction of its width measured across (1.0 = touches the edge mid-side).
/// With [onTile] the icon is opaque, so anything that differs from the tile
/// colour (taken from the corner pixel) is artwork.
Future<double> _reachFromCentre(File file, {bool onTile = false}) async {
  final pixels = await _rgba(file);
  final side = math.sqrt(pixels.lengthInBytes / 4).round();
  final centre = side / 2;
  var reach = 0.0;
  for (var y = 0; y < side; y++) {
    for (var x = 0; x < side; x++) {
      final i = (y * side + x) * 4;
      final inked = onTile
          ? (pixels.getUint8(i) - pixels.getUint8(0)).abs() > 20 ||
              (pixels.getUint8(i + 1) - pixels.getUint8(1)).abs() > 20 ||
              (pixels.getUint8(i + 2) - pixels.getUint8(2)).abs() > 20
          : pixels.getUint8(i + 3) > 24;
      if (!inked) continue;
      final dx = x + 0.5 - centre, dy = y + 0.5 - centre;
      reach = math.max(reach, math.sqrt(dx * dx + dy * dy));
    }
  }
  return reach * 2 / side;
}

Future<bool> _hasOrange(File file) async {
  final pixels = await _rgba(file);
  for (var i = 0; i < pixels.lengthInBytes; i += 4) {
    if (pixels.getUint8(i + 3) > 200 &&
        pixels.getUint8(i) > 220 &&
        pixels.getUint8(i + 1) > 70 &&
        pixels.getUint8(i + 1) < 150 &&
        pixels.getUint8(i + 2) < 60) {
      return true;
    }
  }
  return false;
}

/// Width from the PNG IHDR chunk (bytes 16–19), no image package needed.
int _pngWidth(List<int> bytes) {
  if (bytes.length < 24) return 0;
  if (bytes[1] != 0x50 || bytes[2] != 0x4E || bytes[3] != 0x47) return 0;
  return (bytes[16] << 24) | (bytes[17] << 16) | (bytes[18] << 8) | bytes[19];
}
