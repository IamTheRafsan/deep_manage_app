import 'package:deep_manage_app/Styles/Color.dart';
import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/Navigation/NavigationBloc.dart';
import '../../Bloc/Navigation/NavigationEvent.dart';
import '../../Bloc/Navigation/NavigationState.dart';

/// The app-wide bottom tab bar (Home / Overview / Notifications / Profile).
///
/// Used in two places:
///  - the root tab shell (CustomBottomNavigationBar), and
///  - every GlobalScaffold screen, so the bar is visible throughout the app.
///
/// When [popToRoot] is true (deep screens), tapping a tab first pops back to
/// the root shell and then switches to the tapped tab.
class AppBottomBar extends StatelessWidget {
  final bool popToRoot;

  const AppBottomBar({super.key, this.popToRoot = false});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NavigationBloc, NavigationState>(
      builder: (context, state) {
        return Container(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.2),
                blurRadius: 10,
                spreadRadius: 3,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: ClipRRect(
            child: BottomNavigationBar(
              currentIndex: state.currentTab,
              onTap: (index) {
                if (index == 4) {
                  Scaffold.of(context).openEndDrawer();
                } else {
                  context.read<NavigationBloc>().add(NavigationTabChanged(index));
                  if (popToRoot) {
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  }
                }
              },
              type: BottomNavigationBarType.fixed,
              iconSize: 30,
              selectedFontSize: 13,
              unselectedFontSize: 11,
              backgroundColor: color.primaryColor,
              selectedItemColor: color.secondaryColor,
              unselectedItemColor: Colors.white70,
              showUnselectedLabels: true,
              items: [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home, size: state.currentTab == 0 ? 30 : 25),
                  label: AppLocalizations.of(context).home,
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.shopping_bag_rounded,
                      size: state.currentTab == 1 ? 30 : 25),
                  label: AppLocalizations.of(context).overview,
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.point_of_sale_rounded,
                      size: state.currentTab == 2 ? 30 : 25),
                  label: AppLocalizations.of(context).pos,
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.person, size: state.currentTab == 3 ? 30 : 25),
                  label: AppLocalizations.of(context).profile,
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.grid_view_sharp, size: state.currentTab == 4 ? 30 : 25),
                  label: AppLocalizations.of(context).menu,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
