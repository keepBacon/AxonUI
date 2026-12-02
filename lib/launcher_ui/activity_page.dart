import 'package:flutter/material.dart';

import '../flclash/controls.dart';
import '../flclash/theme.dart';
import 'components.dart';
import 'models.dart';

/// Notices and release notes are bundled text; logs belong to this UI session.
class LauncherActivityPage extends StatefulWidget {
  const LauncherActivityPage({super.key, required this.controller});
  final LauncherPreviewController controller;

  @override
  State<LauncherActivityPage> createState() => _LauncherActivityPageState();
}

class _LauncherActivityPageState extends State<LauncherActivityPage> {
  String _tab = 'notices';

  @override
  Widget build(BuildContext context) => LauncherPage(
    eyebrow: 'MATRIX / ACTIVITY',
    title: '动态',
    subtitle: '公告、版本变化与本次预览记录。',
    children: [
      _ActivityTabs(
        value: _tab,
        onChanged: (value) => setState(() => _tab = value),
      ),
      if (_tab == 'notices') ...[
        const LauncherSectionHeading(title: '公告'),
        for (final notice in demoNews) _NoticeCard(notice: notice),
      ] else if (_tab == 'updates') ...[
        _UpdateCard(controller: widget.controller),
        const LauncherSectionHeading(title: '本版更新'),
        LauncherGlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (
                var index = 0;
                index < launcherReleaseNotes.length;
                index++
              ) ...[
                if (index > 0) const SizedBox(height: 18),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Icon(
                        Icons.check_rounded,
                        size: 19,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        launcherReleaseNotes[index],
                        style: const TextStyle(fontSize: 14, height: 1.6),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ] else ...[
        Row(
          children: [
            Expanded(
              child: Text(
                '本次预览日志 · ${widget.controller.logs.length} 条',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            TextButton.icon(
              key: const ValueKey('clear-logs'),
              onPressed: widget.controller.logs.isEmpty
                  ? null
                  : widget.controller.clearLogs,
              icon: const Icon(Icons.delete_outline_rounded, size: 18),
              label: const Text('清空'),
            ),
          ],
        ),
        if (widget.controller.logs.isEmpty)
          LauncherGlassCard(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Column(
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 36,
                    color: flMuted(context),
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    '还没有预览日志',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 9),
                  Text(
                    '启动预览、切换目标或查看更新后，操作会显示在这里。',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.6,
                      color: flMuted(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
        for (final entry in widget.controller.logs) _LogCard(entry: entry),
        Text(
          '仅记录本次界面操作，退出后清空。',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, height: 1.5, color: flMuted(context)),
        ),
      ],
    ],
  );
}

class _ActivityTabs extends StatelessWidget {
  const _ActivityTabs({required this.value, required this.onChanged});
  final String value;
  final ValueChanged<String> onChanged;

  static const _labels = {'notices': '公告', 'updates': '更新', 'logs': '日志'};

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.textScalerOf(context).scale(14) > 20) {
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final item in _labels.entries)
            ChoiceChip(
              key: ValueKey('segment-${item.key}'),
              label: Text(item.value),
              selected: value == item.key,
              onSelected: (_) => onChanged(item.key),
            ),
        ],
      );
    }
    return FlSegmented<String>(
      values: _labels.keys.toList(),
      label: (item) => _labels[item]!,
      value: value,
      onChanged: onChanged,
    );
  }
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({required this.notice});
  final LauncherNews notice;

  @override
  Widget build(BuildContext context) => LauncherGlassCard(
    key: ValueKey('notice-${notice.id}'),
    onTap: () => showLauncherSheet(
      context,
      title: notice.title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              LauncherBadge(label: notice.tag),
              LauncherBadge(label: notice.date),
            ],
          ),
          const SizedBox(height: 22),
          Text(notice.body, style: const TextStyle(fontSize: 15, height: 1.8)),
        ],
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            LauncherBadge(label: notice.tag, icon: Icons.campaign_outlined),
            LauncherBadge(label: notice.date),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          notice.title,
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(
          notice.summary,
          style: TextStyle(fontSize: 13, height: 1.6, color: flMuted(context)),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Text(
                '查看详情',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_rounded,
              size: 18,
              color: Theme.of(context).colorScheme.primary,
            ),
          ],
        ),
      ],
    ),
  );
}

class _UpdateCard extends StatelessWidget {
  const _UpdateCard({required this.controller});
  final LauncherPreviewController controller;

  @override
  Widget build(BuildContext context) => LauncherGlassCard(
    tint: Theme.of(context).colorScheme.primary,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            LauncherIconTile(icon: Icons.system_update_alt_rounded, size: 46),
            SizedBox(width: 14),
            Expanded(
              child: Text(
                'Matrix UI',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Text('当前预览版本', style: TextStyle(fontSize: 12, color: flMuted(context))),
        const SizedBox(height: 7),
        const Text(
          launcherPreviewVersion,
          key: ValueKey('launcher-version-label'),
          style: TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.w700,
            letterSpacing: -1,
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            key: const ValueKey('check-update'),
            onPressed: () {
              controller.previewUpdateCheck();
              showLauncherDemoMessage(context, '已记录更新预览；未进行在线检查。');
            },
            icon: const Icon(Icons.refresh_rounded, size: 20),
            label: const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('检查更新'),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          '此入口仅演示反馈，不会联网或下载文件。',
          style: TextStyle(fontSize: 12, height: 1.6, color: flMuted(context)),
        ),
      ],
    ),
  );
}

class _LogCard extends StatelessWidget {
  const _LogCard({required this.entry});
  final LauncherLogEntry entry;

  String get _time {
    final local = entry.time.toLocal();
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    return '${twoDigits(local.hour)}:${twoDigits(local.minute)}:${twoDigits(local.second)}';
  }

  @override
  Widget build(BuildContext context) {
    final success = entry.level == LauncherLogLevel.success;
    final accent = success
        ? const Color(0xFF318978)
        : Theme.of(context).colorScheme.primary;
    return LauncherGlassCard(
      key: ValueKey('log-entry-${entry.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              LauncherBadge(
                label: success ? '完成' : '信息',
                color: accent,
                icon: success
                    ? Icons.check_rounded
                    : Icons.info_outline_rounded,
              ),
              Text(
                _time,
                style: TextStyle(
                  fontSize: 12,
                  color: flMuted(context),
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Text(
            entry.title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 7),
          Text(
            entry.detail,
            style: TextStyle(
              fontSize: 13,
              height: 1.6,
              color: flMuted(context),
            ),
          ),
        ],
      ),
    );
  }
}
