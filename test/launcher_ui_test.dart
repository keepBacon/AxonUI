import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:axon_flclash_flutter/flclash/original_navigation_dock.dart';
import 'package:axon_flclash_flutter/launcher_ui/models.dart';
import 'package:axon_flclash_flutter/launcher_ui/preview_app.dart';

Future<LauncherPreviewController> openPreview(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final controller = LauncherPreviewController()
    ..setGlassLevel(0)
    ..setReduceMotion(true);
  addTearDown(controller.dispose);
  await tester.pumpWidget(LauncherUiPreviewApp(controller: controller));
  await tester.pumpAndSettle();
  return controller;
}

Future<void> navigate(WidgetTester tester, String label) async {
  final destination = find.descendant(
    of: find.byType(NavigationDock),
    matching: find.text(label),
  );
  await tester.tap(destination.first);
  await tester.pumpAndSettle();
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await Scrollable.ensureVisible(tester.element(finder.first), alignment: .25);
  await tester.pumpAndSettle();
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

void main() {
  test('preview fixtures stay isolated and invalid selections are ignored', () {
    final first = LauncherPreviewController();
    final fresh = LauncherPreviewController();
    addTearDown(first.dispose);
    addTearDown(fresh.dispose);
    first.selectVersion('unknown');
    first.selectAccount('unknown');
    first.toggleResource('unknown');
    first.toggleFavoriteServer('unknown');
    expect(first.currentVersion.id, demoVersions.first.id);
    expect(first.activeAccount.id, 'alex');
    expect(first.enabledResourceIds, {'soft-pixels'});
    expect(first.favoriteServerIds, {'archipelago'});
    first.addDemoVersion();
    first.addDemoVersion();
    first.addDemoAccount('  方块旅行家  ');
    first.toggleResource('clear-ui');
    expect(first.versions.length, demoVersions.length + 1);
    expect(first.activeAccount.name, '方块旅行家');
    expect(fresh.versions.length, demoVersions.length);
    expect(fresh.activeAccount.id, 'alex');
    expect(fresh.enabledResourceIds, {'soft-pixels'});
  });

  testWidgets('home reuses Axon dock and launch only opens preview feedback', (
    tester,
  ) async {
    final controller = await openPreview(tester);
    expect(find.byType(NavigationDock), findsOneWidget);
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('selected-version-label')))
          .data,
      controller.currentVersion.label,
    );
    await tapVisible(tester, find.byKey(const ValueKey('launch-button')));
    expect(
      find.byKey(const ValueKey('launch-preview-disclaimer')),
      findsOneWidget,
    );
    expect(find.text('启动预览'), findsOneWidget);
    expect(controller.currentVersion.id, demoVersions.first.id);
    await tester.tap(find.text('返回首页'));
    await tester.pumpAndSettle();
    expect(find.text('启动预览'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('version selection and simulated import synchronize with home', (
    tester,
  ) async {
    final controller = await openPreview(tester);
    await navigate(tester, '版本');
    await tapVisible(
      tester,
      find.byKey(ValueKey('version-${demoVersions[1].id}')),
    );
    await navigate(tester, '首页');
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('selected-version-label')))
          .data,
      demoVersions[1].label,
    );
    await navigate(tester, '版本');
    await tapVisible(tester, find.byKey(const ValueKey('import-version')));
    await tapVisible(tester, find.byKey(const ValueKey('add-demo-version')));
    expect(controller.currentVersion.id, 'demo-import');
    expect(controller.versions.length, demoVersions.length + 1);
    await navigate(tester, '首页');
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('selected-version-label')))
          .data,
      '自定义版本',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('resource choices survive navigation and worlds are browseable', (
    tester,
  ) async {
    final controller = await openPreview(tester);
    await navigate(tester, '资源');
    await tapVisible(
      tester,
      find.byKey(const ValueKey('resource-toggle-clear-ui')),
    );
    expect(controller.enabledResourceIds, contains('clear-ui'));
    await navigate(tester, '首页');
    await navigate(tester, '资源');
    expect(
      tester
          .widget<Switch>(
            find.byKey(const ValueKey('resource-toggle-clear-ui')),
          )
          .value,
      isTrue,
    );
    await tapVisible(tester, find.byKey(const ValueKey('segment-worlds')));
    expect(find.text('海岛小屋'), findsOneWidget);
    await tapVisible(tester, find.text('海岛小屋'));
    expect(find.text('存档详情'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'server search, favorites, details and connect remain preview interactions',
    (tester) async {
      final controller = await openPreview(tester);
      await navigate(tester, '服务器');
      await tester.enterText(
        find.byKey(const ValueKey('server-search')),
        '游乐场',
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('server-playground')), findsOneWidget);
      expect(find.byKey(const ValueKey('server-archipelago')), findsNothing);
      await tapVisible(
        tester,
        find.byKey(const ValueKey('favorite-server-playground')),
      );
      expect(controller.favoriteServerIds, contains('playground'));
      await tapVisible(tester, find.text('像素游乐场'));
      expect(find.text('服务器详情'), findsOneWidget);
      expect(find.text('play.example.invalid:19132'), findsOneWidget);
      await tapVisible(
        tester,
        find.byKey(const ValueKey('connect-server-demo')),
      );
      expect(find.text('连接按钮已预览，未连接到任何服务器。'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('accounts switch and adding a nickname validates empty input', (
    tester,
  ) async {
    final controller = await openPreview(tester);
    await navigate(tester, '我的');
    await tapVisible(tester, find.byKey(const ValueKey('manage-accounts')));
    await tapVisible(tester, find.byKey(const ValueKey('account-steve')));
    expect(controller.activeAccount.id, 'steve');
    await tapVisible(tester, find.byKey(const ValueKey('add-account')));
    await tapVisible(
      tester,
      find.byKey(const ValueKey('confirm-demo-account')),
    );
    expect(controller.accounts.length, 2);
    await tester.enterText(
      find.byKey(const ValueKey('demo-account-name')),
      '  方块旅行家  ',
    );
    await tapVisible(
      tester,
      find.byKey(const ValueKey('confirm-demo-account')),
    );
    expect(controller.activeAccount.name, '方块旅行家');
    expect(find.byType(AlertDialog), findsNothing);
    await tester.tap(find.byTooltip('关闭'));
    await tester.pumpAndSettle();
    await navigate(tester, '首页');
    expect(find.textContaining('方块旅行家'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('appearance changes are reflected in the same running preview', (
    tester,
  ) async {
    final controller = await openPreview(tester);
    await navigate(tester, '我的');
    await tapVisible(tester, find.text('深色'));
    expect(controller.themeMode, ThemeMode.dark);
    expect(
      Theme.of(tester.element(find.byType(NavigationDock))).brightness,
      Brightness.dark,
    );
    await tapVisible(tester, find.byKey(const ValueKey('accent-1')));
    expect(controller.accentColor, const Color(0xFF7562C5));
    await tapVisible(tester, find.byKey(const ValueKey('background-dusk')));
    expect(controller.background, LauncherBackground.dusk);
    await tapVisible(tester, find.byKey(const ValueKey('reduce-motion')));
    expect(controller.reduceMotion, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('all pages and sheets fit a narrow screen with large text', (
    tester,
  ) async {
    await openPreview(tester, size: const Size(320, 740), textScale: 2);
    expect(tester.takeException(), isNull);
    for (final label in ['版本', '资源', '服务器', '我的']) {
      await navigate(tester, label);
      expect(
        tester.takeException(),
        isNull,
        reason: '$label must wrap at 2x text',
      );
      final scrollable = find.byType(Scrollable).first;
      await tester.drag(scrollable, const Offset(0, -1000));
      await tester.pumpAndSettle();
      expect(
        tester.takeException(),
        isNull,
        reason: '$label lower content must fit',
      );
    }
    await navigate(tester, '首页');
    await tapVisible(tester, find.byKey(const ValueKey('launch-button')));
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('关闭'));
    await tester.pumpAndSettle();
    await navigate(tester, '版本');
    await tapVisible(tester, find.byKey(const ValueKey('import-version')));
    expect(tester.takeException(), isNull);
  });

  testWidgets('injected state remains usable when the preview is removed', (
    tester,
  ) async {
    final controller = await openPreview(tester);
    await tester.pumpWidget(const SizedBox.shrink());
    controller.selectAccount('steve');
    expect(controller.activeAccount.name, 'Steve');
    expect(tester.takeException(), isNull);
  });
}
