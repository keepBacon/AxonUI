import 'package:flutter/material.dart';

import '../flclash/theme.dart';

/// Every record in this preview is a fixture, not a device or service result.
@immutable
class LauncherVersion {
  const LauncherVersion({
    required this.id,
    required this.label,
    required this.channel,
    required this.description,
    required this.size,
    this.isPreview = false,
  });

  final String id, label, channel, description, size;
  final bool isPreview;
}

@immutable
class LauncherAccount {
  const LauncherAccount({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.color,
  });

  final String id, name, subtitle;
  final Color color;
  String get initials => name.characters.take(1).toString().toUpperCase();
}

@immutable
class LauncherResource {
  const LauncherResource({
    required this.id,
    required this.name,
    required this.description,
    required this.size,
    required this.category,
    required this.color,
  });

  final String id, name, description, size, category;
  final Color color;
}

@immutable
class LauncherWorld {
  const LauncherWorld({
    required this.id,
    required this.name,
    required this.description,
    required this.size,
    required this.updated,
    required this.color,
  });

  final String id, name, description, size, updated;
  final Color color;
}

@immutable
class LauncherServer {
  const LauncherServer({
    required this.id,
    required this.name,
    required this.description,
    required this.address,
    required this.category,
    required this.population,
    required this.color,
  });

  final String id, name, description, address, category, population;
  final Color color;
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

enum LauncherBackground { mist, aurora, dusk }

const demoVersions = <LauncherVersion>[
  LauncherVersion(
    id: 'bedrock-1-21-111',
    label: '1.21.111',
    channel: '正式版',
    description: 'Minecraft · Bedrock Edition',
    size: '842 MB',
  ),
  LauncherVersion(
    id: 'bedrock-1-21-100',
    label: '1.21.100',
    channel: '正式版',
    description: 'Minecraft · Bedrock Edition',
    size: '816 MB',
  ),
  LauncherVersion(
    id: 'bedrock-preview',
    label: '1.21.120.20',
    channel: '预览版',
    description: 'Minecraft Preview · 界面示例',
    size: '856 MB',
    isPreview: true,
  ),
];

const demoResourcePacks = <LauncherResource>[
  LauncherResource(
    id: 'soft-pixels',
    name: '柔和像素',
    description: '让熟悉的方块，拥有更轻盈的色彩。',
    size: '12.8 MB',
    category: '材质包 · 16×',
    color: Color(0xFF47A990),
  ),
  LauncherResource(
    id: 'clear-ui',
    name: '清透界面',
    description: '简洁的物品栏与更清晰的界面层次。',
    size: '4.2 MB',
    category: '资源包 · UI',
    color: Color(0xFF6284DF),
  ),
  LauncherResource(
    id: 'evening-sky',
    name: '暮色天空',
    description: '把温柔的日落，带进每一次探索。',
    size: '28.6 MB',
    category: '资源包 · 天空',
    color: Color(0xFFAE7CBD),
  ),
];

const demoWorlds = <LauncherWorld>[
  LauncherWorld(
    id: 'island-home',
    name: '海岛小屋',
    description: '生存 · 一座属于自己的小岛',
    size: '38.4 MB',
    updated: '最近游玩 · 示例',
    color: Color(0xFF4E9EA7),
  ),
  LauncherWorld(
    id: 'cloud-city',
    name: '云上之城',
    description: '创造 · 在云端构建新的想象',
    size: '62.1 MB',
    updated: '存档预览 · 示例',
    color: Color(0xFF8678C9),
  ),
];

const demoServers = <LauncherServer>[
  LauncherServer(
    id: 'archipelago',
    name: '群岛 · Archipelago',
    description: '从一座小岛出发，和朋友一起创造更大的世界。',
    address: 'islands.example.invalid:19132',
    category: '生存 / 建造',
    population: '128 / 500',
    color: Color(0xFF4B9B9A),
  ),
  LauncherServer(
    id: 'playground',
    name: '像素游乐场',
    description: '跑酷、小游戏与轻松的多人时光。',
    address: 'play.example.invalid:19132',
    category: '小游戏',
    population: '64 / 200',
    color: Color(0xFF9B79CB),
  ),
  LauncherServer(
    id: 'atelier',
    name: '方块工作室',
    description: '分享灵感，建造下一座理想之城。',
    address: 'build.example.invalid:19132',
    category: '创造',
    population: '23 / 100',
    color: Color(0xFFCC9767),
  ),
];

const demoNews = <LauncherNews>[
  LauncherNews(
    id: 'welcome',
    title: '新的起点，从 Matrix 开始',
    summary: '你的版本、资源与世界，都在这里。',
    body:
        '欢迎来到 Matrix 启动器的界面预览。\n\n'
        '首版围绕竖屏使用设计：顶部信息、中间卡片、底部导航。'
        '你可以切换版本、浏览资源、查看服务器，并调整界面外观。\n\n'
        '本页是公告样式示例，所有内容与数字均为演示数据。',
    date: '公告示例',
    tag: '欢迎',
  ),
  LauncherNews(
    id: 'preview-notes',
    title: '界面更新 · 01',
    summary: '熟悉的玻璃质感，全新的启动器布局。',
    body:
        '本次界面预览包含：\n\n'
        '• 首页与版本选择\n• 材质、资源包和存档卡片\n'
        '• 服务器收藏与详情\n• 示例账号切换\n• 主题、主色与背景设置\n\n'
        '交互状态只在本次预览中保留。启动、导入、登录、下载和连接均未接入。',
    date: '更新内容示例',
    tag: '更新',
  ),
];

/// Preview-only state. No storage, filesystem, network or platform services.
class LauncherPreviewController extends ChangeNotifier {
  final List<LauncherVersion> _versions = List.of(demoVersions);
  final List<LauncherAccount> _accounts = [
    const LauncherAccount(
      id: 'alex',
      name: 'Alex',
      subtitle: '示例账号 · 冒险家',
      color: Color(0xFFDF9C6E),
    ),
    const LauncherAccount(
      id: 'steve',
      name: 'Steve',
      subtitle: '示例账号 · 建造者',
      color: Color(0xFF6B9DC6),
    ),
  ];
  final Set<String> _enabledResourceIds = {'soft-pixels'};
  final Set<String> _favoriteServerIds = {'archipelago'};
  String _selectedVersionId = demoVersions.first.id;
  String _activeAccountId = 'alex';
  ThemeMode _themeMode = ThemeMode.system;
  Color _accentColor = FlTokens.blue;
  int _glassLevel = 2;
  LauncherBackground _background = LauncherBackground.mist;
  bool _reduceMotion = false;

  List<LauncherVersion> get versions => List.unmodifiable(_versions);
  List<LauncherAccount> get accounts => List.unmodifiable(_accounts);
  Set<String> get enabledResourceIds => Set.unmodifiable(_enabledResourceIds);
  Set<String> get favoriteServerIds => Set.unmodifiable(_favoriteServerIds);
  String get selectedVersionId => _selectedVersionId;
  String get activeAccountId => _activeAccountId;
  LauncherVersion get currentVersion =>
      _versions.firstWhere((item) => item.id == _selectedVersionId);
  LauncherAccount get activeAccount =>
      _accounts.firstWhere((item) => item.id == _activeAccountId);
  ThemeMode get themeMode => _themeMode;
  Color get accentColor => _accentColor;
  int get glassLevel => _glassLevel;
  LauncherBackground get background => _background;
  bool get reduceMotion => _reduceMotion;

  void selectVersion(String id) {
    if (id == _selectedVersionId || !_versions.any((item) => item.id == id)) {
      return;
    }
    _selectedVersionId = id;
    notifyListeners();
  }

  void addDemoVersion() {
    const id = 'demo-import';
    if (!_versions.any((item) => item.id == id)) {
      _versions.add(
        const LauncherVersion(
          id: id,
          label: '自定义版本',
          channel: '导入示例',
          description: '仅用于预览导入后的列表样式',
          size: '示例文件',
        ),
      );
    }
    _selectedVersionId = id;
    notifyListeners();
  }

  void selectAccount(String id) {
    if (id == _activeAccountId || !_accounts.any((item) => item.id == id)) {
      return;
    }
    _activeAccountId = id;
    notifyListeners();
  }

  void addDemoAccount(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final id = 'demo-account-${_accounts.length}';
    _accounts.add(
      LauncherAccount(
        id: id,
        name: trimmed.characters.take(16).toString(),
        subtitle: '示例账号 · 仅本次预览',
        color: _accentColor,
      ),
    );
    _activeAccountId = id;
    notifyListeners();
  }

  void toggleResource(String id) {
    if (!demoResourcePacks.any((item) => item.id == id)) return;
    if (!_enabledResourceIds.remove(id)) _enabledResourceIds.add(id);
    notifyListeners();
  }

  void toggleFavoriteServer(String id) {
    if (!demoServers.any((item) => item.id == id)) return;
    if (!_favoriteServerIds.remove(id)) _favoriteServerIds.add(id);
    notifyListeners();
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
