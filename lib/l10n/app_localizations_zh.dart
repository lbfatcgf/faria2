// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get retry => '重试';

  @override
  String get cancel => '取消';

  @override
  String get save => '保存';

  @override
  String get delete => '删除';

  @override
  String get settings => '设置';

  @override
  String get close => '关闭';

  @override
  String get minimize => '最小化';

  @override
  String get maximize => '最大化';

  @override
  String get restore => '还原';

  @override
  String get unknown => '未知';

  @override
  String get unknownError => '未知错误';

  @override
  String get idle => '空闲';

  @override
  String get running => '运行中';

  @override
  String get notFound => '尚未找到';

  @override
  String get enabled => '已启用';

  @override
  String get disabled => '未启用';

  @override
  String get appInitializing => '正在初始化下载引擎…';

  @override
  String get appStartupFailed => 'faria2 无法启动';

  @override
  String get appUnsupportedPlatform => 'faria2 目前仅支持 Windows 与 Linux。';

  @override
  String get trayUnavailableLog => '系统托盘不可用，关闭窗口时将退出。';

  @override
  String get downloadList => '下载列表';

  @override
  String get openDownloadFolder => '打开下载目录';

  @override
  String get pauseAll => '全部暂停';

  @override
  String get resumeAll => '全部继续';

  @override
  String get clearCompleted => '清除已结束记录';

  @override
  String get newDownload => '新建下载';

  @override
  String get noDownloadsTitle => '还没有下载任务';

  @override
  String get noDownloadsHint => '点击“新建下载”，添加 HTTP/HTTPS/FTP/磁力链接或种子文件。';

  @override
  String get removeAndDeleteFilesTitle => '移除并删除文件？';

  @override
  String get engineNotReady => 'aria2 引擎尚未就绪，请稍后再试';

  @override
  String unrecognizedInput(String input) {
    return '无法识别的链接或文件：$input';
  }

  @override
  String tasksAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已添加 $count 个任务',
    );
    return '$_temp0';
  }

  @override
  String addFailed(String error) {
    return '添加失败：$error';
  }

  @override
  String get copiedDownloadLink => '已复制下载链接';

  @override
  String get taskRemoved => '已移除任务';

  @override
  String taskRemovedWithFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已移除任务并删除 $count 个文件',
    );
    return '$_temp0';
  }

  @override
  String operationFailed(String error) {
    return '操作失败：$error';
  }

  @override
  String get pausedAll => '已暂停全部任务';

  @override
  String get resumedAll => '已继续全部任务';

  @override
  String get clearedCompleted => '已清除已结束记录';

  @override
  String deleteAllFilesConfirm(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '将删除“$name”的全部 $count 个文件，此操作无法撤销。',
    );
    return '$_temp0';
  }

  @override
  String deleteFileConfirm(String name) {
    return '将删除“$name”的下载文件，此操作无法撤销。';
  }

  @override
  String get taskStateMetadata => '正在获取元数据';

  @override
  String get taskStateDownloading => '下载中';

  @override
  String get taskStateWaiting => '等待中';

  @override
  String get taskStatePaused => '已暂停';

  @override
  String get taskStateComplete => '已完成';

  @override
  String get taskStateError => '出错';

  @override
  String get taskStateRemoved => '已移除';

  @override
  String get taskStateUnknown => '未知状态';

  @override
  String get moreActions => '更多操作';

  @override
  String get parsingMagnet => '正在解析磁力链接，获取文件列表…';

  @override
  String downloadFailedWithCode(String code) {
    return '下载失败（错误码 $code）';
  }

  @override
  String completedWithSize(String size) {
    return '已完成 · $size';
  }

  @override
  String remainingTime(String time) {
    return '剩余 $time';
  }

  @override
  String connections(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 连接',
    );
    return '$_temp0';
  }

  @override
  String get resume => '继续';

  @override
  String get pause => '暂停';

  @override
  String get openContainingFolder => '打开所在文件夹';

  @override
  String get openFile => '打开文件';

  @override
  String get copyDownloadLink => '复制下载链接';

  @override
  String get removeTask => '移除任务';

  @override
  String get removeTaskWithFiles => '移除并删除文件';

  @override
  String get unnamedFile => '未命名文件';

  @override
  String activeWaiting(int active, int waiting) {
    return '活跃 $active · 等待 $waiting';
  }

  @override
  String get closeToTray => '关闭（最小化到托盘）';

  @override
  String transferSummary(String speed, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 活跃',
    );
    return '↓ $speed · $_temp0';
  }

  @override
  String get engineBootstrapFailedTitle => '下载引擎启动失败';

  @override
  String get enginePreparingTitle => '正在准备下载引擎';

  @override
  String get engineFirstStartHint =>
      '首次启动会自动下载 aria2 引擎到 faria2 的缓存目录，请保持网络畅通。';

  @override
  String engineProgressPercent(int percent) {
    return '已完成 $percent%';
  }

  @override
  String get engineInstallHint =>
      'faria2 会在缓存目录中安装 aria2。若网络不可用，也可以在设置中手动指定系统里已有的 aria2c。';

  @override
  String get retryStart => '重试启动';

  @override
  String get reinstallAria2 => '重新安装 aria2';

  @override
  String get openCacheDirectory => '打开缓存目录';

  @override
  String get viewLog => '查看日志';

  @override
  String cacheDirectory(String path) {
    return '缓存目录：$path';
  }

  @override
  String get downloadSection => '下载';

  @override
  String get defaultDownloadDir => '默认下载目录';

  @override
  String get chooseFolder => '选择文件夹';

  @override
  String get interfaceTheme => '界面主题';

  @override
  String get themeSystem => '跟随系统';

  @override
  String get themeLight => '浅色';

  @override
  String get themeDark => '深色';

  @override
  String get languageLabel => '界面语言';

  @override
  String get languageSystem => '跟随系统';

  @override
  String get languageChinese => '中文';

  @override
  String get languageEnglish => 'English';

  @override
  String get windowTraySection => '窗口与托盘';

  @override
  String get startMinimizedTitle => '启动时最小化到系统托盘';

  @override
  String get startMinimizedSubtitle => '启动后不显示主窗口，可从托盘菜单显示；托盘不可用时会自动显示窗口。';

  @override
  String get minimizeToTrayTitle => '关闭窗口时最小化到系统托盘';

  @override
  String get minimizeToTraySubtitle => '在后台继续下载；可通过托盘菜单重新打开窗口、暂停任务或退出。';

  @override
  String get trayHint =>
      '托盘图标依赖桌面环境支持（GNOME 需要 AppIndicator 扩展）。托盘不可用时，关闭窗口会直接退出应用。';

  @override
  String get aria2EngineSection => 'aria2 引擎';

  @override
  String get aria2cPathOptional => 'aria2c 路径（可选）';

  @override
  String get aria2cPathHint => '留空则由 faria2 自动查找或安装';

  @override
  String get chooseAria2c => '选择 aria2c';

  @override
  String get restartEngine => '重启引擎';

  @override
  String get connectionSpeedSection => '连接与速度';

  @override
  String get maxConcurrentDownloadsLabel => '最大同时下载数';

  @override
  String get maxConcurrentDownloadsDescription => '同时进行的下载任务数量';

  @override
  String get maxConnectionsPerServerLabel => '单服务器连接数';

  @override
  String get maxConnectionsPerServerDescription => '每个服务器允许的最大连接数';

  @override
  String get splitLabel => '分片数';

  @override
  String get splitDescription => '每个文件切分的下载分片数量';

  @override
  String get speedLimitOptional => '全局下载限速（可选）';

  @override
  String get speedLimitHint => '例如 1M、500K，留空表示不限速';

  @override
  String get rpcPortLabel => 'aria2 RPC 端口';

  @override
  String get rpcPortHint => '留空或 0 优先使用 16800，被占用时自动选择空闲端口';

  @override
  String get rpcSecretOptional => 'RPC 密钥（可选）';

  @override
  String get rpcSecretHint => '留空表示不启用密钥';

  @override
  String get rpcSecretHelper => 'aria2 RPC 仅监听 127.0.0.1；留空时本机任意程序均可调用。';

  @override
  String get copyKey => '复制密钥';

  @override
  String get regenerate => '重新生成';

  @override
  String get networkProxySection => '网络代理';

  @override
  String get useProxyTitle => '使用网络代理';

  @override
  String get useProxySubtitle => 'aria2c 与 faria2 的网络请求都会经过此代理';

  @override
  String get proxyAddressLabel => '代理地址';

  @override
  String get proxyAddressHint => '127.0.0.1:7890';

  @override
  String get proxyAddressHelper =>
      '支持 host:port 或 http://host:port；暂不支持 SOCKS 与认证代理。';

  @override
  String get defaultSubscriptionLinks => '默认订阅链接';

  @override
  String get extraSubscriptionLinks => '额外订阅链接';

  @override
  String get noExtraLinks => '暂无额外链接';

  @override
  String get deleteLink => '删除链接';

  @override
  String get addSubscriptionLink => '添加订阅链接';

  @override
  String get addSubscriptionLinkHint => 'https://example.com/trackers.txt';

  @override
  String get addLink => '添加链接';

  @override
  String get manualTracker => '手动 Tracker';

  @override
  String get manualTrackerHint =>
      'udp://tracker.example.com:6969/announce\n每行一个';

  @override
  String get manualTrackerHelp => '手动输入的 tracker 会与订阅链接获取的列表合并并去重，不会覆盖或影响订阅结果。';

  @override
  String get aboutSection => '关于';

  @override
  String get aboutDescription =>
      'faria2 是一个基于 aria2 的跨平台下载器。启动时自动寻找系统中的 aria2c；如果找不到，会为当前操作系统下载 aria2 并安装到 faria2 的缓存目录，然后以本地 RPC 模式启动 aria2c。';

  @override
  String cacheConfigDirs(String cache, String support) {
    return '缓存目录：$cache\n配置目录：$support';
  }

  @override
  String get licenseDescription =>
      'faria2 以 MIT 许可证发布。\naria2 是 GPLv2 软件，由 faria2 在运行时从官方发布渠道下载，不随应用一起分发。';

  @override
  String get openSourceLicenses => '开源许可';

  @override
  String get reinstallConfirmTitle => '重新安装 aria2？';

  @override
  String get reinstallConfirmBody =>
      '将删除缺省缓存目录中的 aria2 引擎，并在下次启动时重新下载安装。手动指定的 aria2c 路径会被清除。';

  @override
  String get reinstall => '重新安装';

  @override
  String get executable => '可执行文件';

  @override
  String get source => '来源';

  @override
  String get rpcPortInfo => 'RPC 端口';

  @override
  String get rpcAuth => 'RPC 认证';

  @override
  String get rpcAuthDisabled => '未启用（无密钥）';

  @override
  String get rpcAuthEnabled => '已启用';

  @override
  String get copyConnectionInfo => '复制连接信息';

  @override
  String get rpcNoKeyHint => '外部程序可直接连接；RPC 仅监听 127.0.0.1。';

  @override
  String get rpcKeyHint => '外部程序连接时需在 JSON-RPC 参数首位携带 token:<RPC 密钥>。';

  @override
  String get engineDirectory => '引擎目录';

  @override
  String skippedCandidates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已跳过 $count 个无法运行的 aria2c',
    );
    return '$_temp0';
  }

  @override
  String trackerSummary(int total, int url, int manual) {
    return '已合并 $total 个 tracker（订阅 $url + 手动 $manual）';
  }

  @override
  String trackerLastUpdated(String time) {
    return '最后更新：$time';
  }

  @override
  String get refreshTracker => '刷新 Tracker';

  @override
  String get proxyInvalid => '代理地址格式不正确，请使用 host:port 或 http://host:port';

  @override
  String invalidTracker(String tracker) {
    return '无效的 tracker：$tracker';
  }

  @override
  String settingsSaveFailed(String error) {
    return '保存失败：$error';
  }

  @override
  String get aria2Reinstalled => 'aria2 已重新安装';

  @override
  String reinstallFailed(String error) {
    return '重新安装失败：$error';
  }

  @override
  String get rpcKeyDisabledMessage => '当前未启用 RPC 密钥';

  @override
  String get rpcKeyCopied => '已复制 RPC 密钥';

  @override
  String get rpcKeyRegenerated => '已生成新的 RPC 密钥，保存后生效';

  @override
  String get engineNotStartedNoRpc => '引擎尚未启动，暂无 RPC 连接信息';

  @override
  String get rpcKeyDisabledLabel => 'RPC 密钥: 未启用';

  @override
  String rpcKeyLabel(String secret) {
    return 'RPC 密钥: $secret';
  }

  @override
  String get rpcInfoCopied => '已复制 RPC 连接信息';

  @override
  String get invalidSubscriptionUrl => '请输入有效的 http/https 订阅链接';

  @override
  String get subscriptionExists => '该订阅链接已存在';

  @override
  String get validateDownloadDirRequired => '请填写默认下载目录';

  @override
  String get validateFileNotFound => '文件不存在';

  @override
  String get validateSpeedLimit => '格式不正确，例如 1M 或 500K';

  @override
  String get validateRpcPort => '端口需在 0-65535 之间（0 表示自动）';

  @override
  String get validateProxy => '请输入 host:port 或 http://host:port';

  @override
  String get downloadLinksLabel => '下载链接';

  @override
  String get downloadLinksHint =>
      '每行一个链接，支持 HTTP/HTTPS/FTP/Magnet\n也可以粘贴本地 .torrent 文件路径';

  @override
  String get chooseTorrentFile => '选择种子文件';

  @override
  String get supportedFormatsHint =>
      '支持 HTTP、HTTPS、FTP、磁力链接以及 .torrent/.metalink 文件。';

  @override
  String get saveDirectoryLabel => '保存目录';

  @override
  String get saveFileNameOptional => '保存文件名（可选）';

  @override
  String get saveFileNameHint => '仅对单个链接有效';

  @override
  String get startDownload => '开始下载';

  @override
  String get enterLinkOrTorrent => '请输入下载链接，或选择一个 .torrent / .metalink 文件。';

  @override
  String get enterSaveDirectory => '请填写保存目录。';

  @override
  String get selectFile => '选择文件';

  @override
  String get selectFolder => '选择文件夹';

  @override
  String get upOneLevel => '上一级';

  @override
  String get refresh => '刷新';

  @override
  String get useThisFolder => '使用此文件夹';

  @override
  String get selectThisFolder => '选择此文件夹';

  @override
  String get noEntries => '这里没有可用的条目';

  @override
  String cannotReadFolder(String error) {
    return '无法读取文件夹：$error';
  }

  @override
  String get aria2SourceCustom => '用户指定';

  @override
  String get aria2SourceCache => 'faria2 缓存';

  @override
  String get aria2SourceSystem => '系统 PATH';

  @override
  String durationDays(int days, String hours, String minutes) {
    return '$days天 $hours:$minutes';
  }

  @override
  String get engineNotStarted => '尚未启动';

  @override
  String get enginePreparingSearch => '正在查找 aria2c…';

  @override
  String engineDownloadingMissing(String version) {
    return '未找到 aria2c，正在为当前系统下载 aria2 $version…';
  }

  @override
  String engineDownloadingBroken(String version) {
    return '已有的 aria2c 无法运行，正在为当前系统下载 aria2 $version…';
  }

  @override
  String engineDownloading(String version) {
    return '正在下载 aria2 $version…';
  }

  @override
  String engineDownloadingReceived(String version, String received) {
    return '正在下载 aria2 $version… ($received)';
  }

  @override
  String engineDownloadingProgress(
    String version,
    String received,
    String total,
  ) {
    return '正在下载 aria2 $version… $received / $total';
  }

  @override
  String get engineExtracting => '正在解压 aria2…';

  @override
  String get engineVerifying => '正在校验 aria2…';

  @override
  String engineInstalled(String version) {
    return 'aria2 $version 已就绪';
  }

  @override
  String get engineStarting => '正在启动 aria2c…';

  @override
  String engineReady(String version) {
    return 'aria2c $version 已就绪';
  }

  @override
  String get engineStartFailed => 'aria2c 启动失败';

  @override
  String get engineStopped => '已停止';

  @override
  String get engineExited => 'aria2c 已退出';

  @override
  String engineExitedUnexpectedly(int code) {
    return 'aria2c 进程意外退出（退出码 $code）。';
  }

  @override
  String engineProbeFailures(String details) {
    return '以下 aria2c 已找到但无法运行：\n$details';
  }

  @override
  String engineProbeEntry(String path, String source, String detail) {
    return '$path（$source）：$detail';
  }

  @override
  String engineGenericError(String error) {
    return '启动 aria2c 时发生错误：$error';
  }

  @override
  String get engineCannotRun => '无法运行';

  @override
  String engineStartTimeout(int port) {
    return 'aria2c 启动超时，无法连接本地 RPC 端口 $port。';
  }

  @override
  String engineProxyInvalid(String address) {
    return '网络代理地址无效：$address';
  }

  @override
  String get engineProxyInvalidDetail =>
      '请使用 host:port 或 http://host:port 格式；暂不支持 SOCKS 或需要认证的代理。';

  @override
  String aria2Downloading(String version) {
    return '正在下载 aria2 $version…';
  }

  @override
  String aria2DownloadingReceived(String version, String received) {
    return '正在下载 aria2 $version… ($received)';
  }

  @override
  String aria2DownloadingProgress(
    String version,
    String received,
    String total,
  ) {
    return '正在下载 aria2 $version… $received / $total';
  }

  @override
  String get aria2Extracting => '正在解压 aria2…';

  @override
  String get aria2Verifying => '正在校验 aria2…';

  @override
  String aria2Installed(String version) {
    return 'aria2 $version 已就绪';
  }

  @override
  String aria2ProbeFailed(String detail) {
    return '下载的 aria2c 无法运行，可能不是当前系统的可执行文件。\n$detail';
  }

  @override
  String aria2InstalledProbeFailed(String path, String detail) {
    return 'aria2c 安装后无法运行：$path\n$detail';
  }

  @override
  String aria2InstallFailed(String url) {
    return '安装 aria2 失败（下载源：$url）。请检查网络连接后重试。';
  }

  @override
  String get aria2ArchiveInvalid => '无法解析 aria2 压缩包。';

  @override
  String aria2ArchiveMissingBinary(String binary) {
    return '压缩包中未找到 $binary。';
  }

  @override
  String aria2ArchiveEmptyBinary(String binary) {
    return '压缩包中的 $binary 是空的。';
  }

  @override
  String get aria2ChmodFailed => '无法为 aria2c 添加可执行权限。';

  @override
  String get rpcClientClosed => 'RPC 客户端已关闭';

  @override
  String get rpcTimeout => '连接 aria2 超时';

  @override
  String rpcConnectionFailed(String message) {
    return '无法连接 aria2：$message';
  }

  @override
  String rpcHttpStatus(int status) {
    return 'aria2 RPC 返回 HTTP $status';
  }

  @override
  String get rpcInvalidResponse => '无法解析 aria2 的响应';

  @override
  String get rpcInvalidResponseBody => 'aria2 返回了无效的响应';

  @override
  String get rpcCallFailed => 'aria2 调用失败';

  @override
  String get rpcNoVersion => 'aria2 未返回版本信息';

  @override
  String get rpcNoTaskStatus => 'aria2 未返回任务状态';

  @override
  String fileNotFound(String path) {
    return '文件不存在：$path';
  }

  @override
  String get unsupportedTorrentFile => '仅支持 .torrent 与 .metalink 文件';

  @override
  String get engineNotReadyTryAgain => 'aria2 尚未就绪，请稍后再试。';

  @override
  String downloadConnectTimeout(String url) {
    return '连接下载服务器超时：$url';
  }

  @override
  String downloadHttpFailed(int status, String url) {
    return '下载失败（HTTP $status）：$url';
  }

  @override
  String aria2ProcessStartFailed(String path) {
    return '无法启动 aria2c：$path';
  }

  @override
  String get unsupportedSystemArch =>
      '当前系统/架构不在支持范围内（仅支持 Windows x64/x86 与 Linux x64/arm64/arm/x86）。';

  @override
  String noAria2Asset(String os, String arch) {
    return '没有适用于 $os/$arch 的 aria2 预编译包。';
  }

  @override
  String exitCodeDetail(int code) {
    return '退出码 $code';
  }

  @override
  String get trayShow => '显示';

  @override
  String get trayAddDownload => '添加下载';

  @override
  String get trayPauseAll => '全部暂停';

  @override
  String get trayResumeAll => '全部继续';

  @override
  String get trayOpenDownloadFolder => '打开下载目录';

  @override
  String get trayQuit => '退出';

  @override
  String trayTooltip(String speed, int active, int waiting) {
    return 'faria2 · ↓ $speed · 活跃 $active / 等待 $waiting';
  }

  @override
  String trayEngineTooltip(String status) {
    return 'faria2 · $status';
  }

  @override
  String get aria2ProcessProxyEnvIgnored => '已忽略系统代理环境变量；代理由应用内“网络代理”设置控制';

  @override
  String copyEndpointTooltip(String label) {
    return '复制 $label 地址';
  }

  @override
  String endpointCopied(String label) {
    return '$label 地址已复制';
  }

  @override
  String get appearanceSection => '外观';

  @override
  String get fontLabel => '字体';

  @override
  String get fontSourceDefault => '默认字体';

  @override
  String get fontSourceSystem => '系统字体';

  @override
  String get fontSourceFile => '字体文件';

  @override
  String get systemFontLabel => '系统字体';

  @override
  String get systemFontHint => '选择一个系统字体';

  @override
  String get noSystemFonts => '未找到可用的系统字体';

  @override
  String get fontFileLabel => '字体文件';

  @override
  String get fontFileHint => '选择 .ttf 或 .otf 文件';

  @override
  String get chooseFontFile => '选择字体文件';

  @override
  String get fontFileHelp => '选中的字体会复制到 faria2 缓存目录并在运行时加载。';

  @override
  String get fontPreview => '字体预览：faria2 下载 Abc 123 你好';

  @override
  String get selectSystemFontFirst => '请先选择一个系统字体';

  @override
  String get selectFontFileFirst => '请选择一个字体文件';

  @override
  String fontFileMissing(String path) {
    return '字体文件不存在：$path';
  }

  @override
  String fontLoadFailed(String path) {
    return '无法加载字体：$path';
  }

  @override
  String get redownload => '重新下载';

  @override
  String get redownloadConfirmTitle => '重新下载此任务？';

  @override
  String redownloadConfirmBody(String name) {
    return '将删除“$name”的现有文件，然后重新开始下载。此操作无法撤销。';
  }

  @override
  String get redownloadStarted => '已开始重新下载';

  @override
  String get redownloadUnavailable => '此任务没有可用于重新下载的链接或磁力信息。';

  @override
  String get generalTab => '常规';

  @override
  String get aria2Tab => 'aria2';

  @override
  String get checkFormFields => '请检查表单中的输入。';

  @override
  String get updateSection => '软件更新';

  @override
  String currentVersion(String version) {
    return '当前版本：$version';
  }

  @override
  String get updateManualHint => '仅在点击按钮时检查更新，faria2 不会自动更新。';

  @override
  String get checkForUpdates => '检查更新';

  @override
  String get checkingUpdates => '正在检查更新…';

  @override
  String upToDate(String version) {
    return '已是最新版本（v$version）。';
  }

  @override
  String updateAvailable(String version) {
    return '发现新版本：v$version';
  }

  @override
  String get downloadAndInstall => '下载并安装';

  @override
  String downloadingUpdate(int percent) {
    return '正在下载更新… $percent%';
  }

  @override
  String get installingUpdate => '正在安装更新，faria2 即将重启…';

  @override
  String updateGithubStatus(int status) {
    return 'GitHub 返回 HTTP $status。';
  }

  @override
  String get updateInvalidResponse => 'GitHub 返回了无效响应。';

  @override
  String get updateNoAsset => '当前系统没有可用的更新包。';

  @override
  String updateNetworkFailed(String error) {
    return '检查更新失败：$error';
  }

  @override
  String get updateDigestMismatch => '下载的更新包校验失败。';

  @override
  String get updateArchiveInvalid => '更新包无效或格式不受支持。';

  @override
  String get updateMissingExecutable => '更新包中缺少 faria2。';

  @override
  String get updateTargetNotWritable => 'faria2 所在目录不可写，请将其移动到可写目录后重试。';

  @override
  String updatePrepareFailed(String detail) {
    return '准备更新失败：$detail';
  }

  @override
  String get updateConfirmTitle => '安装更新？';

  @override
  String updateConfirmBody(String version) {
    return 'faria2 将下载并安装 v$version，然后重启。继续前请保存工作。';
  }

  @override
  String get installUpdate => '安装并重启';

  @override
  String get shortcutsSection => '桌面集成';

  @override
  String get shortcutsDescription => '创建快捷方式，方便从桌面和应用菜单启动 faria2。';

  @override
  String get shortcutsHintLinux =>
      'Linux 下会创建应用菜单项；如果检测到桌面目录，也会创建桌面 .desktop 文件。';

  @override
  String get shortcutsHintWindows => 'Windows 下会同时创建桌面快捷方式和开始菜单快捷方式。';

  @override
  String get createShortcuts => '创建快捷方式';

  @override
  String get shortcutsCreated => '快捷方式已创建';

  @override
  String shortcutsFailed(String error) {
    return '创建快捷方式失败：$error';
  }

  @override
  String get shortcutsUnsupported => '当前系统不支持创建快捷方式。';
}
