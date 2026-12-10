import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

import 'app_version.dart';
import 'download_client.dart';
import 'localization.dart';
import 'network_proxy.dart';

/// Release information from GitHub.
class AppRelease {
  const AppRelease({
    required this.version,
    required this.tagName,
    required this.htmlUrl,
    required this.asset,
    this.notes,
  });

  final String version;
  final String tagName;
  final String htmlUrl;
  final String? notes;
  final UpdateAsset asset;
}

/// One downloadable release asset.
class UpdateAsset {
  const UpdateAsset({
    required this.name,
    required this.url,
    this.size,
    this.digest,
  });

  final String name;
  final Uri url;
  final int? size;

  /// GitHub digest, for example `sha256:...`.
  final String? digest;
}

/// Raised when an update cannot be checked, downloaded or installed.
class UpdateException implements Exception {
  UpdateException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Manual update support.
///
/// The service is only invoked from the settings page. It never checks or
/// installs updates in the background.
class UpdateService {
  UpdateService({required this.cacheDir});

  static const String releaseApi =
      'https://api.github.com/repos/lbfatcgf/faria2/releases/latest';

  final Directory cacheDir;

  /// Returns the latest release when it is newer than [currentVersion].
  Future<AppRelease?> checkForUpdates({
    required String currentVersion,
    required NetworkProxy proxy,
  }) async {
    if (!proxy.isValid) {
      throw UpdateException(appL10n.proxyInvalid);
    }
    final client = proxy.createClient();
    try {
      final response = await client
          .get(
            Uri.parse(releaseApi),
            headers: <String, String>{
              'Accept': 'application/vnd.github+json',
              'User-Agent': 'faria2/$currentVersion',
            },
          )
          .timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) {
        throw UpdateException(appL10n.updateGithubStatus(response.statusCode));
      }
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        throw UpdateException(appL10n.updateInvalidResponse);
      }
      return parseRelease(decoded, currentVersion: currentVersion);
    } on UpdateException {
      rethrow;
    } on Object catch (error) {
      throw UpdateException(appL10n.updateNetworkFailed('$error'));
    } finally {
      client.close();
    }
  }

  /// Parses a GitHub release response. Exposed for tests.
  static AppRelease? parseRelease(
    Map<String, dynamic> json, {
    required String currentVersion,
    String? os,
    String? arch,
  }) {
    final tag = json['tag_name'];
    if (tag is! String || tag.isEmpty) {
      throw UpdateException(appL10n.updateInvalidResponse);
    }
    final version = normalizeVersion(tag);
    if (!isNewerVersion(version, currentVersion)) {
      return null;
    }
    final rawAssets = json['assets'];
    final assets = <UpdateAsset>[];
    if (rawAssets is List) {
      for (final raw in rawAssets) {
        if (raw is! Map) {
          continue;
        }
        final name = raw['name'];
        final url = raw['browser_download_url'];
        if (name is! String || url is! String) {
          continue;
        }
        final parsed = Uri.tryParse(url);
        if (parsed == null) {
          continue;
        }
        assets.add(
          UpdateAsset(
            name: name,
            url: parsed,
            size: raw['size'] is int ? raw['size'] as int : null,
            digest: raw['digest'] is String ? raw['digest'] as String : null,
          ),
        );
      }
    }
    final asset = _selectAsset(assets, os: os, arch: arch);
    if (asset == null) {
      throw UpdateException(appL10n.updateNoAsset);
    }
    return AppRelease(
      version: version,
      tagName: tag,
      htmlUrl: json['html_url'] is String ? json['html_url'] as String : '',
      notes: json['body'] is String ? json['body'] as String : null,
      asset: asset,
    );
  }

  /// Compares dotted versions such as `v1.0.7` and `1.0.6`.
  static bool isNewerVersion(String latest, String current) {
    final left = _versionParts(latest);
    final right = _versionParts(current);
    final length = left.length > right.length ? left.length : right.length;
    for (var i = 0; i < length; i++) {
      final a = i < left.length ? left[i] : 0;
      final b = i < right.length ? right[i] : 0;
      if (a != b) {
        return a > b;
      }
    }
    return false;
  }

  static String normalizeVersion(String value) {
    var version = value.trim();
    if (version.startsWith('v') || version.startsWith('V')) {
      version = version.substring(1);
    }
    return version;
  }

  /// Downloads, verifies and stages [release], then launches an installer that
  /// replaces the current app directory after faria2 exits and restarts it.
  Future<void> downloadAndInstall(
    AppRelease release, {
    required NetworkProxy proxy,
    void Function(double progress)? onProgress,
    Directory? targetDirectory,
    bool launchInstaller = true,
  }) async {
    if (!proxy.isValid) {
      throw UpdateException(appL10n.proxyInvalid);
    }
    final target = targetDirectory ?? File(Platform.resolvedExecutable).parent;
    await _ensureWritable(target.parent);

    final updateRoot = Directory(
      p.join(cacheDir.path, 'update', release.version),
    );
    if (await updateRoot.exists()) {
      await updateRoot.delete(recursive: true);
    }
    await updateRoot.create(recursive: true);

    final archive = File(p.join(updateRoot.path, release.asset.name));
    final client = DownloadClient(
      client: proxy.createClient(),
      userAgent: 'faria2/$appVersion',
    );
    try {
      await client.download(
        release.asset.url,
        archive,
        onProgress: (received, total) {
          final fullSize = total ?? release.asset.size;
          if (fullSize != null && fullSize > 0) {
            onProgress?.call((received / fullSize).clamp(0.0, 1.0));
          }
        },
      );
    } finally {
      client.close();
    }

    await _verifyDigest(archive, release.asset.digest);

    final extractDir = Directory(p.join(updateRoot.path, 'extract'));
    await extractDir.create(recursive: true);
    try {
      await extractFileToDisk(archive.path, extractDir.path);
    } on Object {
      throw UpdateException(appL10n.updateArchiveInvalid);
    }

    final source = _findSourceDirectory(extractDir);
    final executableName = Platform.isWindows ? 'faria2.exe' : 'faria2';
    if (!await File(p.join(source.path, executableName)).exists()) {
      throw UpdateException(appL10n.updateMissingExecutable);
    }

    final newDir = Directory(
      p.join(target.parent.path, '${p.basename(target.path)}.new'),
    );
    final oldDir = Directory(
      p.join(target.parent.path, '${p.basename(target.path)}.old'),
    );
    if (await newDir.exists()) {
      await newDir.delete(recursive: true);
    }
    try {
      if (Platform.isWindows) {
        await _copyDirectory(source, newDir);
      } else {
        final result = await Process.run('cp', <String>[
          '-a',
          source.path,
          newDir.path,
        ]);
        if (result.exitCode != 0) {
          throw UpdateException(
            appL10n.updatePrepareFailed('${result.stderr}'.trim()),
          );
        }
      }
    } on UpdateException {
      rethrow;
    } on Object catch (error) {
      throw UpdateException(appL10n.updatePrepareFailed('$error'));
    }
    final newExecutable = File(p.join(newDir.path, executableName));
    if (!await newExecutable.exists()) {
      throw UpdateException(appL10n.updateMissingExecutable);
    }
    if (!Platform.isWindows) {
      final chmod = await Process.run('chmod', <String>[
        '755',
        newExecutable.path,
      ]);
      if (chmod.exitCode != 0) {
        throw UpdateException(appL10n.updatePrepareFailed('${chmod.stderr}'));
      }
    }

    final script = Platform.isWindows
        ? await _writeWindowsInstaller(target, newDir, oldDir, updateRoot)
        : await _writeLinuxInstaller(target, newDir, oldDir, updateRoot);
    if (launchInstaller) {
      await _launchInstaller(script);
    }
  }

  static UpdateAsset? _selectAsset(
    List<UpdateAsset> assets, {
    String? os,
    String? arch,
  }) {
    final osTag = os ?? _osTag;
    final archTag = arch ?? _archTag;
    if (osTag == null || archTag == null) {
      return null;
    }
    final marker = '-$osTag-$archTag.';
    for (final asset in assets) {
      if (asset.name.contains(marker)) {
        return asset;
      }
    }
    return null;
  }

  static String? get _osTag {
    if (Platform.isLinux) {
      return 'linux';
    }
    if (Platform.isWindows) {
      return 'windows';
    }
    return null;
  }

  static String? get _archTag {
    final abi = Abi.current();
    if (abi == Abi.linuxX64 || abi == Abi.windowsX64) {
      return 'x64';
    }
    if (abi == Abi.linuxArm64) {
      return 'arm64';
    }
    return null;
  }

  static List<int> _versionParts(String value) {
    return normalizeVersion(value).split(RegExp(r'[.+-]')).map((part) {
      final match = RegExp(r'^\d+').firstMatch(part);
      return match == null ? 0 : int.tryParse(match.group(0)!) ?? 0;
    }).toList();
  }

  Future<void> _verifyDigest(File archive, String? digest) async {
    if (digest == null || digest.isEmpty) {
      return;
    }
    final expected = digest.contains(':')
        ? digest.substring(digest.indexOf(':') + 1)
        : digest;
    final actual = sha256.convert(await archive.readAsBytes()).toString();
    if (actual.toLowerCase() != expected.toLowerCase()) {
      throw UpdateException(appL10n.updateDigestMismatch);
    }
  }

  Directory _findSourceDirectory(Directory extractDir) {
    final preferred = Directory(p.join(extractDir.path, 'faria2'));
    if (preferred.existsSync()) {
      return preferred;
    }
    final entries = extractDir.listSync().whereType<Directory>().toList();
    if (entries.length == 1) {
      return entries.first;
    }
    return extractDir;
  }

  Future<void> _ensureWritable(Directory directory) async {
    final probe = File(p.join(directory.path, '.faria2-update-probe-$pid'));
    try {
      await probe.writeAsString('probe');
      await probe.delete();
    } on Object {
      throw UpdateException(appL10n.updateTargetNotWritable);
    }
  }

  Future<void> _copyDirectory(Directory source, Directory destination) async {
    await destination.create(recursive: true);
    await for (final entity in source.list(
      recursive: true,
      followLinks: false,
    )) {
      final relative = p.relative(entity.path, from: source.path);
      final targetPath = p.join(destination.path, relative);
      if (entity is Directory) {
        await Directory(targetPath).create(recursive: true);
      } else if (entity is File) {
        await Directory(p.dirname(targetPath)).create(recursive: true);
        await entity.copy(targetPath);
      }
    }
  }

  Future<File> _writeLinuxInstaller(
    Directory target,
    Directory newDir,
    Directory oldDir,
    Directory updateRoot,
  ) async {
    final script = File(p.join(updateRoot.path, 'install.sh'));
    final log = p.join(updateRoot.path, 'install.log');
    final content =
        '''#!/bin/sh
set -u
target=${_shQuote(target.path)}
new=${_shQuote(newDir.path)}
old=${_shQuote(oldDir.path)}
log=${_shQuote(log)}
while kill -0 $pid 2>/dev/null; do sleep 0.2; done
sleep 0.4
{
  if [ -d "\$old" ]; then
    rm -rf "\$old" || { nohup "\$target/faria2" >/dev/null 2>&1 & exit 1; }
  fi
  if ! mv "\$target" "\$old"; then
    nohup "\$target/faria2" >/dev/null 2>&1 &
    exit 1
  fi
  if mv "\$new" "\$target"; then
    cd "\$target" || exit 1
    nohup ./faria2 >/dev/null 2>&1 &
  else
    mv "\$old" "\$target"
    nohup "\$target/faria2" >/dev/null 2>&1 &
    exit 1
  fi
} >> "\$log" 2>&1
''';
    await script.writeAsString(content, flush: true);
    final chmod = await Process.run('chmod', <String>['755', script.path]);
    if (chmod.exitCode != 0) {
      throw UpdateException(appL10n.updatePrepareFailed('${chmod.stderr}'));
    }
    return script;
  }

  Future<File> _writeWindowsInstaller(
    Directory target,
    Directory newDir,
    Directory oldDir,
    Directory updateRoot,
  ) async {
    final script = File(p.join(updateRoot.path, 'install.ps1'));
    final log = p.join(updateRoot.path, 'install.log');
    final content =
        '''\$ErrorActionPreference = 'Stop'
\$targetPid = $pid
while (Get-Process -Id \$targetPid -ErrorAction SilentlyContinue) { Start-Sleep -Milliseconds 300 }
Start-Sleep -Milliseconds 500
\$target = ${_psQuote(target.path)}
\$new = ${_psQuote(newDir.path)}
\$old = ${_psQuote(oldDir.path)}
\$log = ${_psQuote(log)}
try {
  if (Test-Path -LiteralPath \$old) { Remove-Item -LiteralPath \$old -Recurse -Force }
  Move-Item -LiteralPath \$target -Destination \$old
  Move-Item -LiteralPath \$new -Destination \$target
  Start-Process -FilePath (Join-Path \$target 'faria2.exe') -WorkingDirectory \$target
} catch {
  Add-Content -LiteralPath \$log -Value \$_.Exception.ToString()
  if ((Test-Path -LiteralPath \$old) -and -not (Test-Path -LiteralPath \$target)) {
    Move-Item -LiteralPath \$old -Destination \$target
  }
  Start-Process -FilePath (Join-Path \$target 'faria2.exe') -WorkingDirectory \$target
}
''';
    await script.writeAsString(content, flush: true);
    return script;
  }

  Future<void> _launchInstaller(File script) async {
    try {
      if (Platform.isWindows) {
        await Process.start(
          'powershell.exe',
          <String>[
            '-NoProfile',
            '-ExecutionPolicy',
            'Bypass',
            '-WindowStyle',
            'Hidden',
            '-File',
            script.path,
          ],
          workingDirectory: script.parent.path,
          mode: ProcessStartMode.detached,
        );
      } else {
        await Process.start(
          '/bin/sh',
          <String>[script.path],
          workingDirectory: script.parent.path,
          mode: ProcessStartMode.detached,
        );
      }
    } on Object catch (error) {
      throw UpdateException(appL10n.updatePrepareFailed('$error'));
    }
  }

  String _shQuote(String value) => "'${value.replaceAll("'", "'\\''")}'";

  String _psQuote(String value) => "'${value.replaceAll("'", "''")}'";
}
