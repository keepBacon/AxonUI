import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../flclash/controls.dart';
import '../flclash/theme.dart';
import 'components.dart';
import 'models.dart';

/// Resource selections are preview state; no pack or world files are touched.
class LauncherResourcesPage extends StatefulWidget {
  const LauncherResourcesPage({super.key, required this.controller});

  final LauncherPreviewController controller;

  @override
  State<LauncherResourcesPage> createState() => _LauncherResourcesPageState();
}

class _LauncherResourcesPageState extends State<LauncherResourcesPage> {
  String _tab = 'packs';

  @override
  Widget build(BuildContext context) {
    final packs = _tab == 'packs';
    return LauncherPage(
      eyebrow: 'YOUR COLLECTION',
      title: '资源与存档',
      subtitle: '给熟悉的世界，换一种新鲜感。',
      trailing: IconButton.filledTonal(
        key: const ValueKey('import-resource'),
        tooltip: packs ? '导入资源包' : '导入存档',
        onPressed: () => _showImportPreview(context, worlds: !packs),
        icon: const Icon(Icons.add_rounded),
      ),
      children: [
        LauncherGlassCard(
          tint: const Color(0xFF91C9FF),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const LauncherBadge(
                label: '我的收藏 · 示例',
                icon: Icons.auto_awesome_rounded,
              ),
              const SizedBox(height: 18),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _CollectionCount(
                      count: '${demoResourcePacks.length}',
                      label: '资源包',
                    ),
                  ),
                  Expanded(
                    child: _CollectionCount(
                      count: '${demoWorlds.length}',
                      label: '世界存档',
                    ),
                  ),
                  Expanded(
                    child: _CollectionCount(
                      count: '${widget.controller.enabledResourceIds.length}',
                      label: '已选资源',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        _AdaptiveSegments(
          values: const ['packs', 'worlds'],
          label: (value) => value == 'packs' ? '资源包' : '世界存档',
          value: _tab,
          onChanged: (value) => setState(() => _tab = value),
        ),
        LauncherSectionHeading(
          title: packs ? '材质与资源包' : '我的世界',
          actionLabel: '导入',
          onAction: () => _showImportPreview(context, worlds: !packs),
        ),
        if (packs)
          for (final pack in demoResourcePacks) ...[
            _ResourcePackCard(
              pack: pack,
              enabled: widget.controller.enabledResourceIds.contains(pack.id),
              onChanged: () => widget.controller.toggleResource(pack.id),
            ),
          ]
        else
          for (final world in demoWorlds) ...[
            _WorldCard(
              world: world,
              onTap: () => _showWorldDetails(context, world),
            ),
          ],
        const _PreviewNote(text: '列表与容量均为示例，开关只改变预览中的选中状态。'),
      ],
    );
  }
}

class _CollectionCount extends StatelessWidget {
  const _CollectionCount({required this.count, required this.label});

  final String count;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        count,
        style: const TextStyle(
          fontSize: 32,
          height: 1.1,
          fontWeight: FontWeight.w700,
          letterSpacing: -1,
        ),
      ),
      const SizedBox(height: 7),
      Text(label, style: TextStyle(fontSize: 12, color: flMuted(context))),
    ],
  );
}

class _ResourcePackCard extends StatelessWidget {
  const _ResourcePackCard({
    required this.pack,
    required this.enabled,
    required this.onChanged,
  });

  final LauncherResource pack;
  final bool enabled;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) => LauncherGlassCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _PackArtwork(color: pack.color),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pack.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    pack.category,
                    style: TextStyle(fontSize: 12, color: flMuted(context)),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            Semantics(
              label: '选择资源包 ${pack.name}',
              child: Switch.adaptive(
                key: ValueKey('resource-toggle-${pack.id}'),
                value: enabled,
                onChanged: (_) => onChanged(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          pack.description,
          style: TextStyle(fontSize: 13, height: 1.5, color: flMuted(context)),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            LauncherBadge(
              label: enabled ? '已选用' : '未选用',
              color: enabled ? Theme.of(context).colorScheme.primary : null,
              icon: enabled ? Icons.check_rounded : Icons.layers_outlined,
            ),
            LauncherBadge(label: pack.size),
          ],
        ),
      ],
    ),
  );
}

class _PackArtwork extends StatelessWidget {
  const _PackArtwork({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: 52,
      height: 60,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(17),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color.lerp(color, Colors.white, .36)!, color],
        ),
      ),
      child: const Icon(
        Icons.view_in_ar_rounded,
        color: Colors.white,
        size: 30,
      ),
    ),
  );
}

class _WorldCard extends StatelessWidget {
  const _WorldCard({required this.world, required this.onTap});

  final LauncherWorld world;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => LauncherGlassCard(
    padding: EdgeInsets.zero,
    onTap: onTap,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          child: _VoxelBanner(color: world.color, height: 122),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      world.name,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_outward_rounded, size: 20),
                ],
              ),
              const SizedBox(height: 7),
              Text(
                world.description,
                style: TextStyle(
                  color: flMuted(context),
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  LauncherBadge(label: world.size, icon: Icons.folder_outlined),
                  LauncherBadge(label: world.updated),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

void _showImportPreview(BuildContext context, {required bool worlds}) {
  showLauncherSheet(
    context,
    title: worlds ? '导入世界存档' : '导入资源包',
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const LauncherIconTile(
          icon: Icons.drive_folder_upload_outlined,
          size: 64,
        ),
        const SizedBox(height: 20),
        Text(
          worlds ? '把喜欢的世界带进来' : '为下一次冒险添加细节',
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        Text(
          '这是导入界面的演示。点击下方按钮仅查看反馈，不会打开文件选择器或读取设备文件。',
          style: TextStyle(color: flMuted(context), height: 1.6),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            LauncherBadge(label: worlds ? '.mcworld' : '.mcpack'),
            const LauncherBadge(label: '.zip'),
            const LauncherBadge(label: '界面示例'),
          ],
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () {
              Navigator.of(context).pop();
              showLauncherDemoMessage(context, '导入入口已预览，未读取或导入任何文件。');
            },
            icon: const Icon(Icons.folder_open_rounded),
            label: const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Text('选择文件 · 演示'),
            ),
          ),
        ),
      ],
    ),
  );
}

void _showWorldDetails(BuildContext context, LauncherWorld world) {
  showLauncherSheet(
    context,
    title: '存档详情',
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: _VoxelBanner(color: world.color, height: 150),
        ),
        const SizedBox(height: 20),
        Text(
          world.name,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(
          world.description,
          style: TextStyle(color: flMuted(context), height: 1.5),
        ),
        const SizedBox(height: 20),
        _DetailFact(label: '存档容量', value: world.size),
        _DetailFact(label: '最近游玩', value: world.updated),
        const _DetailFact(label: '数据来源', value: '预览内置示例'),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () {
              Navigator.of(context).pop();
              showLauncherDemoMessage(context, '“进入世界”仅展示按钮反馈，不会启动游戏。');
            },
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Text('进入这个世界 · 演示'),
            ),
          ),
        ),
      ],
    ),
  );
}

class LauncherServersPage extends StatefulWidget {
  const LauncherServersPage({super.key, required this.controller});

  final LauncherPreviewController controller;

  @override
  State<LauncherServersPage> createState() => _LauncherServersPageState();
}

class _LauncherServersPageState extends State<LauncherServersPage> {
  final _search = TextEditingController();
  String _filter = 'all';
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _query.trim().toLowerCase();
    final filtered = demoServers.where((server) {
      final matchesFilter =
          _filter != 'favorites' ||
          widget.controller.favoriteServerIds.contains(server.id);
      final matchesQuery =
          query.isEmpty ||
          '${server.name} ${server.description} ${server.category}'
              .toLowerCase()
              .contains(query);
      return matchesFilter && matchesQuery;
    }).toList();
    final featured = _filter == 'all' && query.isEmpty && filtered.isNotEmpty
        ? filtered.first
        : null;
    final rest = featured == null ? filtered : filtered.skip(1).toList();

    return LauncherPage(
      eyebrow: 'EXPLORE TOGETHER',
      title: '发现服务器',
      subtitle: '下一场冒险，从这里相遇。',
      children: [
        TextField(
          key: const ValueKey('server-search'),
          controller: _search,
          textInputAction: TextInputAction.search,
          onChanged: (value) => setState(() => _query = value),
          decoration: InputDecoration(
            hintText: '搜索服务器或玩法',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    tooltip: '清空搜索',
                    onPressed: () {
                      _search.clear();
                      setState(() => _query = '');
                    },
                    icon: const Icon(Icons.close_rounded),
                  ),
          ),
        ),
        _AdaptiveSegments(
          values: const ['all', 'favorites'],
          label: (value) => value == 'all' ? '发现' : '已收藏',
          value: _filter,
          onChanged: (value) => setState(() => _filter = value),
        ),
        const _PreviewNote(text: '服务器名称、地址和人数均为示例，未查询在线状态。'),
        if (featured != null) ...[
          const LauncherSectionHeading(title: '今日灵感'),
          _ServerCard(
            server: featured,
            featured: true,
            favorite: widget.controller.favoriteServerIds.contains(featured.id),
            onFavorite: () =>
                widget.controller.toggleFavoriteServer(featured.id),
            onTap: () =>
                _showServerDetails(context, widget.controller, featured),
          ),
        ],
        LauncherSectionHeading(title: _filter == 'favorites' ? '我的收藏' : '更多玩法'),
        if (filtered.isEmpty)
          LauncherGlassCard(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Column(
                children: [
                  Icon(
                    query.isEmpty
                        ? Icons.bookmark_border_rounded
                        : Icons.search_off_rounded,
                    size: 38,
                    color: flMuted(context),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    query.isEmpty ? '收藏你喜欢的下一站' : '没有匹配的示例服务器',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    query.isEmpty ? '点击服务器卡片上的书签即可收藏。' : '试试其他名称或玩法。',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: flMuted(context)),
                  ),
                ],
              ),
            ),
          ),
        for (final server in rest) ...[
          _ServerCard(
            server: server,
            favorite: widget.controller.favoriteServerIds.contains(server.id),
            onFavorite: () => widget.controller.toggleFavoriteServer(server.id),
            onTap: () => _showServerDetails(context, widget.controller, server),
          ),
        ],
      ],
    );
  }
}

/// Keep the existing animated control at regular sizes, while letting large
/// accessibility text grow vertically instead of clipping inside its 45px bar.
class _AdaptiveSegments extends StatelessWidget {
  const _AdaptiveSegments({
    required this.values,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final List<String> values;
  final String Function(String) label;
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.textScalerOf(context).scale(14) <= 20) {
      return FlSegmented<String>(
        values: values,
        label: label,
        value: value,
        onChanged: onChanged,
      );
    }
    final scheme = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final item in values)
          ChoiceChip(
            key: ValueKey('segment-$item'),
            label: Text(label(item)),
            selected: item == value,
            showCheckmark: false,
            selectedColor: scheme.primary,
            backgroundColor: flSurface(context),
            side: BorderSide.none,
            shape: const StadiumBorder(),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            labelPadding: const EdgeInsets.symmetric(horizontal: 4),
            labelStyle: TextStyle(
              fontSize: 14,
              fontWeight: item == value ? FontWeight.w700 : FontWeight.w500,
              color: item == value ? scheme.onPrimary : scheme.onSurface,
            ),
            onSelected: (_) => onChanged(item),
          ),
      ],
    );
  }
}

class _ServerCard extends StatelessWidget {
  const _ServerCard({
    required this.server,
    required this.favorite,
    required this.onFavorite,
    required this.onTap,
    this.featured = false,
  });

  final LauncherServer server;
  final bool favorite;
  final VoidCallback onFavorite;
  final VoidCallback onTap;
  final bool featured;

  @override
  Widget build(BuildContext context) => LauncherGlassCard(
    key: ValueKey('server-${server.id}'),
    padding: EdgeInsets.zero,
    onTap: onTap,
    tint: featured ? server.color : null,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (featured)
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
            child: _VoxelBanner(color: server.color, height: 142, portal: true),
          ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (!featured) ...[
                    LauncherIconTile(
                      icon: Icons.public_rounded,
                      color: server.color,
                      size: 44,
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Text(
                      server.name,
                      style: TextStyle(
                        fontSize: featured ? 22 : 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    key: ValueKey('favorite-server-${server.id}'),
                    tooltip: favorite
                        ? '取消收藏 ${server.name}'
                        : '收藏 ${server.name}',
                    onPressed: onFavorite,
                    color: favorite
                        ? Theme.of(context).colorScheme.primary
                        : flMuted(context),
                    icon: Icon(
                      favorite
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                    ),
                    isSelected: favorite,
                  ),
                ],
              ),
              const SizedBox(height: 7),
              Text(
                server.description,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color: flMuted(context),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  LauncherBadge(label: server.category, color: server.color),
                  LauncherBadge(
                    label: server.population,
                    icon: Icons.people_outline_rounded,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

void _showServerDetails(
  BuildContext context,
  LauncherPreviewController controller,
  LauncherServer server,
) {
  showLauncherSheet(
    context,
    title: '服务器详情',
    child: ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: _VoxelBanner(color: server.color, height: 140, portal: true),
          ),
          const SizedBox(height: 18),
          Text(
            server.name,
            style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            server.description,
            style: TextStyle(color: flMuted(context), height: 1.5),
          ),
          const SizedBox(height: 20),
          _DetailFact(label: '玩法', value: server.category),
          _DetailFact(label: '示例地址', value: server.address),
          _DetailFact(label: '示例人数', value: server.population),
          const SizedBox(height: 4),
          const _PreviewNote(text: '此页面仅展示服务器详情样式，不会发起网络连接。'),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              key: const ValueKey('connect-server-demo'),
              onPressed: () {
                Navigator.of(context).pop();
                showLauncherDemoMessage(context, '连接按钮已预览，未连接到任何服务器。');
              },
              icon: const Icon(Icons.login_rounded),
              label: const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Text('加入服务器 · 演示'),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: () => controller.toggleFavoriteServer(server.id),
              icon: Icon(
                controller.favoriteServerIds.contains(server.id)
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
              ),
              label: Text(
                controller.favoriteServerIds.contains(server.id)
                    ? '已收藏 · 点击移除'
                    : '收藏这个服务器',
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _DetailFact extends StatelessWidget {
  const _DetailFact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 15),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: flMuted(context), fontSize: 12)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ],
    ),
  );
}

class _PreviewNote extends StatelessWidget {
  const _PreviewNote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Icon(
          Icons.info_outline_rounded,
          size: 15,
          color: flMuted(context),
        ),
      ),
      const SizedBox(width: 7),
      Expanded(
        child: Text(
          text,
          style: TextStyle(color: flMuted(context), fontSize: 12, height: 1.5),
        ),
      ),
    ],
  );
}

/// Lightweight, original vector artwork rather than game screenshots/assets.
class _VoxelBanner extends StatelessWidget {
  const _VoxelBanner({
    required this.color,
    required this.height,
    this.portal = false,
  });

  final Color color;
  final double height;
  final bool portal;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _VoxelPainter(color: color, portal: portal),
      ),
    ),
  );
}

class _VoxelPainter extends CustomPainter {
  const _VoxelPainter({required this.color, required this.portal});

  final Color color;
  final bool portal;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(color, const Color(0xFFF4F7FF), .82)!,
            Color.lerp(color, const Color(0xFFD8DEFF), .38)!,
          ],
        ).createShader(bounds),
    );
    canvas.drawCircle(
      Offset(size.width * .76, size.height * .27),
      size.height * .2,
      Paint()..color = Colors.white.withValues(alpha: .48),
    );
    for (var layer = 0; layer < 3; layer++) {
      final y = size.height * (.53 + layer * .12);
      final block = size.width / 9;
      final path = Path()..moveTo(0, size.height);
      path.lineTo(0, y);
      for (var i = 0; i < 10; i++) {
        final step = math.sin(i * 1.8 + layer) * size.height * .10;
        path.lineTo(i * block, y + step);
        path.lineTo((i + 1) * block, y + step);
      }
      path.lineTo(size.width, size.height);
      path.close();
      canvas.drawPath(
        path,
        Paint()
          ..color = Color.lerp(
            color,
            const Color(0xFF153345),
            layer * .18,
          )!.withValues(alpha: .22 + layer * .16),
      );
    }
    final unit = size.height * .12;
    final x = size.width * (portal ? .51 : .25);
    final y = size.height * .76;
    void cube(double cx, double cy, double extent) {
      final top = Path()
        ..moveTo(cx, cy - extent)
        ..lineTo(cx + extent, cy - extent * .45)
        ..lineTo(cx, cy)
        ..lineTo(cx - extent, cy - extent * .45)
        ..close();
      final left = Path()
        ..moveTo(cx - extent, cy - extent * .45)
        ..lineTo(cx, cy)
        ..lineTo(cx, cy + extent)
        ..lineTo(cx - extent, cy + extent * .55)
        ..close();
      final right = Path()
        ..moveTo(cx, cy)
        ..lineTo(cx + extent, cy - extent * .45)
        ..lineTo(cx + extent, cy + extent * .55)
        ..lineTo(cx, cy + extent)
        ..close();
      canvas.drawPath(
        top,
        Paint()..color = Color.lerp(color, Colors.white, .65)!,
      );
      canvas.drawPath(
        left,
        Paint()..color = Color.lerp(color, Colors.white, .15)!,
      );
      canvas.drawPath(
        right,
        Paint()..color = Color.lerp(color, const Color(0xFF183954), .25)!,
      );
    }

    cube(x - unit * 1.3, y, unit);
    cube(x + unit * .8, y + unit * .25, unit * 1.1);
    cube(x, y - unit * 1.15, unit * 1.2);
    if (portal) {
      final rect = Rect.fromLTWH(
        size.width * .70,
        size.height * .24,
        unit * 1.9,
        size.height * .45,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect.inflate(4), const Radius.circular(3)),
        Paint()..color = const Color(0xFF30456B).withValues(alpha: .8),
      );
      canvas.drawRect(
        rect,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFECEDFF), Color(0xFF8C99EA)],
          ).createShader(rect),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _VoxelPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.portal != portal;
}
