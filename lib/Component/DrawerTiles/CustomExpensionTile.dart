import 'package:flutter/material.dart';
import '../../Styles/AppText.dart';
import '../../Styles/AppTokens.dart';
import '../../Styles/Color.dart';

/// One tappable entry in the side menu.
class DrawerSubMenuItem {
  final IconData icon;
  final String title;
  final VoidCallback? onTap;
  /// Optional trailing widget, e.g. a premium lock icon.
  final Widget? trailing;

  DrawerSubMenuItem({
    required this.icon,
    required this.title,
    this.onTap,
    this.trailing,
  });
}

/// Teal gradient header at the top of the side menu, with soft "glass"
/// circles and a close button.
class AppDrawerHeader extends StatelessWidget {
  final String title;

  const AppDrawerHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    final double topInset = MediaQuery.of(context).padding.top;

    return Container(
      height: topInset + 96,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        gradient: AppGradients.primary,
        borderRadius: BorderRadius.only(bottomLeft: Radius.circular(AppRadius.sheet)),
      ),
      child: Stack(
        children: [
          // Decorative glass circles
          Positioned(
            right: -30,
            top: -20,
            child: _glassCircle(120),
          ),
          Positioned(
            right: 60,
            bottom: -40,
            child: _glassCircle(80),
          ),
          Positioned.fill(
            top: topInset,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(AppRadius.tile),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                    ),
                    child: const Icon(Icons.grid_view_rounded,
                        color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      title,
                      style: AppTextStyles.headline.copyWith(color: Colors.white),
                    ),
                  ),
                  Material(
                    color: Colors.white.withValues(alpha: 0.18),
                    shape: const CircleBorder(),
                    child: IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _glassCircle(double size) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.08),
          border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        ),
      );
}

/// A titled group of menu entries shown in one white card.
class DrawerMenuGroup extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const DrawerMenuGroup({super.key, required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    final List<Widget> rows = [];
    for (int i = 0; i < children.length; i++) {
      if (i > 0) {
        rows.add(const Divider(height: 1, indent: 64, endIndent: AppSpacing.lg));
      }
      rows.add(children[i]);
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg, AppSpacing.xl, AppSpacing.lg, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.xs, bottom: AppSpacing.sm),
            child: Text(
              title,
              style: AppTextStyles.label.copyWith(
                fontWeight: FontWeight.w600,
                letterSpacing: 0.4,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              borderRadius: AppRadius.cardAll,
              boxShadow: AppShadows.card,
            ),
            child: Material(
              color: color.surface,
              borderRadius: AppRadius.cardAll,
              clipBehavior: Clip.antiAlias,
              child: Column(children: rows),
            ),
          ),
        ],
      ),
    );
  }
}

/// A single row inside a [DrawerMenuGroup]. Closes the drawer, then runs
/// the item's action.
class DrawerMenuTile extends StatelessWidget {
  final DrawerSubMenuItem item;
  final bool dense;

  const DrawerMenuTile({super.key, required this.item, this.dense = false});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.pop(context); // close drawer
        item.onTap?.call();
      },
      child: Padding(
        padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.lg, vertical: dense ? 10 : AppSpacing.md),
        child: Row(
          children: [
            Container(
              width: dense ? 32 : 36,
              height: dense ? 32 : 36,
              alignment: Alignment.center,
              decoration: AppDecorations.iconCircle(color.primaryTint),
              child: Icon(item.icon,
                  color: color.primaryColor, size: dense ? 17 : 19),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                item.title,
                style: dense ? AppTextStyles.body : AppTextStyles.titleSmall,
              ),
            ),
            item.trailing ??
                const Icon(Icons.chevron_right_rounded,
                    color: color.textHint, size: 20),
          ],
        ),
      ),
    );
  }
}

/// Expandable row (used for Reports) that lives inside a [DrawerMenuGroup].
class DrawerExpansionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<DrawerSubMenuItem> children;

  const DrawerExpansionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Theme(
      // Remove ExpansionTile's default top/bottom divider lines.
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        leading: Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: AppDecorations.iconCircle(color.primaryTint),
          child: Icon(icon, color: color.primaryColor, size: 19),
        ),
        title: Text(title, style: AppTextStyles.titleSmall),
        iconColor: color.primaryColor,
        collapsedIconColor: color.textHint,
        backgroundColor: color.inputFill.withValues(alpha: 0.6),
        childrenPadding: const EdgeInsets.only(left: AppSpacing.md, bottom: AppSpacing.xs),
        children: children
            .map((item) => DrawerMenuTile(item: item, dense: true))
            .toList(),
      ),
    );
  }
}
