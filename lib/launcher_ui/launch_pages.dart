import 'package:flutter/material.dart';

import '../flclash/theme.dart';
import 'components.dart';
import 'models.dart';

/// The standalone Android entry screen. All state is demonstration state.
class LauncherStartPage extends StatelessWidget {
  const LauncherStartPage({
    super.key,
    required this.controller,
    required this.onManage,
  });

  final LauncherPreviewController controller;
  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final compact =
        MediaQuery.sizeOf(context).height < 760 ||
        MediaQuery.textScalerOf(context).scale(14) > 19;
    return LauncherPage(
      eyebrow: 'UI PREVIEW · ANDROID',
      title: 'Matrix',
      children: [
        Padding(
          padding: EdgeInsets.only(top: compact ? 0 : 36),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LauncherGlassCard(
                key: const ValueKey('manage-launch-target'),
                onTap: onManage,
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.sports_esports_outlined,
                          size: 19,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            '当前游戏',
                            style: TextStyle(
                              fontSize: 12,
                              color: flMuted(context),
                            ),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 22,
                          color: flMuted(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 17),
                    Text(
                      controller.currentGame.title,
                      style: const TextStyle(
                        fontSize: 22,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -.5,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      controller.currentGame.edition,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.5,
                        color: flMuted(context),
                      ),
                    ),
                    const SizedBox(height: 21),
                    Wrap(
                      spacing: 11,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          controller.currentVersion.label,
                          key: const ValueKey('selected-version-label'),
                          style: const TextStyle(
                            fontSize: 28,
                            height: 1.2,
                            letterSpacing: -.8,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        LauncherBadge(label: controller.currentVersion.channel),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: compact ? 22 : 28),
              _ConnectionStatus(controller: controller),
              SizedBox(height: compact ? 27 : 48),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const ValueKey('launch-button'),
                  onPressed: () => _showStartPreview(context),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 21,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.power_settings_new_rounded, size: 24),
                      SizedBox(width: 11),
                      Flexible(
                        child: Text(
                          '启动 Matrix',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showStartPreview(BuildContext context) {
    controller.previewLaunch();
    showLauncherSheet(
      context,
      title: '启动预览',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LauncherGlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  controller.currentGame.title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  controller.currentGame.edition,
                  style: TextStyle(color: flMuted(context)),
                ),
                const SizedBox(height: 15),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    LauncherBadge(label: controller.currentVersion.label),
                    LauncherBadge(label: controller.currentVersion.channel),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 21),
          const Text(
            '这是启动操作的界面预览，没有启动游戏或建立连接。',
            key: ValueKey('launch-preview-disclaimer'),
            style: TextStyle(fontSize: 15, height: 1.7),
          ),
          const SizedBox(height: 9),
          Text(
            '本次演示已记入「动态」中的预览日志。',
            style: TextStyle(
              fontSize: 12,
              height: 1.6,
              color: flMuted(context),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            key: const ValueKey('close-launch-preview'),
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('返回启动页'),
          ),
        ],
      ),
    );
  }
}

/// Selection and sample connection state stay off the minimal start screen.
class LauncherManagePage extends StatelessWidget {
  const LauncherManagePage({super.key, required this.controller});

  final LauncherPreviewController controller;

  @override
  Widget build(BuildContext context) => LauncherPage(
    eyebrow: 'LAUNCH MANAGEMENT',
    title: '启动管理',
    subtitle: '选择游戏与版本，查看当前预览状态。',
    children: [
      const LauncherSectionHeading(title: '游戏'),
      for (final game in demoGames)
        _GameChoice(
          game: game,
          selected: controller.selectedGameId == game.id,
          onTap: () => controller.selectGame(game.id),
        ),
      const LauncherSectionHeading(title: '版本'),
      LauncherGlassCard(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (
              var index = 0;
              index < controller.availableVersions.length;
              index++
            ) ...[
              if (index > 0)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: Divider(
                    height: 1,
                    color: Theme.of(
                      context,
                    ).colorScheme.outlineVariant.withValues(alpha: .45),
                  ),
                ),
              _VersionChoice(
                version: controller.availableVersions[index],
                selected:
                    controller.selectedVersionId ==
                    controller.availableVersions[index].id,
                onTap: () => controller.selectVersion(
                  controller.availableVersions[index].id,
                ),
              ),
            ],
          ],
        ),
      ),
      const LauncherSectionHeading(title: '连接状态'),
      LauncherGlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ConnectionStatus(controller: controller, showCaption: false),
            const SizedBox(height: 18),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                const LauncherBadge(label: '仅 UI 演示'),
                LauncherBadge(label: '启动预览 ${controller.launchPreviewCount} 次'),
              ],
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              key: const ValueKey('reset-preview-status'),
              onPressed: () {
                controller.resetPreviewStatus();
                showLauncherDemoMessage(context, '已重置预览状态');
              },
              icon: const Icon(Icons.restart_alt_rounded, size: 21),
              label: const Text('重置预览状态'),
            ),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5),
        child: Text(
          '游戏与版本均为示例条目，未扫描设备，也不表示已安装或兼容。',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, height: 1.7, color: flMuted(context)),
        ),
      ),
    ],
  );
}

class _ConnectionStatus extends StatelessWidget {
  const _ConnectionStatus({required this.controller, this.showCaption = true});

  final LauncherPreviewController controller;
  final bool showCaption;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(horizontal: showCaption ? 7 : 0),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 39,
          height: 39,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: Theme.of(
              context,
            ).colorScheme.onSurfaceVariant.withValues(alpha: .06),
          ),
          child: Icon(
            Icons.link_off_rounded,
            size: 20,
            color: flMuted(context),
          ),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (showCaption) ...[
                Text(
                  '连接状态',
                  style: TextStyle(fontSize: 11, color: flMuted(context)),
                ),
                const SizedBox(height: 5),
              ],
              Text(
                controller.statusTitle,
                key: const ValueKey('connection-status-title'),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                controller.statusDescription,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.6,
                  color: flMuted(context),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _GameChoice extends StatelessWidget {
  const _GameChoice({
    required this.game,
    required this.selected,
    required this.onTap,
  });

  final LauncherGame game;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      selected: selected,
      button: true,
      child: LauncherGlassCard(
        key: ValueKey('game-${game.id}'),
        onTap: onTap,
        tint: selected ? scheme.primary : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const LauncherIconTile(
                  icon: Icons.sports_esports_outlined,
                  size: 42,
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Text(
                    game.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 9),
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 24,
                  color: selected ? scheme.primary : scheme.outlineVariant,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              game.edition,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: flMuted(context),
              ),
            ),
            const SizedBox(height: 7),
            Text(
              game.description,
              style: TextStyle(
                fontSize: 12,
                height: 1.6,
                color: flMuted(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VersionChoice extends StatelessWidget {
  const _VersionChoice({
    required this.version,
    required this.selected,
    required this.onTap,
  });

  final LauncherVersion version;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        key: ValueKey('version-${version.id}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(23),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 19),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      version.label,
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                        color: selected ? scheme.primary : scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        LauncherBadge(label: version.channel),
                        if (selected) const LauncherBadge(label: '当前选择'),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 24,
                color: selected ? scheme.primary : scheme.outlineVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
