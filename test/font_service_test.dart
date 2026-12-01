import 'dart:io';

import 'package:faria2/core/font_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:system_fonts/system_fonts.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('system fonts can be discovered and loaded', () async {
    final cache = await Directory.systemTemp.createTemp('faria2_fonts');
    addTearDown(() => cache.delete(recursive: true));
    final service = FontService(cacheDir: cache);
    final fonts = service.systemFonts;
    if (fonts.isEmpty) {
      return;
    }
    expect(fonts, isNotEmpty);
    final sorted = List<String>.of(fonts)
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    expect(fonts, orderedEquals(sorted));
    final loaded = await service.loadSystemFont(fonts.first);
    expect(loaded, fonts.first);
  });

  test('third-party font files are copied and loaded', () async {
    final cache = await Directory.systemTemp.createTemp('faria2_fonts');
    addTearDown(() => cache.delete(recursive: true));
    final service = FontService(cacheDir: cache);
    final fonts = service.systemFonts;
    if (fonts.isEmpty) {
      return;
    }
    final sourcePath = SystemFonts().getFontMap()[fonts.first];
    if (sourcePath == null) {
      return;
    }
    final copied = File(p.join(cache.path, p.basename(sourcePath)));
    await File(sourcePath).copy(copied.path);
    final family = await service.loadFontFile(copied.path);
    expect(family, isNotNull);
    expect(await service.loadFontFile(copied.path), family);
  });

  test('missing or unsupported font files return null', () async {
    final cache = await Directory.systemTemp.createTemp('faria2_fonts');
    addTearDown(() => cache.delete(recursive: true));
    final service = FontService(cacheDir: cache);
    expect(await service.loadFontFile('/no/such/font.ttf'), isNull);
    final text = File('${cache.path}/font.txt');
    await text.writeAsString('not a font');
    expect(await service.loadFontFile(text.path), isNull);
  });
}
