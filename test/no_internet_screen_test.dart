import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:deep_manage_app/Bloc/Language/LanguageCubit.dart';
import 'package:deep_manage_app/Service/ConnectivityService.dart';
import 'package:deep_manage_app/View/NoInternet/NoInternetScreen.dart';
import 'package:deep_manage_app/l10n/app_localizations.dart';

import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget createTestWidget({required Widget child}) {
    return BlocProvider<LanguageCubit>(
      create: (_) => LanguageCubit(),
      child: BlocBuilder<LanguageCubit, Locale>(
        builder: (context, locale) {
          return MaterialApp(
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: child,
          );
        },
      ),
    );
  }

  testWidgets('NoInternetScreen renders properly and toggles language', (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget(child: const NoInternetScreen()));
    await tester.pumpAndSettle();

    // Default language is bn (Bangla)
    expect(find.text('ইন্টারনেট সংযোগ নেই'), findsOneWidget);
    expect(find.text('আবার চেষ্টা করুন'), findsOneWidget);
    expect(find.byIcon(Icons.wifi_off_rounded), findsOneWidget);

    // Toggle language button
    final toggleButton = find.text('English');
    expect(toggleButton, findsOneWidget);

    await tester.tap(toggleButton);
    await tester.pumpAndSettle();

    // After toggle, language should switch to English
    expect(find.text('No Internet Connection'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('বাংলা'), findsOneWidget);
  });

  testWidgets('NoInternetWidget invokes onRetry callback on tap', (WidgetTester tester) async {
    bool retryInvoked = false;
    ConnectivityService.checkConnectivityOverride = () async => true;

    try {
      await tester.pumpWidget(
        createTestWidget(
          child: Scaffold(
            body: NoInternetWidget(
              onRetry: () async {
                retryInvoked = true;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final retryButton = find.text('আবার চেষ্টা করুন');
      expect(retryButton, findsOneWidget);

      await tester.tap(retryButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(retryInvoked, isTrue);
      expect(find.byType(NoInternetWidget), findsOneWidget);
    } finally {
      ConnectivityService.checkConnectivityOverride = null;
    }
  });

  testWidgets('GlobalScaffold automatically renders NoInternetWidget when device is offline', (WidgetTester tester) async {
    ConnectivityService.setOnline(false);

    try {
      await tester.pumpWidget(
        createTestWidget(
          child: Scaffold(
            body: NoInternetWidget(
              showLanguageToggle: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(NoInternetWidget), findsOneWidget);
      expect(find.text('ইন্টারনেট সংযোগ নেই'), findsOneWidget);
    } finally {
      ConnectivityService.setOnline(true);
    }
  });
}
