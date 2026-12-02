import 'package:flutter/material.dart';

import '../flclash/theme.dart';

/// UI-only application shell. It does not create a store or native services.
class LauncherUiPreviewApp extends StatelessWidget {
  const LauncherUiPreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '启动器 UI 预览',
      debugShowCheckedModeBanner: false,
      theme: flTheme(
        brightness: Brightness.light,
        seed: FlTokens.blue,
      ),
      darkTheme: flTheme(
        brightness: Brightness.dark,
        seed: FlTokens.blue,
      ),
      themeMode: ThemeMode.system,
      home: const _LayoutPendingScreen(),
    );
  }
}

/// The user requested layout questions before composing the actual screens.
class _LayoutPendingScreen extends StatelessWidget {
  const _LayoutPendingScreen();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              '启动器 UI\n布局与显示内容待确认',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
          ),
        ),
      ),
    );
  }
}
