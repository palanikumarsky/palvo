import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/theme/app_colors.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:palvo/features/auth/models/user.dart';
import 'package:palvo/features/profile/models/space.dart';

// Pieces of the wide layout's dark sidebar, modelled on palvo-web's
// AppLayout, SpaceSwitcher and UserMenu.

String _roleLabel(SpaceRole role) => switch (role) {
  SpaceRole.owner => AppConstants.roleOwner,
  SpaceRole.admin => AppConstants.roleAdmin,
  SpaceRole.member || SpaceRole.unknown => AppConstants.roleMember,
};

String _spaceLine(Space space) {
  final type = space.typeLabel;
  final role = space.status == SpaceStatus.pending
      ? AppConstants.waitingForAdmin
      : _roleLabel(space.role);
  return type.isEmpty ? role : '$type · $role';
}

/// The space's first letter on an indigo rounded square.
class SpaceMark extends StatelessWidget {
  final Space space;
  final double size;

  const SpaceMark({super.key, required this.space, this.size = 36});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: context.palette.primary,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        space.initial,
        style: const TextStyle(
          color: AppColors.white,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Mint pill with an unread count, as in palvo-web's sidebar.
class SidebarBadge extends StatelessWidget {
  final int count;
  final String? semanticsLabel;

  const SidebarBadge({super.key, required this.count, this.semanticsLabel});

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return const SizedBox.shrink();
    return Semantics(
      label: semanticsLabel ?? '$count ${AppConstants.unread}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: AppColors.mint,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          count > 99 ? '99+' : '$count',
          style: const TextStyle(
            color: Color(0xFF064E3B),
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

/// A 44px navigation row: icon, label and an optional badge.
class SidebarItem extends StatelessWidget {
  final Widget leading;
  final String label;
  final bool selected;

  /// Bold white label, for rows with unread messages.
  final bool emphasized;
  final Widget? trailing;
  final VoidCallback onTap;

  const SidebarItem({
    super.key,
    required this.leading,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.emphasized = false,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? palette.sidebarHover : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          hoverColor: palette.sidebarHover,
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                IconTheme.merge(
                  data: IconThemeData(size: 16, color: palette.sidebarMuted),
                  child: leading,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: emphasized
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: selected || emphasized
                          ? AppColors.white
                          : palette.sidebarText,
                    ),
                  ),
                ),
                if (trailing != null) ...[const SizedBox(width: 8), trailing!],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Uppercase section heading with an optional "+" action.
class SidebarSection extends StatelessWidget {
  final String title;
  final VoidCallback? onTitleTap;
  final String? actionTooltip;
  final VoidCallback? onAction;
  final List<Widget> children;

  const SidebarSection({
    super.key,
    required this.title,
    required this.children,
    this.onTitleTap,
    this.actionTooltip,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final heading = Text(
      title.toUpperCase(),
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
        color: palette.sidebarMuted,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 36,
          child: Row(
            children: [
              const SizedBox(width: 12),
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: onTitleTap == null
                      ? heading
                      : InkWell(onTap: onTitleTap, child: heading),
                ),
              ),
              if (onAction != null)
                IconButton(
                  tooltip: actionTooltip,
                  onPressed: onAction,
                  visualDensity: VisualDensity.compact,
                  hoverColor: palette.sidebarHover,
                  icon: Icon(
                    LucideIcons.plus,
                    size: 16,
                    color: palette.sidebarText,
                  ),
                ),
            ],
          ),
        ),
        for (final child in children)
          Padding(padding: const EdgeInsets.only(bottom: 2), child: child),
      ],
    );
  }
}

/// The current space at the top of the sidebar, opening a menu of the
/// user's spaces.
class SidebarSpaceSwitcher extends StatelessWidget {
  final Space current;
  final List<Space> spaces;
  final ValueChanged<Space> onSelect;
  final VoidCallback onJoinWithCode;
  final VoidCallback onNewSpace;

  const SidebarSpaceSwitcher({
    super.key,
    required this.current,
    required this.spaces,
    required this.onSelect,
    required this.onJoinWithCode,
    required this.onNewSpace,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return LayoutBuilder(
      builder: (context, constraints) => MenuAnchor(
        alignmentOffset: const Offset(0, 8),
        style: _menuStyle(palette, constraints.maxWidth),
        menuChildren: [
          _MenuHeading(AppConstants.mySpaces),
          for (final space in spaces)
            MenuItemButton(
              // Pending spaces can't be opened yet.
              onPressed: space.status == SpaceStatus.verified
                  ? () => onSelect(space)
                  : null,
              style: _menuItemStyle(palette, selected: space.id == current.id),
              leadingIcon: SpaceMark(space: space),
              trailingIcon: space.id == current.id
                  ? Icon(LucideIcons.check, size: 16, color: palette.accent)
                  : null,
              child: SizedBox(
                width: constraints.maxWidth - 120,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      space.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: palette.textPrimary,
                      ),
                    ),
                    Text(
                      _spaceLine(space),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: palette.textMuted),
                    ),
                  ],
                ),
              ),
            ),
          Divider(height: 13, color: palette.border),
          MenuItemButton(
            onPressed: onJoinWithCode,
            style: _menuItemStyle(palette, accent: true),
            leadingIcon: const Icon(LucideIcons.link, size: 16),
            child: const Text(AppConstants.joinWithCode),
          ),
          MenuItemButton(
            onPressed: onNewSpace,
            style: _menuItemStyle(palette, accent: true),
            leadingIcon: const Icon(LucideIcons.plus, size: 16),
            child: const Text(AppConstants.newSpace),
          ),
        ],
        builder: (context, controller, _) => Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () =>
                controller.isOpen ? controller.close() : controller.open(),
            hoverColor: palette.sidebarHover,
            child: Container(
              constraints: const BoxConstraints(minHeight: 56),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                children: [
                  SpaceMark(space: current),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          current.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.white,
                          ),
                        ),
                        Text(
                          _spaceLine(current),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: palette.sidebarMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    LucideIcons.chevronsUpDown,
                    size: 16,
                    color: palette.sidebarMuted,
                    semanticLabel: AppConstants.switchSpace,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The signed-in user at the bottom of the sidebar, opening a menu with
/// Profile and Sign out.
class SidebarUserMenu extends StatelessWidget {
  final User user;
  final bool profileSelected;
  final VoidCallback onProfile;
  final VoidCallback onSignOut;

  const SidebarUserMenu({
    super.key,
    required this.user,
    required this.onProfile,
    required this.onSignOut,
    this.profileSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return LayoutBuilder(
      builder: (context, constraints) => MenuAnchor(
        alignmentOffset: const Offset(0, 8),
        style: _menuStyle(palette, constraints.maxWidth),
        menuChildren: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
            child: SizedBox(
              width: constraints.maxWidth - 40,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: palette.textPrimary,
                    ),
                  ),
                  Text(
                    user.email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: palette.textMuted),
                  ),
                ],
              ),
            ),
          ),
          MenuItemButton(
            onPressed: onProfile,
            style: _menuItemStyle(palette, selected: profileSelected),
            leadingIcon: const Icon(LucideIcons.userRound, size: 16),
            child: const Text(AppConstants.profile),
          ),
          Divider(height: 13, color: palette.border),
          MenuItemButton(
            onPressed: onSignOut,
            style: _menuItemStyle(palette, danger: true),
            leadingIcon: const Icon(LucideIcons.logOut, size: 16),
            child: const Text(AppConstants.signOut),
          ),
        ],
        builder: (context, controller, _) => Semantics(
          button: true,
          label: '${AppConstants.accountMenuFor} ${user.name}',
          excludeSemantics: true,
          child: Material(
            color: AppColors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () =>
                  controller.isOpen ? controller.close() : controller.open(),
              hoverColor: AppColors.white.withValues(alpha: 0.05),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: palette.primary,
                      child: Text(
                        user.name.trim().isEmpty
                            ? '?'
                            : user.name.trim()[0].toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.white,
                            ),
                          ),
                          Text(
                            user.email,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: palette.sidebarMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      LucideIcons.chevronsUpDown,
                      size: 16,
                      color: palette.sidebarMuted,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuHeading extends StatelessWidget {
  final String text;

  const _MenuHeading(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.6,
          color: context.palette.textMuted,
        ),
      ),
    );
  }
}

MenuStyle _menuStyle(AppPalette palette, double width) => MenuStyle(
  backgroundColor: WidgetStatePropertyAll(palette.surface),
  surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
  elevation: const WidgetStatePropertyAll(12),
  minimumSize: WidgetStatePropertyAll(Size(width, 0)),
  maximumSize: WidgetStatePropertyAll(Size(width, 480)),
  padding: const WidgetStatePropertyAll(EdgeInsets.all(8)),
  shape: WidgetStatePropertyAll(
    RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: BorderSide(color: palette.border),
    ),
  ),
);

ButtonStyle _menuItemStyle(
  AppPalette palette, {
  bool selected = false,
  bool accent = false,
  bool danger = false,
}) {
  final foreground = danger
      ? palette.danger
      : accent
      ? palette.accent
      : palette.textPrimary;
  return MenuItemButton.styleFrom(
    foregroundColor: foreground,
    iconColor: foreground,
    backgroundColor: selected ? palette.surfaceMuted : null,
    minimumSize: const Size.fromHeight(44),
    // Desktop defaults to compact density, which squashes two-line rows.
    visualDensity: VisualDensity.standard,
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
  );
}
