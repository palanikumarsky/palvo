import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:palvo/core/theme/app_palette.dart';

/// 44px rounded square with a back chevron, or a close cross for screens
/// opened as dialogs.
class AppBackButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final bool close;

  const AppBackButton({super.key, this.onPressed, this.close = false});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      label: close ? 'Close' : 'Back',
      child: Material(
        color: palette.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: palette.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed ?? () => Navigator.of(context).maybePop(),
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(
              close ? LucideIcons.x : LucideIcons.chevronLeft,
              size: 20,
              color: palette.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

/// Header for pushed screens: back button, a 20–22px title with an optional
/// subtitle, and an optional action on the right. Replaces the app bar.
class PageHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final bool close;
  final VoidCallback? onBack;

  const PageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.close = false,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        children: [
          // Hidden at the root of the wide layout's content pane.
          if (onBack != null || Navigator.of(context).canPop()) ...[
            AppBackButton(close: close, onPressed: onBack),
            const SizedBox(width: 12),
          ] else
            const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                    color: palette.textPrimary,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12.5, color: palette.textMuted),
                  ),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 12), trailing!],
        ],
      ),
    );
  }
}

/// Large left-aligned headline with an optional muted line under it, used
/// at the top of onboarding and tab screens.
class Headline extends StatelessWidget {
  final String text;
  final String? subtitle;
  final double size;

  const Headline(this.text, {super.key, this.subtitle, this.size = 30});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          text,
          style: TextStyle(
            fontSize: size,
            height: 1.18,
            fontWeight: FontWeight.w800,
            letterSpacing: size >= 32 ? -1 : -0.8,
            color: palette.textPrimary,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 8),
          Text(
            subtitle!,
            style: TextStyle(
              fontSize: 15,
              height: 1.45,
              color: palette.textMuted,
            ),
          ),
        ],
      ],
    );
  }
}

/// Surface header for conversations: a back chevron, a title with an
/// optional leading icon and a subtitle, and an optional trailing action.
class ChatAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String subtitle;
  final Widget? titleLeading;
  final Widget? trailing;

  /// Replaces popping the route, e.g. closing a docked thread panel.
  final VoidCallback? onBack;

  /// A cross instead of the back chevron.
  final bool close;

  const ChatAppBar({
    super.key,
    required this.title,
    required this.subtitle,
    this.titleLeading,
    this.trailing,
    this.onBack,
    this.close = false,
  });

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: palette.surface,
      child: SafeArea(
        bottom: false,
        child: Container(
          height: 64,
          padding: const EdgeInsets.only(left: 4, right: 12),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: palette.border)),
          ),
          child: Row(
            children: [
              // Hidden at the root of the wide layout's content pane.
              if (onBack != null || Navigator.of(context).canPop()) ...[
                IconButton(
                  tooltip: close
                      ? MaterialLocalizations.of(context).closeButtonTooltip
                      : MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: onBack ?? () => Navigator.of(context).maybePop(),
                  icon: Icon(
                    close ? LucideIcons.x : LucideIcons.chevronLeft,
                    size: 22,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(width: 2),
              ] else
                const SizedBox(width: 16),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (titleLeading != null)
                          Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: titleLeading,
                          ),
                        Flexible(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                              color: palette.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: palette.textMuted),
                    ),
                  ],
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 8), trailing!],
            ],
          ),
        ),
      ),
    );
  }
}

/// 44px rounded square icon button on a muted fill, e.g. channel info.
class HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  const HeaderIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: palette.surfaceMuted,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(icon, size: 19, color: palette.textPrimary),
          ),
        ),
      ),
    );
  }
}

/// 44px indigo rounded square with a white icon and a tinted shadow, e.g.
/// compose next to the Messages title.
class PrimaryIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  const PrimaryIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Tooltip(
      message: tooltip,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: palette.primary.withValues(alpha: 0.28),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: palette.primary,
          borderRadius: BorderRadius.circular(14),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: SizedBox(
              width: 44,
              height: 44,
              child: Icon(icon, size: 19, color: palette.onPrimary),
            ),
          ),
        ),
      ),
    );
  }
}
