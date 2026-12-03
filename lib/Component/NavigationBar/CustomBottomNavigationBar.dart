import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/Styles/AppText.dart';
import 'package:deep_manage_app/Styles/Color.dart';
import 'package:deep_manage_app/View/HomeScreen/HomeScreen.dart';
import 'package:deep_manage_app/View/Notifications/NotificationsScreen.dart';
import 'package:deep_manage_app/View/Profile/ProfileScreen.dart';
import 'package:deep_manage_app/View/PurchaseScreen.dart';
import 'package:deep_manage_app/View/ProductOverview/ProductOverviewScreen.dart';
import 'package:deep_manage_app/View/POS/PosScreen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/Navigation/NavigationBloc.dart';
import '../../Bloc/Navigation/NavigationEvent.dart';
import '../../Bloc/Navigation/NavigationState.dart';
import '../Responsive/ResponsiveLayout.dart';
import 'AppBottomBar.dart';

class CustomBottomNavigationBar extends StatefulWidget {
  const CustomBottomNavigationBar({super.key});

  @override
  State<CustomBottomNavigationBar> createState() => _CustomBottomNavigationBarState();
}

class _CustomBottomNavigationBarState extends State<CustomBottomNavigationBar> {
  // Tracks the previous tab index to determine slide direction
  int _previousTab = 0;

  @override
  Widget build(BuildContext context) {
    final List<Widget> _pages = [
      const HomeScreen(),
      const ProductOverviewScreen(),
      const PosScreen(),
      const ProfileScreen()
    ];

    return BlocConsumer<NavigationBloc, NavigationState>(
      listener: (context, state) {
        // The listener safely updates our reference point every time the tab changes
        _previousTab = state.currentTab;
      },
      builder: (context, state) {
        final currentTab = state.currentTab;
        // Compare current tab against the stored reference point
        final bool movingForward = currentTab >= _previousTab;

        Widget directionalTransition(Widget child, Animation<double> animation) {
          final isOldWidget = (child.key as ValueKey<int>).value != currentTab;

          Offset beginOffset;
          if (isOldWidget) {
            // Outgoing screen moves out of the way
            beginOffset = movingForward ? const Offset(-0.08, 0) : const Offset(0.08, 0);
          } else {
            // Incoming screen slides into view
            beginOffset = movingForward ? const Offset(0.08, 0) : const Offset(-0.08, 0);
          }

          final slideTween = Tween<Offset>(
            begin: beginOffset,
            end: Offset.zero,
          ).chain(CurveTween(curve: Curves.fastOutSlowIn));

          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: slideTween.animate(animation),
              child: child,
            ),
          );
        }

        if (ResponsiveLayout.isDesktop(context) || ResponsiveLayout.isTablet(context)) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: currentTab,
                  onDestinationSelected: (index) {
                    context.read<NavigationBloc>().add(NavigationTabChanged(index));
                  },
                  labelType: NavigationRailLabelType.all,
                  backgroundColor: color.primaryColor,
                  indicatorColor: Colors.white.withValues(alpha: 0.18),
                  selectedIconTheme: const IconThemeData(color: Colors.white, size: 26),
                  unselectedIconTheme: IconThemeData(
                      color: Colors.white.withValues(alpha: 0.72), size: 24),
                  selectedLabelTextStyle: AppTextStyles.label
                      .copyWith(color: Colors.white, fontWeight: FontWeight.w700),
                  unselectedLabelTextStyle: AppTextStyles.label
                      .copyWith(color: Colors.white.withValues(alpha: 0.72)),
                  // Destinations mirror [_pages] one-to-one (same order and
                  // labels as the phone bottom bar).
                  destinations: [
                    NavigationRailDestination(
                      icon: const Icon(Icons.home_outlined),
                      selectedIcon: const Icon(Icons.home_rounded),
                      label: Text(AppLocalizations.of(context).home),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.shopping_bag_outlined),
                      selectedIcon: const Icon(Icons.shopping_bag_rounded),
                      label: Text(AppLocalizations.of(context).overview),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.point_of_sale_outlined),
                      selectedIcon: const Icon(Icons.point_of_sale_rounded),
                      label: Text(AppLocalizations.of(context).pos),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.person_outline_rounded),
                      selectedIcon: const Icon(Icons.person_rounded),
                      label: Text(AppLocalizations.of(context).profile),
                    ),
                  ],
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    transitionBuilder: directionalTransition,
                    child: KeyedSubtree(
                      key: ValueKey<int>(currentTab),
                      child: _pages[currentTab],
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: directionalTransition,
            child: KeyedSubtree(
              key: ValueKey<int>(currentTab),
              child: _pages[currentTab],
            ),
          ),
          bottomNavigationBar: null,
        );
      },
    );
  }
}
