import 'package:flutter/material.dart';

import '../flclash/controls.dart';
import '../flclash/theme.dart';
import 'backdrop.dart';
import 'components.dart';
import 'models.dart';

/// Account and appearance controls, backed only by the preview controller.
class LauncherProfilePage extends StatelessWidget {
  const LauncherProfilePage({super.key, required this.controller});

  final LauncherPreviewController controller;

  static const _accents = [
    FlTokens.blue,
    Color(0xFF7562C5),
    Color(0xFF238E7E),
    Color(0xFFC16E53),
  ];
  static const _accentNames = ['晴空蓝', '鸢尾紫', '薄荷绿', '陶土橙'];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final account = controller.activeAccount;
    return LauncherPage(
      eyebrow: 'MAKE IT YOURS',
      title: '我的',
      subtitle: '让每一次打开，都有你的风格。',
      children: [
        LauncherGlassCard(
          key: const ValueKey('manage-accounts'),
          onTap: () => _showAccounts(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '当前账号',
                style: TextStyle(fontSize: 12, color: flMuted(context)),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  LauncherAvatar(account: account, size: 58),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          account.name,
                          style: const TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          account.subtitle,
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.5,
                            color: flMuted(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 23,
                    color: flMuted(context),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  const LauncherBadge(
                    label: '示例账号',
                    icon: Icons.person_outline_rounded,
                  ),
                  LauncherBadge(
                    label: '${controller.accounts.length} 个账号 · 点击切换',
                  ),
                ],
              ),
            ],
          ),
        ),
        const LauncherSectionHeading(title: '外观与主题'),
        LauncherGlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SettingCaption(
                title: '主题模式',
                subtitle: '跟随日夜，也可以由你决定。',
                icon: Icons.contrast_rounded,
              ),
              const SizedBox(height: 18),
              _AdaptiveSegments<ThemeMode>(
                values: const [
                  ThemeMode.system,
                  ThemeMode.light,
                  ThemeMode.dark,
                ],
                value: controller.themeMode,
                label: (value) => switch (value) {
                  ThemeMode.system => '自动',
                  ThemeMode.light => '浅色',
                  ThemeMode.dark => '深色',
                },
                onChanged: controller.setThemeMode,
              ),
            ],
          ),
        ),
        LauncherGlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SettingCaption(
                title: '点缀色',
                subtitle: '按钮、导航与细节，一起换个心情。',
                icon: Icons.palette_outlined,
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 14,
                runSpacing: 15,
                children: [
                  for (var index = 0; index < _accents.length; index++)
                    _AccentChoice(
                      key: ValueKey('accent-$index'),
                      color: _accents[index],
                      label: _accentNames[index],
                      selected: controller.accentColor == _accents[index],
                      onTap: () => controller.setAccentColor(_accents[index]),
                    ),
                ],
              ),
            ],
          ),
        ),
        LauncherGlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SettingCaption(
                title: '背景',
                subtitle: '给玻璃之下，留一点想象。',
                icon: Icons.wallpaper_rounded,
              ),
              const SizedBox(height: 18),
              LayoutBuilder(
                builder: (context, constraints) {
                  final stacked =
                      constraints.maxWidth < 240 ||
                      MediaQuery.textScalerOf(context).scale(14) > 21;
                  final tiles = [
                    for (final background in LauncherBackground.values)
                      _BackgroundChoice(
                        key: ValueKey('background-${background.name}'),
                        value: background,
                        selected: controller.background == background,
                        stacked: stacked,
                        onTap: () => controller.setBackground(background),
                      ),
                  ];
                  if (stacked) {
                    return Column(
                      children: [
                        for (var index = 0; index < tiles.length; index++) ...[
                          if (index > 0) const SizedBox(height: 12),
                          tiles[index],
                        ],
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var index = 0; index < tiles.length; index++) ...[
                        if (index > 0) const SizedBox(width: 9),
                        Expanded(child: tiles[index]),
                      ],
                    ],
                  );
                },
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  key: const ValueKey('custom-background'),
                  onPressed: () => _showBackgroundPreview(context),
                  icon: const Icon(
                    Icons.add_photo_alternate_outlined,
                    size: 20,
                  ),
                  label: const Text('自定义背景'),
                ),
              ),
            ],
          ),
        ),
        const LauncherSectionHeading(title: '质感与动效'),
        LauncherGlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SettingCaption(
                title: '玻璃质感',
                subtitle: '沿用 AxonUI 的玻璃与悬浮导航。',
                icon: Icons.blur_on_rounded,
              ),
              const SizedBox(height: 18),
              _AdaptiveSegments<int>(
                values: const [0, 1, 2],
                value: controller.glassLevel,
                label: (value) => const ['关闭', '标准', '通透'][value],
                onChanged: controller.setGlassLevel,
              ),
            ],
          ),
        ),
        LauncherGlassCard(
          child: Row(
            children: [
              Expanded(
                child: _SettingCaption(
                  title: '减少动态效果',
                  subtitle: controller.reduceMotion
                      ? '使用更平静的切换效果。'
                      : '同时遵循系统的减少动态效果设置。',
                  icon: Icons.animation_rounded,
                ),
              ),
              const SizedBox(width: 8),
              Switch.adaptive(
                key: const ValueKey('reduce-motion'),
                value: controller.reduceMotion,
                onChanged: controller.setReduceMotion,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 0),
          child: Column(
            children: [
              Icon(
                Icons.auto_awesome_outlined,
                color: scheme.primary.withValues(alpha: .65),
                size: 22,
              ),
              const SizedBox(height: 10),
              Text(
                '按自己的方式，开始探索。',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: flMuted(context),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '账号与外观选择仅在本次预览中保留。',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  height: 1.7,
                  color: flMuted(context),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showAccounts(BuildContext context) {
    showLauncherSheet(
      context,
      title: '我的账号',
      child: ListenableBuilder(
        listenable: controller,
        builder: (sheetContext, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '选择一个示例身份，在首页查看切换效果。',
              style: TextStyle(height: 1.6, color: flMuted(sheetContext)),
            ),
            const SizedBox(height: 16),
            LauncherGlassCard(
              padding: EdgeInsets.zero,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final account in controller.accounts)
                    FlSettingRow(
                      key: ValueKey('account-${account.id}'),
                      title: account.name,
                      subtitle: account.subtitle,
                      leading: LauncherAvatar(account: account),
                      selected: account.id == controller.activeAccountId,
                      onTap: () => controller.selectAccount(account.id),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              key: const ValueKey('add-account'),
              onPressed: () => showDialog<void>(
                context: sheetContext,
                builder: (_) => _DemoAccountDialog(controller: controller),
              ),
              icon: const Icon(Icons.person_add_alt_rounded),
              label: const Text('添加示例账号'),
            ),
            const SizedBox(height: 13),
            Text(
              '仅展示账号列表与选择效果，不会登录或验证身份。',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                height: 1.6,
                color: flMuted(sheetContext),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showBackgroundPreview(BuildContext context) {
    showLauncherSheet(
      context,
      title: '自定义背景',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: LauncherBackdrop.colorsFor(controller.background),
              ),
            ),
            child: const Icon(
              Icons.add_photo_alternate_outlined,
              size: 52,
              color: Color(0xFF516780),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            '这会是放入你喜欢的风景的位置。',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Text(
            '当前仅展示背景入口，不会打开相册或读取图片。你可以返回页面，体验三种内置背景。',
            style: TextStyle(height: 1.7, color: flMuted(context)),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('继续预览'),
          ),
        ],
      ),
    );
  }
}

class _SettingCaption extends StatelessWidget {
  const _SettingCaption({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title, subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(
              icon,
              size: 20,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      Text(
        subtitle,
        style: TextStyle(fontSize: 12, height: 1.6, color: flMuted(context)),
      ),
    ],
  );
}

class _AdaptiveSegments<T> extends StatelessWidget {
  const _AdaptiveSegments({
    required this.values,
    required this.value,
    required this.label,
    required this.onChanged,
  });

  final List<T> values;
  final T value;
  final String Function(T) label;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.textScalerOf(context).scale(16) > 24) {
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final item in values)
            ChoiceChip(
              label: Text(label(item)),
              selected: value == item,
              onSelected: (_) => onChanged(item),
            ),
        ],
      );
    }
    return FlSegmented<T>(
      values: values,
      label: label,
      value: value,
      onChanged: onChanged,
    );
  }
}

class _AccentChoice extends StatelessWidget {
  const _AccentChoice({
    super.key,
    required this.color,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    button: true,
    selected: selected,
    excludeSemantics: true,
    onTap: onTap,
    child: Tooltip(
      message: label,
      child: InkWell(
        borderRadius: BorderRadius.circular(17),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: FlMotion.effective(context, FlMotion.short),
                width: 48,
                height: 48,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? color : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                  child: selected
                      ? const Icon(
                          Icons.check_rounded,
                          size: 21,
                          color: Colors.white,
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: flMuted(context),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _BackgroundChoice extends StatelessWidget {
  const _BackgroundChoice({
    super.key,
    required this.value,
    required this.selected,
    required this.stacked,
    required this.onTap,
  });

  final LauncherBackground value;
  final bool selected, stacked;
  final VoidCallback onTap;

  String get label => switch (value) {
    LauncherBackground.mist => '晨雾',
    LauncherBackground.aurora => '极光',
    LauncherBackground.dusk => '暮光',
  };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final preview = AnimatedContainer(
      duration: FlMotion.effective(context, FlMotion.short),
      height: 76,
      width: stacked ? 86 : double.infinity,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: selected ? scheme.primary : Colors.transparent,
          width: 2,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: LauncherBackdrop.colorsFor(value),
            ),
          ),
          child: Center(
            child: Container(
              width: 29,
              height: 29,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .45),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.white.withValues(alpha: .45),
                    blurRadius: 22,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    final caption = Text(
      label,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 12,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        color: selected ? scheme.primary : flMuted(context),
      ),
    );
    return Semantics(
      label: '$label背景',
      button: true,
      selected: selected,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 7),
          child: stacked
              ? Row(
                  children: [
                    preview,
                    const SizedBox(width: 16),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: caption,
                      ),
                    ),
                    if (selected)
                      Icon(
                        Icons.check_circle_rounded,
                        size: 23,
                        color: scheme.primary,
                      ),
                  ],
                )
              : Column(children: [preview, const SizedBox(height: 7), caption]),
        ),
      ),
    );
  }
}

class _DemoAccountDialog extends StatefulWidget {
  const _DemoAccountDialog({required this.controller});
  final LauncherPreviewController controller;

  @override
  State<_DemoAccountDialog> createState() => _DemoAccountDialogState();
}

class _DemoAccountDialogState extends State<_DemoAccountDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    widget.controller.addDemoAccount(_nameController.text);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: const Text('添加示例账号'),
    content: Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '取一个用于预览的昵称即可。',
            style: TextStyle(height: 1.6, color: flMuted(context)),
          ),
          const SizedBox(height: 20),
          TextFormField(
            key: const ValueKey('demo-account-name'),
            controller: _nameController,
            autofocus: true,
            maxLength: 16,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: '昵称',
              hintText: '例如：小岛探险家',
            ),
            validator: (value) =>
                (value?.trim().isEmpty ?? true) ? '请输入一个昵称' : null,
            onFieldSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 8),
          Text(
            '不需要邮箱、密码或其他登录信息。',
            style: TextStyle(
              fontSize: 12,
              height: 1.6,
              color: flMuted(context),
            ),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('取消'),
      ),
      FilledButton(
        key: const ValueKey('confirm-demo-account'),
        onPressed: _submit,
        child: const Text('添加'),
      ),
    ],
  );
}
