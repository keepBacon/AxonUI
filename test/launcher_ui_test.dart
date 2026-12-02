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
  test(
    'game selection keeps versions compatible and preview sessions isolated',
    () {
      final controller = LauncherPreviewController();
      final fresh = LauncherPreviewController();
      addTearDown(controller.dispose);
      addTearDown(fresh.dispose);
      controller.selectGame('unknown');
      controller.selectVersion('bedrock-preview');
      expect(controller.currentGame.id, 'minecraft');
      expect(controller.currentVersion.id, 'bedrock-1-21-111');
      controller.selectGame('minecraft-preview');
      expect(controller.currentVersion.gameId, controller.currentGame.id);
      expect(controller.availableVersions.length, 1);
      controller.previewLaunch();
      expect(controller.statusTitle, '预览完成');
      expect(fresh.statusTitle, '未接入');
      expect(fresh.currentGame.id, 'minecraft');
      expect(fresh.launchPreviewCount, 0);
      controller.selectGame('minecraft');
      expect(controller.currentVersion.gameId, 'minecraft');
      expect(controller.statusTitle, '未接入');
    },
  );

  testWidgets('minimal start keeps version status and launch above the dock', (
    tester,
  ) async {
    final controller = await openPreview(tester);
    final dock = tester.widget<NavigationDock>(find.byType(NavigationDock));
    expect(dock.destinations.map((item) => item.label), [
      '启动',
      '管理',
      '动态',
      '设置',
    ]);
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('selected-version-label')))
          .data,
      controller.currentVersion.label,
    );
    expect(find.text('未接入'), findsOneWidget);
    expect(find.text('探索你的游戏'), findsNothing);
    expect(find.text('资源与存档'), findsNothing);
    final launch = tester.getRect(find.byKey(const ValueKey('launch-button')));
    final navigation = tester.getRect(find.byType(NavigationDock));
    expect(launch.bottom, lessThanOrEqualTo(navigation.top));
    expect(tester.takeException(), isNull);
  });

  testWidgets('launch feedback records a clearly labelled demo session', (
    tester,
  ) async {
    final controller = await openPreview(tester);
    await tapVisible(tester, find.byKey(const ValueKey('launch-button')));
    expect(controller.launchPreviewCount, 1);
    expect(controller.statusTitle, '预览完成');
    expect(find.text('启动预览'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('launch-preview-disclaimer')),
      findsOneWidget,
    );
    await tapVisible(
      tester,
      find.byKey(const ValueKey('close-launch-preview')),
    );
    await navigate(tester, '动态');
    await tapVisible(tester, find.byKey(const ValueKey('segment-logs')));
    expect(find.text('启动界面演示完成'), findsOneWidget);
    expect(find.textContaining('未启动游戏'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'management synchronizes game and version back to the start page',
    (tester) async {
      final controller = await openPreview(tester);
      await tapVisible(
        tester,
        find.byKey(const ValueKey('manage-launch-target')),
      );
      await tapVisible(
        tester,
        find.byKey(const ValueKey('version-bedrock-1-21-100')),
      );
      await navigate(tester, '启动');
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('selected-version-label')))
            .data,
        '1.21.100',
      );
      await navigate(tester, '管理');
      await tapVisible(
        tester,
        find.byKey(const ValueKey('game-minecraft-preview')),
      );
      expect(controller.currentVersion.id, 'bedrock-preview');
      expect(
        find.byKey(const ValueKey('version-bedrock-1-21-100')),
        findsNothing,
      );
      await navigate(tester, '启动');
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('selected-version-label')))
            .data,
        '1.21.120.20',
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('resetting preview status keeps the selected target', (
    tester,
  ) async {
    final controller = await openPreview(tester);
    controller.selectVersion('bedrock-1-21-100');
    controller.previewLaunch();
    await tester.pumpAndSettle();
    await navigate(tester, '管理');
    await tapVisible(
      tester,
      find.byKey(const ValueKey('reset-preview-status')),
    );
    expect(controller.statusTitle, '未接入');
    expect(controller.currentVersion.id, 'bedrock-1-21-100');
    expect(tester.takeException(), isNull);
  });

  testWidgets('announcements open their own readable detail sheet', (
    tester,
  ) async {
    await openPreview(tester);
    await navigate(tester, '动态');
    await tapVisible(tester, find.text(demoNews.first.title));
    expect(find.text(demoNews.first.body), findsOneWidget);
    await tester.tap(find.byTooltip('关闭'));
    await tester.pumpAndSettle();
    expect(find.text(demoNews.first.body), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'update preview adds local feedback and does not claim online results',
    (tester) async {
      final controller = await openPreview(tester);
      await navigate(tester, '动态');
      await tapVisible(tester, find.byKey(const ValueKey('segment-updates')));
      expect(find.textContaining(launcherPreviewVersion), findsWidgets);
      await tapVisible(tester, find.byKey(const ValueKey('check-update')));
      expect(controller.logs.first.title, '查看更新预览');
      expect(controller.logs.first.detail, contains('未进行在线检查'));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'clearing session logs shows an empty state that survives navigation',
    (tester) async {
      final controller = await openPreview(tester);
      controller.previewLaunch();
      await tester.pumpAndSettle();
      await navigate(tester, '动态');
      await tapVisible(tester, find.byKey(const ValueKey('segment-logs')));
      expect(find.text('启动界面演示完成'), findsOneWidget);
      await tapVisible(tester, find.byKey(const ValueKey('clear-logs')));
      expect(controller.logs, isEmpty);
      expect(find.text('启动界面演示完成'), findsNothing);
      await navigate(tester, '管理');
      await navigate(tester, '动态');
      await tapVisible(tester, find.byKey(const ValueKey('segment-logs')));
      expect(controller.logs, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('appearance settings still update the current preview', (
    tester,
  ) async {
    final controller = await openPreview(tester);
    await navigate(tester, '设置');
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

  testWidgets(
    'narrow screens and large text keep every page and activity tab readable',
    (tester) async {
      await openPreview(tester, size: const Size(320, 740), textScale: 2);
      expect(tester.takeException(), isNull);
      for (final label in ['管理', '动态', '设置']) {
        await navigate(tester, label);
        expect(tester.takeException(), isNull, reason: '$label at 2x text');
        await tester.drag(
          find.byType(Scrollable).first,
          const Offset(0, -1100),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$label lower content');
      }
      await navigate(tester, '动态');
      for (final tab in ['updates', 'logs', 'notices']) {
        await tapVisible(tester, find.byKey(ValueKey('segment-$tab')));
        expect(tester.takeException(), isNull, reason: 'activity $tab');
      }
      await navigate(tester, '启动');
      await tapVisible(tester, find.byKey(const ValueKey('launch-button')));
      expect(tester.takeException(), isNull);
      await tapVisible(
        tester,
        find.byKey(const ValueKey('close-launch-preview')),
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('injected state is still usable when the preview is removed', (
    tester,
  ) async {
    final controller = await openPreview(tester);
    await tester.pumpWidget(const SizedBox.shrink());
    controller.selectGame('minecraft-preview');
    expect(controller.currentGame.id, 'minecraft-preview');
    expect(tester.takeException(), isNull);
  });
}
