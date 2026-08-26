import 'package:deep_manage_app/l10n/app_localizations.dart';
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

class CustomBottomNavigationBar extends StatelessWidget {
  const CustomBottomNavigationBar({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Widget> _pages = [
      const HomeScreen(),
      const ProductOverviewScreen(),
      const PosScreen(),
      const NotificationsScreen(),
      const ProfileScreen()
    ];

    return BlocBuilder<NavigationBloc, NavigationState>(
      builder: (context, state) {
        if (ResponsiveLayout.isDesktop(context) || ResponsiveLayout.isTablet(context)) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: state.currentTab,
                  onDestinationSelected: (index) {
                    context.read<NavigationBloc>().add(NavigationTabChanged(index));
                  },
                  labelType: NavigationRailLabelType.all,
                  backgroundColor: color.primaryColor,
                  selectedIconTheme: IconThemeData(color: color.secondaryColor, size: 30),
                  unselectedIconTheme: const IconThemeData(color: Colors.white70, size: 25),
                  selectedLabelTextStyle: TextStyle(color: color.secondaryColor),
                  unselectedLabelTextStyle: const TextStyle(color: Colors.white70),
                  destinations:  [
                    NavigationRailDestination(
                      icon: Icon(Icons.home),
                      label: Text(AppLocalizations.of(context).home),
                    ),
                    const NavigationRailDestination(
                      icon: Icon(Icons.point_of_sale_rounded),
                      label: Text('POS'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.shopping_bag_rounded),
                      label: Text(AppLocalizations.of(context).overview),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.notifications_active),
                      label: Text(AppLocalizations.of(context).notifications),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.person),
                      label: Text(AppLocalizations.of(context).profile),
                    ),
                  ],
                ),
                Expanded(child: _pages[state.currentTab]),
              ],
            ),
          );
        }

        return Scaffold(
          body: _pages[state.currentTab],
          bottomNavigationBar: null,
        );
      },
    );
  }
}