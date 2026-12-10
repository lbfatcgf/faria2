import 'dart:io';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:faria2/core/network_proxy.dart';
import 'package:faria2/core/update_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  test(
    'downloads, verifies and stages an update without launching it',
    () async {
      final archive = Archive()
        ..addFile(
          ArchiveFile('faria2/faria2', 4, <int>[0x46, 0x41, 0x52, 0x32]),
        )
        ..addFile(
          ArchiveFile('faria2/data.txt', 4, <int>[0x64, 0x61, 0x74, 0x61]),
        );
      final zipBytes = ZipEncoder().encode(archive);
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      server.listen((request) async {
        request.response.headers.contentType = ContentType.binary;
        request.response.add(zipBytes);
        await request.response.close();
      });

      final root = await Directory.systemTemp.createTemp('faria2_update_test');
      addTearDown(() => root.delete(recursive: true));
      final appDir = Directory(p.join(root.path, 'faria2'));
      await appDir.create();
      await File(p.join(appDir.path, 'old.txt')).writeAsString('old');
      final cache = Directory(p.join(root.path, 'cache'));

      final release = AppRelease(
        version: '1.0.7',
        tagName: 'v1.0.7',
        htmlUrl: 'https://example.test/release',
        asset: UpdateAsset(
          name: 'faria2-1.0.7-linux-x64.zip',
          url: Uri.parse('http://127.0.0.1:${server.port}/update.zip'),
          size: zipBytes.length,
          digest: 'sha256:${sha256.convert(zipBytes)}',
        ),
      );
      final progress = <double>[];

      await UpdateService(cacheDir: cache).downloadAndInstall(
        release,
        proxy: const NetworkProxy(enabled: false, address: ''),
        targetDirectory: appDir,
        launchInstaller: false,
        onProgress: progress.add,
      );

      final staged = Directory(p.join(root.path, 'faria2.new'));
      expect(await File(p.join(staged.path, 'faria2')).exists(), isTrue);
      expect(
        await File(p.join(staged.path, 'data.txt')).readAsString(),
        'data',
      );
      expect(progress, isNotEmpty);
      expect(progress.last, closeTo(1, 0.0001));
    },
  );
}
