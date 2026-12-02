import 'package:flutter/material.dart';

import '../flclash/theme.dart';

const launcherPreviewVersion = '0.2.0';

@immutable
class LauncherGame {
  const LauncherGame({
    required this.id,
    required this.title,
    required this.edition,
    required this.description,
  });
  final String id, title, edition, description;
}

@immutable
class LauncherVersion {
  const LauncherVersion({
    required this.id,
    required this.gameId,
    required this.label,
    required this.channel,
    this.isPreview = false,
  });
  final String id, gameId, label, channel;
  final bool isPreview;
}

@immutable
class LauncherNews {
  const LauncherNews({
    required this.id,
    required this.title,
    required this.summary,
    required this.body,
    required this.date,
    required this.tag,
  });
  final String id, title, summary, body, date, tag;
}

enum LauncherLogLevel { info, success }

@immutable
class LauncherLogEntry {
  const LauncherLogEntry({
    required this.id,
    required this.time,
    required this.level,
    required this.title,
    required this.detail,
  });
  final int id;
  final DateTime time;
  final LauncherLogLevel level;
  final String title, detail;
}

enum LauncherBackground { mist, aurora, dusk }

/// Fixtures only. These entries are not installed-app or compatibility results.
const demoGames = <LauncherGame>[
  LauncherGame(
    id: 'minecraft',
    title: 'Minecraft',
    edition: '国际基岩版',
    description: '正式版目标 · 游戏条目示例',
  ),
  LauncherGame(
    id: 'minecraft-preview',
    title: 'Minecraft Preview',
    edition: '预览版',
    description: '预览版目标 · 游戏条目示例',
  ),
];

const demoVersions = <LauncherVersion>[
  LauncherVersion(
    id: 'bedrock-1-21-111',
    gameId: 'minecraft',
    label: '1.21.111',
    channel: '正式版',
  ),
  LauncherVersion(
    id: 'bedrock-1-21-100',
    gameId: 'minecraft',
    label: '1.21.100',
    channel: '正式版',
  ),
  LauncherVersion(
    id: 'bedrock-preview',
    gameId: 'minecraft-preview',
    label: '1.21.120.20',
    channel: '预览版',
    isPreview: true,
  ),
];

const demoNews = <LauncherNews>[
  LauncherNews(
    id: 'preview-scope',
    title: 'Matrix 界面预览',
    summary: '启动、管理、动态与设置，各归其位。',
    body:
        '这一版以独立客户端的启动界面为中心。首页只呈现目标版本、状态和启动操作；'
        '游戏选择与版本管理放在管理页，公告、更新和日志集中在动态页。\n\n'
        '目前所有游戏条目和状态均为演示数据，未读取设备安装信息，也未与游戏建立连接。',
    date: '预览说明',
    tag: '公告',
  ),
  LauncherNews(
    id: 'session-state',
    title: '关于预览中的状态',
    summary: '选择与日志保留在本次运行内。',
    body:
        '切换游戏后，界面会自动选中对应的示例版本；切换版本会同步更新启动页。\n\n'
        '启动按钮展示演示弹层，并记录本次 UI 操作。状态显示“预览完成”时，'
        '仅表示界面演示结束，不代表游戏已经启动或接入成功。\n\n'
        '退出后恢复初始状态。日志不包含设备、账号或真实游戏信息。',
    date: '使用说明',
    tag: '说明',
  ),
];

const launcherReleaseNotes = <String>[
  '首页精简为目标版本、接入状态和启动按钮。',
  '新增独立的游戏选择、版本选择与状态管理页面。',
  '公告、更新内容与本次会话日志集中到动态页。',
  '保留 AxonUI 玻璃导航，以及主题、点缀色与背景设置。',
];

/// Pure preview state. No network, file access, package scan or native bridge.
class LauncherPreviewController extends ChangeNotifier {
  LauncherPreviewController() {
    _appendLog(LauncherLogLevel.info, '界面预览已准备', '本次会话仅包含示例游戏与界面操作。');
  }

  String _selectedGameId = demoGames.first.id;
  String _selectedVersionId = demoVersions.first.id;
  int _launchPreviewCount = 0;
  bool _previewComplete = false;
  int _nextLogId = 0;
  final List<LauncherLogEntry> _logs = [];
  ThemeMode _themeMode = ThemeMode.system;
  Color _accentColor = FlTokens.blue;
  int _glassLevel = 2;
  LauncherBackground _background = LauncherBackground.mist;
  bool _reduceMotion = false;

  String get selectedGameId => _selectedGameId;
  String get selectedVersionId => _selectedVersionId;
  LauncherGame get currentGame =>
      demoGames.firstWhere((item) => item.id == _selectedGameId);
  LauncherVersion get currentVersion =>
      demoVersions.firstWhere((item) => item.id == _selectedVersionId);
  List<LauncherVersion> get availableVersions => List.unmodifiable(
    demoVersions.where((item) => item.gameId == _selectedGameId),
  );
  List<LauncherVersion> get versions => List.unmodifiable(demoVersions);
  int get launchPreviewCount => _launchPreviewCount;
  String get statusTitle => _previewComplete ? '预览完成' : '未接入';
  String get statusDescription =>
      _previewComplete ? '界面演示已结束，未连接游戏。' : '演示模式，未与游戏建立连接。';
  List<LauncherLogEntry> get logs => List.unmodifiable(_logs);
  ThemeMode get themeMode => _themeMode;
  Color get accentColor => _accentColor;
  int get glassLevel => _glassLevel;
  LauncherBackground get background => _background;
  bool get reduceMotion => _reduceMotion;

  void selectGame(String id) {
    if (id == _selectedGameId || !demoGames.any((item) => item.id == id)) {
      return;
    }
    _selectedGameId = id;
    _selectedVersionId = demoVersions
        .firstWhere((item) => item.gameId == id)
        .id;
    _previewComplete = false;
    _appendLog(
      LauncherLogLevel.info,
      '切换预览目标',
      '${currentGame.title} · ${currentVersion.label}',
    );
    notifyListeners();
  }

  void selectVersion(String id) {
    if (id == _selectedVersionId ||
        !availableVersions.any((item) => item.id == id)) {
      return;
    }
    _selectedVersionId = id;
    _previewComplete = false;
    _appendLog(
      LauncherLogLevel.info,
      '切换示例版本',
      '${currentGame.title} · ${currentVersion.label}',
    );
    notifyListeners();
  }

  void previewLaunch() {
    _launchPreviewCount++;
    _previewComplete = true;
    _appendLog(
      LauncherLogLevel.info,
      '确认预览目标',
      '${currentGame.title} · ${currentVersion.label}',
    );
    _appendLog(
      LauncherLogLevel.success,
      '启动界面演示完成',
      '仅显示 UI 反馈；未启动游戏、注入模块或建立网络连接。',
    );
    notifyListeners();
  }

  void resetPreviewStatus() {
    _previewComplete = false;
    _appendLog(LauncherLogLevel.info, '重置演示状态', '接入状态恢复为未接入。');
    notifyListeners();
  }

  void previewUpdateCheck() {
    _appendLog(
      LauncherLogLevel.info,
      '查看更新预览',
      '当前界面版本 $launcherPreviewVersion；本次操作未进行在线检查。',
    );
    notifyListeners();
  }

  void clearLogs() {
    if (_logs.isEmpty) return;
    _logs.clear();
    notifyListeners();
  }

  void _appendLog(LauncherLogLevel level, String title, String detail) {
    _logs.insert(
      0,
      LauncherLogEntry(
        id: _nextLogId++,
        time: DateTime.now(),
        level: level,
        title: title,
        detail: detail,
      ),
    );
    if (_logs.length > 200) _logs.removeRange(200, _logs.length);
  }

  void setThemeMode(ThemeMode value) {
    if (_themeMode == value) return;
    _themeMode = value;
    notifyListeners();
  }

  void setAccentColor(Color value) {
    if (_accentColor == value) return;
    _accentColor = value;
    notifyListeners();
  }

  void setGlassLevel(int value) {
    final level = value.clamp(0, 2);
    if (_glassLevel == level) return;
    _glassLevel = level;
    notifyListeners();
  }

  void setBackground(LauncherBackground value) {
    if (_background == value) return;
    _background = value;
    notifyListeners();
  }

  void setReduceMotion(bool value) {
    if (_reduceMotion == value) return;
    _reduceMotion = value;
    notifyListeners();
  }
}
