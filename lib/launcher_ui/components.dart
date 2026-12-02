import 'package:flutter/material.dart';

import '../flclash/glass.dart';
import '../flclash/motion.dart';
import '../flclash/original_navigation_dock.dart';
import '../flclash/theme.dart';
import 'models.dart';

class LauncherPage extends StatelessWidget {
  const LauncherPage({
    super.key,
    required this.title,
    this.eyebrow,
    this.subtitle,
    this.trailing,
    required this.children,
  });

  final String title;
  final String? eyebrow, subtitle;
  final Widget? trailing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    key: PageStorageKey('launcher-scroll-$title'),
    padding: EdgeInsets.fromLTRB(
      20,
      24,
      20,
      NavigationDock.insetOf(context) + 28,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (eyebrow != null) ...[
                    Text(
                      eyebrow!,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 7),
                  ],
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 31,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -.7,
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 12), trailing!],
          ],
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 10),
          Text(
            subtitle!,
            style: TextStyle(
              fontSize: 13,
              height: 1.6,
              color: flMuted(context),
            ),
          ),
        ],
        const SizedBox(height: 24),
        for (var i = 0; i < children.length; i++) ...[
          if (i != 0) const SizedBox(height: 16),
          children[i],
        ],
      ],
    ),
  );
}

class LauncherGlassCard extends StatelessWidget {
  const LauncherGlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.onTap,
    this.radius = FlTokens.radius,
    this.tint,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final double radius;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final content = FlGlassSurface(
      radius: radius,
      child: Ink(
        decoration: tint == null
            ? null
            : BoxDecoration(
                color: tint!.withValues(alpha: .06),
                borderRadius: BorderRadius.circular(radius),
              ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(radius),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
    return onTap == null ? content : FlPressScale(child: content);
  }
}

class LauncherSectionHeading extends StatelessWidget {
  const LauncherSectionHeading({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 3, top: 6),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
          ),
        ),
        if (actionLabel != null)
          TextButton(onPressed: onAction, child: Text(actionLabel!)),
      ],
    ),
  );
}

class LauncherBadge extends StatelessWidget {
  const LauncherBadge({super.key, required this.label, this.color, this.icon});

  final String label;
  final Color? color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final accent = color ?? Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: .09),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: accent),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class LauncherIconTile extends StatelessWidget {
  const LauncherIconTile({
    super.key,
    required this.icon,
    this.color,
    this.size = 48,
  });

  final IconData icon;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final accent = color ?? Theme.of(context).colorScheme.primary;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: .11),
        borderRadius: BorderRadius.circular(size * .31),
      ),
      child: Icon(icon, size: size * .49, color: accent),
    );
  }
}

class LauncherAvatar extends StatelessWidget {
  const LauncherAvatar({super.key, required this.account, this.size = 44});

  final LauncherAccount account;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '${account.name} 的头像',
    image: true,
    child: Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * .33),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            account.color.withValues(alpha: .2),
            account.color.withValues(alpha: .45),
          ],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: .5)),
      ),
      child: ExcludeSemantics(
        child: Text(
          account.initials,
          style: TextStyle(
            fontSize: size * .42,
            fontWeight: FontWeight.w800,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ),
    ),
  );
}

Future<void> showLauncherSheet(
  BuildContext context, {
  required String title,
  required Widget child,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  constraints: const BoxConstraints(maxWidth: 620),
  builder: (sheetContext) => ConstrainedBox(
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(sheetContext).height * .88,
    ),
    child: SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        24 +
            MediaQuery.viewInsetsOf(sheetContext).bottom +
            MediaQuery.paddingOf(sheetContext).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                tooltip: '关闭',
                onPressed: () => Navigator.of(sheetContext).pop(),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    ),
  ),
);

void showLauncherDemoMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          NavigationDock.insetOf(context) + 12,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    );
}
