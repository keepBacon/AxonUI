import 'package:flutter/material.dart';

import '../flclash/glass.dart';
import '../flclash/motion.dart';
import '../flclash/original_navigation_dock.dart';
import '../flclash/theme.dart';
import '../flclash/upstream_liquid_glass.dart';
import 'activity_page.dart';
import 'backdrop.dart';
import 'launch_pages.dart';
import 'models.dart';
import 'settings_page.dart';

/// A separate, entirely in-memory launcher UI.
class LauncherUiPreviewApp extends StatefulWidget {
  const LauncherUiPreviewApp({super.key, this.controller});

  /// Optional owner-supplied state for embedding and widget tests.
  final LauncherPreviewController? controller;

  @override
  State<LauncherUiPreviewApp> createState() => _LauncherUiPreviewAppState();
}

class _LauncherUiPreviewAppState extends State<LauncherUiPreviewApp> {
  late LauncherPreviewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? LauncherPreviewController();
  }

  @override
  void didUpdateWidget(covariant LauncherUiPreviewApp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == widget.controller) return;
    if (oldWidget.controller == null) _controller.dispose();
    _controller = widget.controller ?? LauncherPreviewController();
  }

  @override
  void dispose() {
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _controller,
    builder: (context, _) => MaterialApp(
      title: 'Matrix · UI Preview',
      debugShowCheckedModeBanner: false,
      theme: flTheme(
        brightness: Brightness.light,
        seed: _controller.accentColor,
        glass: _controller.glassLevel,
      ),
      darkTheme: flTheme(
        brightness: Brightness.dark,
        seed: _controller.accentColor,
        glass: _controller.glassLevel,
      ),
      themeMode: _controller.themeMode,
      themeAnimationDuration: _controller.reduceMotion
          ? Duration.zero
          : FlMotion.regular,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations:
              MediaQuery.disableAnimationsOf(context) ||
              _controller.reduceMotion,
        ),
        child: child!,
      ),
      home: LiquidGlassScope(
        enabled: _controller.glassLevel > 0,
        quality: _controller.glassLevel == 1
            ? LiquidGlassQuality.standard
            : LiquidGlassQuality.ultra,
        child: LiquidGlassHost(
          enabled: _controller.glassLevel > 0,
          child: FlGlassScope(
            level: _controller.glassLevel,
            child: LauncherBackdrop(
              background: _controller.background,
              glassLevel: _controller.glassLevel,
              child: _LauncherShell(controller: _controller),
            ),
          ),
        ),
      ),
    ),
  );
}

class _LauncherShell extends StatefulWidget {
  const _LauncherShell({required this.controller});
  final LauncherPreviewController controller;

  @override
  State<_LauncherShell> createState() => _LauncherShellState();
}

class _LauncherShellState extends State<_LauncherShell> {
  int _selected = 0;

  void _navigate(int index) {
    if (_selected == index) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _selected = index);
  }

  @override
  Widget build(BuildContext context) {
    final page = switch (_selected) {
      0 => LauncherStartPage(
        controller: widget.controller,
        onManage: () => _navigate(1),
      ),
      1 => LauncherManagePage(controller: widget.controller),
      2 => LauncherActivityPage(controller: widget.controller),
      _ => LauncherSettingsPage(controller: widget.controller),
    };
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Stack(
              fit: StackFit.expand,
              children: [
                FlFadeThrough(
                  child: KeyedSubtree(
                    key: ValueKey('launcher-page-$_selected'),
                    child: page,
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: NavigationDock(
                    key: const ValueKey('launcher-navigation'),
                    selectedIndex: _selected,
                    onSelected: _navigate,
                    destinations: const [
                      NavigationDockDestination(
                        glyph: Icons.play_circle_outline_rounded,
                        label: '启动',
                      ),
                      NavigationDockDestination(
                        glyph: Icons.tune_rounded,
                        label: '管理',
                      ),
                      NavigationDockDestination(
                        glyph: Icons.notifications_none_rounded,
                        label: '动态',
                      ),
                      NavigationDockDestination(
                        glyph: Icons.settings_outlined,
                        label: '设置',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
