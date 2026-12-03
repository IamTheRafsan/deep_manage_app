import 'package:deep_manage_app/Styles/AppText.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';
import 'package:deep_manage_app/Styles/Color.dart';
import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/Navigation/NavigationBloc.dart';
import '../../Bloc/Navigation/NavigationEvent.dart';
import '../../Bloc/Navigation/NavigationState.dart';

/// The app-wide bottom tab bar (Home / Overview / POS / Profile / Menu).
///
/// Used in two places:
///  - the root tab shell (CustomBottomNavigationBar), and
///  - every GlobalScaffold screen, so the bar is visible throughout the app.
///
/// When [popToRoot] is true (deep screens), tapping a tab first pops back to
/// the root shell and then switches to the tapped tab. Tapping "Menu" (index 4)
/// opens the end drawer of the enclosing Scaffold.
///
/// Visual: teal gradient bar with rounded top corners; the POS tab is a raised
/// circular "hero" button in the centre.
class AppBottomBar extends StatelessWidget {
  final bool popToRoot;

  const AppBottomBar({super.key, this.popToRoot = false});

  static const int _posIndex = 2;
  static const int _menuIndex = 4;

  /// Height of the bar itself (excluding the system inset).
  static const double _barHeight = 64;

  /// How far the POS circle rises above the bar. This strip is part of the
  /// widget (transparent) so the raised part of the button stays tappable.
  static const double _overhang = 22;

  static const double _posDiameter = 56;

  void _onTap(BuildContext context, int index) {
    if (index == _menuIndex) {
      Scaffold.of(context).openEndDrawer();
    } else {
      context.read<NavigationBloc>().add(NavigationTabChanged(index));
      if (popToRoot) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final double bottomInset = MediaQuery.of(context).padding.bottom;

    return BlocBuilder<NavigationBloc, NavigationState>(
      builder: (context, state) {
        final int current = state.currentTab;

        Widget tab(int index, IconData icon, IconData activeIcon, String label) {
          return Expanded(
            child: _NavTab(
              icon: icon,
              activeIcon: activeIcon,
              label: label,
              selected: current == index,
              onTap: () => _onTap(context, index),
            ),
          );
        }

        return SizedBox(
          height: _overhang + _barHeight + bottomInset,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              // ── The bar ───────────────────────────────────────────────────
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: _barHeight + bottomInset,
                child: Container(
                  padding: EdgeInsets.only(bottom: bottomInset),
                  decoration: const BoxDecoration(
                    gradient: AppGradients.bottomBar,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(AppRadius.sheet),
                    ),
                    boxShadow: AppShadows.bottomNav,
                  ),
                  child: Row(
                    children: [
                      tab(0, Icons.home_outlined, Icons.home_rounded, l10n.home),
                      tab(1, Icons.shopping_bag_outlined, Icons.shopping_bag_rounded,
                          l10n.overview),
                      // Space for the raised POS button; its label sits here.
                      Expanded(
                        child: _PosLabel(
                          label: l10n.pos,
                          selected: current == _posIndex,
                          onTap: () => _onTap(context, _posIndex),
                        ),
                      ),
                      tab(3, Icons.person_outline_rounded, Icons.person_rounded,
                          l10n.profile),
                      tab(_menuIndex, Icons.grid_view_outlined, Icons.grid_view_rounded,
                          l10n.menu),
                    ],
                  ),
                ),
              ),

              // ── Raised POS hero button ────────────────────────────────────
              Positioned(
                top: 0,
                child: _PosButton(
                  diameter: _posDiameter,
                  selected: current == _posIndex,
                  tooltip: l10n.pos,
                  onTap: () => _onTap(context, _posIndex),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// A regular tab: icon with a soft white pill when active, label below.
class _NavTab extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavTab({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color fg = selected ? Colors.white : Colors.white.withValues(alpha: 0.72);

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkResponse(
        onTap: onTap,
        radius: 36,
        highlightColor: Colors.transparent,
        splashColor: Colors.white24,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: AppMotion.surfaceEnter,
              curve: AppMotion.enterCurve,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: selected
                    ? Colors.white.withValues(alpha: 0.18)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Icon(selected ? activeIcon : icon, color: fg, size: 24),
            ),
            const SizedBox(height: 3),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: AppTextStyles.label.copyWith(
                    color: fg,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    height: 1.2,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Label under the raised POS circle (the circle itself is drawn separately).
class _PosLabel extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _PosLabel({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkResponse(
      onTap: onTap,
      radius: 36,
      highlightColor: Colors.transparent,
      splashColor: Colors.white24,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: AppTextStyles.label.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
              ),
            ),
          ),
          // Matches the baseline of the other tab labels (vertically centred
          // icon-pill + label column).
          const SizedBox(height: 7),
        ],
      ),
    );
  }
}

/// The raised circular POS button.
class _PosButton extends StatelessWidget {
  final double diameter;
  final bool selected;
  final String tooltip;
  final VoidCallback onTap;

  const _PosButton({
    required this.diameter,
    required this.selected,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        selected: selected,
        label: tooltip,
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: AppMotion.surfaceEnter,
            curve: AppMotion.enterCurve,
            width: diameter,
            height: diameter,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              // Active: filled teal gradient; idle: white with teal icon.
              gradient: selected ? AppGradients.primary : null,
              color: selected ? null : Colors.white,
              border: Border.all(color: Colors.white, width: 4),
              boxShadow: [
                BoxShadow(
                  color: color.primaryColor.withValues(alpha: selected ? 0.45 : 0.30),
                  blurRadius: selected ? 20 : 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Icon(
              Icons.point_of_sale_rounded,
              size: 26,
              color: selected ? Colors.white : color.primaryColor,
            ),
          ),
        ),
      ),
    );
  }
}
