import 'package:faria2/core/update_service.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _releaseJson({
  String tag = 'v1.0.8',
  bool includeLinux = true,
  bool includeWindows = true,
}) {
  return <String, dynamic>{
    'tag_name': tag,
    'html_url': 'https://github.com/lbfatcgf/faria2/releases/tag/$tag',
    'body': 'Release notes',
    'assets': <dynamic>[
      if (includeLinux)
        <String, dynamic>{
          'name': 'faria2-1.0.8-linux-x64.tar.gz',
          'browser_download_url':
              'https://github.com/lbfatcgf/faria2/releases/download/$tag/faria2-1.0.8-linux-x64.tar.gz',
          'size': 123,
          'digest': 'sha256:abc',
        },
      if (includeWindows)
        <String, dynamic>{
          'name': 'faria2-1.0.8-windows-x64.zip',
          'browser_download_url':
              'https://github.com/lbfatcgf/faria2/releases/download/$tag/faria2-1.0.8-windows-x64.zip',
          'size': 456,
          'digest': null,
        },
    ],
  };
}

void main() {
  test('compares dotted versions', () {
    expect(UpdateService.isNewerVersion('v1.0.8', '1.0.7'), isTrue);
    expect(UpdateService.isNewerVersion('1.0.10', '1.0.9'), isTrue);
    expect(UpdateService.isNewerVersion('v1.0.6', '1.0.7'), isFalse);
    expect(UpdateService.isNewerVersion('1.0.5', '1.0.7'), isFalse);
  });

  test('parses a newer release and selects the platform asset', () {
    final release = UpdateService.parseRelease(
      _releaseJson(),
      currentVersion: '1.0.7',
      os: 'linux',
      arch: 'x64',
    );
    expect(release, isNotNull);
    expect(release!.version, '1.0.8');
    expect(release.tagName, 'v1.0.8');
    expect(release.notes, 'Release notes');
    expect(release.asset.name, 'faria2-1.0.8-linux-x64.tar.gz');
    expect(release.asset.digest, 'sha256:abc');
    expect(release.asset.url.scheme, 'https');
  });

  test('keeps separate assets for Windows', () {
    final release = UpdateService.parseRelease(
      _releaseJson(),
      currentVersion: '1.0.7',
      os: 'windows',
      arch: 'x64',
    );
    expect(release!.asset.name, 'faria2-1.0.8-windows-x64.zip');
  });

  test('returns null when the release is not newer', () {
    final release = UpdateService.parseRelease(
      _releaseJson(tag: 'v1.0.7'),
      currentVersion: '1.0.7',
      os: 'linux',
      arch: 'x64',
    );
    expect(release, isNull);
  });

  test('throws when the platform asset is missing', () {
    expect(
      () => UpdateService.parseRelease(
        _releaseJson(includeLinux: false),
        currentVersion: '1.0.7',
        os: 'linux',
        arch: 'x64',
      ),
      throwsA(isA<UpdateException>()),
    );
  });
}
