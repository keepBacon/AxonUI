import 'package:flutter/material.dart';

import '../flclash/controls.dart';
import '../flclash/theme.dart';
import 'components.dart';
import 'models.dart';

/// Launcher landing page. Every action stays inside the preview.
class LauncherHomePage extends StatelessWidget {
  const LauncherHomePage({
    super.key,
    required this.controller,
    required this.onNavigate,
  });

  final LauncherPreviewController controller;
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final version = controller.currentVersion;
    return LauncherPage(
      eyebrow: 'MAKE ROOM FOR ADVENTURE',
      title: 'Matrix',
      subtitle: '下一段旅程，从这里开始。',
      trailing: IconButton(
        key: const ValueKey('home-account'),
        tooltip: '查看账号与外观',
        onPressed: () => onNavigate(4),
        icon: LauncherAvatar(account: controller.activeAccount, size: 44),
      ),
      children: [
        const Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            LauncherBadge(label: '界面预览', icon: Icons.auto_awesome_outlined),
            LauncherBadge(label: '演示数据'),
          ],
        ),
        LauncherGlassCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _AdventureArtwork(
                accent: scheme.primary,
                dark: Theme.of(context).brightness == Brightness.dark,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '当前游戏版本',
                      style: TextStyle(fontSize: 13, color: flMuted(context)),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          version.label,
                          key: const ValueKey('selected-version-label'),
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -1.4,
                          ),
                        ),
                        LauncherBadge(label: version.channel),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Text(
                      'Bedrock Edition · ${controller.activeAccount.name}',
                      style: TextStyle(fontSize: 13, color: flMuted(context)),
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        key: const ValueKey('launch-button'),
                        onPressed: () => _showLaunchPreview(context),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 18,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(22),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.play_arrow_rounded, size: 25),
                            SizedBox(width: 9),
                            Flexible(
                              child: Text(
                                '启动游戏',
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
                    const SizedBox(height: 11),
                    Center(
                      child: Text(
                        '点击查看启动界面的演示反馈',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 11, color: flMuted(context)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const LauncherSectionHeading(title: '探索你的游戏'),
        LayoutBuilder(
          builder: (context, constraints) {
            final expandedText =
                MediaQuery.textScalerOf(context).scale(14) > 21;
            final children = [
              _Shortcut(
                title: '游戏版本',
                detail: '${controller.versions.length} 个示例版本',
                icon: Icons.layers_outlined,
                color: scheme.primary,
                onTap: () => onNavigate(1),
              ),
              _Shortcut(
                title: '我的资源',
                detail: '材质、资源包与存档',
                icon: Icons.inventory_2_outlined,
                color: const Color(0xFF8B6BD6),
                onTap: () => onNavigate(2),
              ),
            ];
            if (expandedText || constraints.maxWidth < 300) {
              return Column(
                children: [
                  children.first,
                  const SizedBox(height: 12),
                  children.last,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: children.first),
                const SizedBox(width: 12),
                Expanded(child: children.last),
              ],
            );
          },
        ),
        LauncherGlassCard(
          key: const ValueKey('home-servers'),
          onTap: () => onNavigate(3),
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              const LauncherIconTile(
                icon: Icons.public_rounded,
                color: Color(0xFF428E89),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '一起探索更大的世界',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '浏览服务器与收藏',
                      style: TextStyle(fontSize: 12, color: flMuted(context)),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.arrow_forward_rounded,
                size: 20,
                color: flMuted(context),
              ),
            ],
          ),
        ),
        const LauncherSectionHeading(title: '最近的消息'),
        for (final news in demoNews) _NewsCard(news: news),
      ],
    );
  }

  void _showLaunchPreview(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    showLauncherSheet(
      context,
      title: '启动预览',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              LauncherIconTile(
                icon: Icons.play_arrow_rounded,
                color: scheme.primary,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bedrock ${controller.currentVersion.label}',
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '演示账号：${controller.activeAccount.name}',
                      style: TextStyle(color: flMuted(context)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          const Text(
            '这里展示启动按钮的界面反馈。此原型不会启动游戏、读取安装包或连接账号。',
            key: ValueKey('launch-preview-disclaimer'),
            style: TextStyle(height: 1.7),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('返回首页'),
          ),
        ],
      ),
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({
    required this.title,
    required this.detail,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String detail;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => LauncherGlassCard(
    padding: const EdgeInsets.all(18),
    onTap: onTap,
    child: SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LauncherIconTile(icon: icon, color: color, size: 42),
          const SizedBox(height: 17),
          Text(
            title,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 5),
          Text(detail, style: TextStyle(fontSize: 11, color: flMuted(context))),
        ],
      ),
    ),
  );
}

class _NewsCard extends StatelessWidget {
  const _NewsCard({required this.news});
  final LauncherNews news;

  @override
  Widget build(BuildContext context) => LauncherGlassCard(
    key: ValueKey('news-${news.id}'),
    padding: const EdgeInsets.all(20),
    onTap: () => showLauncherSheet(
      context,
      title: news.title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              LauncherBadge(label: news.tag),
              Text(news.date, style: TextStyle(color: flMuted(context))),
            ],
          ),
          const SizedBox(height: 20),
          Text(news.body, style: const TextStyle(fontSize: 15, height: 1.8)),
        ],
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 7,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            LauncherBadge(label: news.tag),
            Text(
              news.date,
              style: TextStyle(fontSize: 11, color: flMuted(context)),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: Text(
                news.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Icon(Icons.north_east_rounded, size: 19, color: flMuted(context)),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          news.summary,
          style: TextStyle(fontSize: 12, height: 1.6, color: flMuted(context)),
        ),
      ],
    ),
  );
}

class LauncherVersionsPage extends StatefulWidget {
  const LauncherVersionsPage({super.key, required this.controller});
  final LauncherPreviewController controller;

  @override
  State<LauncherVersionsPage> createState() => _LauncherVersionsPageState();
}

class _LauncherVersionsPageState extends State<LauncherVersionsPage> {
  int _filter = 0;

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final versions = controller.versions.where(
      (version) =>
          _filter == 0 ||
          (_filter == 1 ? !version.isPreview : version.isPreview),
    );
    return LauncherPage(
      eyebrow: 'YOUR GAME, YOUR VERSION',
      title: '游戏版本',
      subtitle: '为每一段旅程，选一个起点。',
      trailing: IconButton.filledTonal(
        key: const ValueKey('import-version'),
        tooltip: '导入版本预览',
        onPressed: () => _showImportPreview(context),
        icon: const Icon(Icons.add_rounded),
      ),
      children: [
        LauncherGlassCard(
          tint: Theme.of(context).colorScheme.primary,
          child: Row(
            children: [
              const LauncherIconTile(icon: Icons.check_circle_outline_rounded),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '当前选择',
                      style: TextStyle(fontSize: 12, color: flMuted(context)),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      controller.currentVersion.label,
                      style: const TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '在首页展示这个版本',
                      style: TextStyle(fontSize: 12, color: flMuted(context)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        _VersionFilter(
          value: _filter,
          onChanged: (value) => setState(() => _filter = value),
        ),
        for (final version in versions)
          _VersionCard(
            version: version,
            selected: version.id == controller.selectedVersionId,
            onSelect: () => controller.selectVersion(version.id),
          ),
        TextButton.icon(
          onPressed: () => _showImportPreview(context),
          icon: const Icon(Icons.file_upload_outlined),
          label: const Text('导入游戏版本'),
        ),
        Text(
          '以上版本、大小与状态均为示例，不代表设备上已安装的游戏。',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, height: 1.6, color: flMuted(context)),
        ),
      ],
    );
  }

  void _showImportPreview(BuildContext context) {
    showLauncherSheet(
      context,
      title: '导入游戏版本',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary
                  .withValues(alpha: .07),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.drive_folder_upload_outlined,
                  size: 42,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 15),
                const Text(
                  '把新的旅程放进来',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                Text(
                  '点击下方按钮，在列表中加入一个示例条目。',
                  textAlign: TextAlign.center,
                  style: TextStyle(height: 1.6, color: flMuted(context)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            '此处仅演示导入后的 UI，不会打开文件选择器或读取文件。',
            style: TextStyle(height: 1.7),
          ),
          const SizedBox(height: 22),
          FilledButton.icon(
            key: const ValueKey('add-demo-version'),
            onPressed: () {
              widget.controller.addDemoVersion();
              setState(() => _filter = 0);
              Navigator.of(context).pop();
              showLauncherDemoMessage(context, '已加入示例版本，仅在本次预览中显示');
            },
            icon: const Icon(Icons.add_rounded),
            label: const Text('添加示例版本'),
          ),
        ],
      ),
    );
  }
}

class _VersionFilter extends StatelessWidget {
  const _VersionFilter({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    const labels = ['全部', '正式版', '预览版'];
    if (MediaQuery.textScalerOf(context).scale(16) > 24) {
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (var index = 0; index < labels.length; index++)
            ChoiceChip(
              key: ValueKey('version-filter-$index'),
              label: Text(labels[index]),
              selected: value == index,
              onSelected: (_) => onChanged(index),
            ),
        ],
      );
    }
    return FlSegmented<int>(
      values: const [0, 1, 2],
      label: (index) => labels[index],
      value: value,
      onChanged: onChanged,
    );
  }
}

class _VersionCard extends StatelessWidget {
  const _VersionCard({
    required this.version,
    required this.selected,
    required this.onSelect,
  });
  final LauncherVersion version;
  final bool selected;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      selected: selected,
      button: true,
      child: LauncherGlassCard(
        key: ValueKey('version-${version.id}'),
        onTap: onSelect,
        padding: const EdgeInsets.all(20),
        tint: selected ? scheme.primary : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                LauncherIconTile(
                  icon: version.isPreview
                      ? Icons.science_outlined
                      : Icons.view_in_ar_rounded,
                  color: version.isPreview
                      ? const Color(0xFF8B6BD6)
                      : scheme.primary,
                  size: 46,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        version.label,
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Bedrock Edition',
                        style: TextStyle(fontSize: 12, color: flMuted(context)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                AnimatedSwitcher(
                  duration: FlMotion.effective(context, FlMotion.short),
                  child: Icon(
                    selected
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    key: ValueKey(selected),
                    size: 25,
                    color: selected ? scheme.primary : scheme.outlineVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                LauncherBadge(label: version.channel),
                LauncherBadge(label: version.size),
                if (selected) const LauncherBadge(label: '已选择'),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              version.description,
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

/// Code-native scene: floating voxel islands and an open portal.
/// Decorative only; no game screenshot or external asset is loaded.
class _AdventureArtwork extends StatelessWidget {
  const _AdventureArtwork({required this.accent, required this.dark});
  final Color accent;
  final bool dark;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: 176,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(
              painter: _AdventurePainter(accent: accent, dark: dark),
            ),
            Positioned(
              top: 21,
              left: 22,
              child: Text(
                'OPEN A NEW WORLD',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2,
                  color: dark ? Colors.white70 : const Color(0xFF4D6588),
                ),
              ),
            ),
            Positioned(
              bottom: 17,
              left: 22,
              child: Text(
                '01  /  YOUR ADVENTURE',
                style: TextStyle(
                  fontSize: 8,
                  letterSpacing: 1.3,
                  color: dark ? Colors.white54 : const Color(0xFF6C7F9B),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _AdventurePainter extends CustomPainter {
  const _AdventurePainter({required this.accent, required this.dark});
  final Color accent;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? [
                  const Color(0xFF172B47),
                  const Color(0xFF26314C),
                  const Color(0xFF3C3356),
                ]
              : [
                  const Color(0xFFD9EBFF),
                  const Color(0xFFE4E9FE),
                  const Color(0xFFEDE3F7),
                ],
        ).createShader(bounds),
    );
    final haze = Paint()
      ..shader =
          RadialGradient(
            colors: [
              Colors.white.withValues(alpha: dark ? .09 : .7),
              Colors.white.withValues(alpha: 0),
            ],
          ).createShader(
            Rect.fromCircle(center: Offset(size.width * .7, 50), radius: 130),
          );
    canvas.drawRect(bounds, haze);
    canvas.save();
    canvas.translate(size.width / 2, 78);
    final scale = (size.width / 350).clamp(.7, 1.35);
    canvas.scale(scale);

    final linePaint = Paint()
      ..color = (dark ? Colors.white : accent).withValues(
        alpha: dark ? .10 : .10,
      )
      ..strokeWidth = .8
      ..style = PaintingStyle.stroke;
    canvas.drawOval(const Rect.fromLTWH(-128, -8, 256, 91), linePaint);
    canvas.drawOval(const Rect.fromLTWH(-154, -19, 308, 115), linePaint);

    final shadow = Paint()
      ..color = const Color(0xFF45638E).withValues(alpha: .13);
    canvas.drawOval(const Rect.fromLTWH(-67, 63, 152, 17), shadow);

    _cube(
      canvas,
      const Offset(-15, 35),
      64,
      27,
      const Color(0xFF91B9BF),
      const Color(0xFF6A8DAA),
      const Color(0xFF547797),
    );
    _cube(
      canvas,
      const Offset(-15, 28),
      64,
      9,
      const Color(0xFFC0E4D9),
      const Color(0xFF8EBCAF),
      const Color(0xFF76A3A9),
    );
    _cube(
      canvas,
      const Offset(-48, 14),
      18,
      17,
      const Color(0xFFDAECE6),
      const Color(0xFF9ABCB4),
      const Color(0xFF81A4AE),
    );
    _cube(
      canvas,
      const Offset(29, 40),
      17,
      13,
      const Color(0xFFC9E1E0),
      const Color(0xFF8FB1BD),
      const Color(0xFF789BAB),
    );
    _cube(
      canvas,
      const Offset(-103, 32),
      23,
      15,
      const Color(0xFFD4DFEF),
      const Color(0xFFA3B4D2),
      const Color(0xFF8197BD),
    );
    _cube(
      canvas,
      const Offset(112, -3),
      23,
      16,
      const Color(0xFFE3DBF0),
      const Color(0xFFB3A6CF),
      const Color(0xFF9693BC),
    );
    _cube(
      canvas,
      const Offset(93, 61),
      10,
      10,
      const Color(0xFFD4DFEF),
      const Color(0xFFA3B4D2),
      const Color(0xFF8197BD),
    );

    // A softly lit, oblique portal anchors the landscape.
    final outer = Path()
      ..moveTo(-9, 27)
      ..lineTo(-9, -37)
      ..lineTo(31, -55)
      ..lineTo(31, 9)
      ..close();
    canvas.drawShadow(outer, const Color(0xFF6981C5), 15, false);
    canvas.drawPath(
      outer,
      Paint()..color = dark ? const Color(0xFF7596DE) : const Color(0xFF92AFE6),
    );
    final edge = Path()
      ..moveTo(31, -55)
      ..lineTo(39, -51)
      ..lineTo(39, 13)
      ..lineTo(31, 9)
      ..close();
    canvas.drawPath(edge, Paint()..color = const Color(0xFF728BC0));
    final interior = Path()
      ..moveTo(-2, 17)
      ..lineTo(-2, -33)
      ..lineTo(24, -45)
      ..lineTo(24, 5)
      ..close();
    canvas.drawPath(
      interior,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white,
            const Color(0xFFD9DEFF),
            accent.withValues(alpha: .3),
          ],
        ).createShader(const Rect.fromLTWH(-2, -45, 26, 62)),
    );
    final treePaint = Paint()..color = const Color(0xFF6E9F9C);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-40, -11, 5, 23),
        const Radius.circular(2),
      ),
      treePaint,
    );
    _cube(
      canvas,
      const Offset(-38, -21),
      13,
      19,
      const Color(0xFFC1D9DF),
      const Color(0xFF98BDC2),
      const Color(0xFF82ADB7),
    );
    for (final point in [
      const Offset(-72, -38),
      const Offset(71, -28),
      const Offset(127, 39),
      const Offset(56, 70),
    ]) {
      canvas.drawCircle(
        point,
        1.6,
        Paint()..color = Colors.white.withValues(alpha: .85),
      );
    }
    canvas.restore();
  }

  void _cube(
    Canvas canvas,
    Offset center,
    double halfWidth,
    double depth,
    Color top,
    Color left,
    Color right,
  ) {
    final halfHeight = halfWidth * .43;
    final a = Offset(center.dx, center.dy - halfHeight);
    final b = Offset(center.dx + halfWidth, center.dy);
    final c = Offset(center.dx, center.dy + halfHeight);
    final d = Offset(center.dx - halfWidth, center.dy);
    final down = Offset(0, depth);
    Path polygon(List<Offset> points) {
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final point in points.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      return path..close();
    }

    canvas.drawPath(polygon([d, c, c + down, d + down]), Paint()..color = left);
    canvas.drawPath(
      polygon([c, b, b + down, c + down]),
      Paint()..color = right,
    );
    canvas.drawPath(polygon([a, b, c, d]), Paint()..color = top);
  }

  @override
  bool shouldRepaint(_AdventurePainter oldDelegate) =>
      accent != oldDelegate.accent || dark != oldDelegate.dark;
}
