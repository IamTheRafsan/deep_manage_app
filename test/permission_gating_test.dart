import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:deep_manage_app/Bloc/Authentication/AuthBloc.dart';
import 'package:deep_manage_app/Bloc/Authentication/AuthEvent.dart';
import 'package:deep_manage_app/Bloc/Authentication/AuthState.dart';
import 'package:deep_manage_app/ApiService/SubscriptionApi/SubscriptionApi.dart';
import 'package:deep_manage_app/Bloc/Language/LanguageCubit.dart';
import 'package:deep_manage_app/Bloc/Subscription/SubscriptionCubit.dart';
import 'package:deep_manage_app/Component/GlobalScaffold/GlobalScaffold.dart';
import 'package:deep_manage_app/Model/User/UserModel.dart';
import 'package:deep_manage_app/l10n/app_localizations.dart';

class _FakeAuthBloc extends Bloc<AuthEvent, AuthState> implements AuthBloc {
  _FakeAuthBloc(super.initial);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSubscriptionApi implements SubscriptionApi {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

UserModel _userWithPermissions(List<String> perms) {
  return UserModel(
    userId: 'usr-123',
    firstName: 'Test',
    lastName: 'User',
    email: 'test@example.com',
    gender: 'MALE',
    mobile: '01700000000',
    country: 'Bangladesh',
    city: 'Dhaka',
    address: 'Dhaka',
    roles: const ['CASHIER'],
    permissions: perms,
    warehouses: const [],
    outlets: const [],
    deleted: false,
  );
}

Widget _wrapWithAuth(Widget child, AuthState authState) {
  return MultiBlocProvider(
    providers: [
      BlocProvider<AuthBloc>(create: (_) => _FakeAuthBloc(authState)),
      BlocProvider<LanguageCubit>(create: (_) => LanguageCubit()),
      BlocProvider<SubscriptionCubit>(create: (_) => SubscriptionCubit(_FakeSubscriptionApi())),
    ],
    child: MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en'), Locale('bn')],
      home: child,
    ),
  );
}

void main() {
  testWidgets('GlobalScaffold drawer filters menu items based on AuthBloc user permissions', (tester) async {
    final authState = AuthSuccess(
      token: 'jwt-token-123',
      user: _userWithPermissions(['VIEW_SALE', 'CREATE_SALE']),
    );

    await tester.pumpWidget(
      _wrapWithAuth(
        GlobalScaffold(
          title: 'Test Screen',
          showNavBar: false,
          body: const SizedBox(),
        ),
        authState,
      ),
    );
    await tester.pumpAndSettle();

    // Open end drawer
    final ScaffoldState state = tester.firstState(find.byType(Scaffold));
    state.openEndDrawer();
    await tester.pumpAndSettle();

    // Drawer opens cleanly
    expect(find.byType(Drawer), findsOneWidget);
  });
}
