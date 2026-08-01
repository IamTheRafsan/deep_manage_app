import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:deep_manage_app/Bloc/Authentication/AuthBloc.dart';
import 'package:deep_manage_app/Bloc/Authentication/AuthState.dart';
import 'package:deep_manage_app/Model/LoginModel/AuthResponse.dart';
import 'package:deep_manage_app/Model/LoginModel/RegisterRequest.dart';
import 'package:deep_manage_app/Model/User/UserModel.dart';
import 'package:deep_manage_app/Repository/AuthRepository.dart';
import 'package:deep_manage_app/View/Authentication/RegisterScreen.dart';
import 'package:deep_manage_app/l10n/app_localizations.dart';

/// Sign-up tests, driven through the real screen and the real [AuthBloc] with
/// only the network faked.
///
/// Registration is the one flow where a mistake is unrecoverable from inside
/// the app: someone who ends up with the wrong business name, or who is told
/// "Bad Request" and gives up, has no second screen to fix it on. So these
/// assert what actually reaches the server and what the person is actually
/// told, rather than that the widgets render.

/// Records what the screen asked for and answers however the test wants.
class _FakeAuthRepository extends AuthRepository {
  _FakeAuthRepository() : super(Dio());

  RegisterRequest? lastRequest;
  Object? failWith;

  @override
  Future<AuthResponse> register(RegisterRequest request) async {
    lastRequest = request;
    if (failWith != null) throw failWith!;
    return AuthResponse(status: 'AUTHENTICATED', accessToken: 'token');
  }

  /// The bloc reads the stored profile after registering. Returning it here
  /// keeps SharedPreferences out of the test.
  @override
  Future<UserModel?> getUserData() async => UserModel(
        userId: 'u1',
        firstName: 'Ana',
        lastName: '',
        email: 'ana@shop.com',
        gender: 'FEMALE',
        mobile: '',
        country: '',
        city: '',
        address: '',
        roles: const ['Owner'],
        deleted: false,
      );
}

Widget _harness(AuthBloc bloc) {
  return BlocProvider<AuthBloc>.value(
    value: bloc,
    child: MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en'), Locale('bn')],
      home: const RegisterScreen(),
    ),
  );
}

Future<void> _fillForm(
  WidgetTester tester, {
  String business = 'Ana Store',
  String name = 'Ana Owner',
  String email = 'ana@shop.com',
  String password = 'secretpass',
  String? confirm,
}) async {
  await tester.enterText(find.byType(TextFormField).at(0), business);
  await tester.enterText(find.byType(TextFormField).at(1), name);
  await tester.enterText(find.byType(TextFormField).at(2), email);
  await tester.enterText(find.byType(TextFormField).at(3), password);
  await tester.enterText(find.byType(TextFormField).at(4), confirm ?? password);
  await tester.pumpAndSettle();
}

Future<void> _submit(WidgetTester tester) async {
  await tester.tap(find.text('Create Shop'));

  // runAsync, not pumpAndSettle, for two independent reasons: the button swaps
  // in a CircularProgressIndicator whose animation never settles, and the
  // bloc's work runs as real futures that the widget test's fake clock will
  // never advance on its own.
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
  await tester.pump();
}

void main() {
  late _FakeAuthRepository repository;
  late AuthBloc bloc;

  setUp(() {
    repository = _FakeAuthRepository();
    bloc = AuthBloc(authRepository: repository);
  });

  tearDown(() => bloc.close());

  testWidgets('a completed form registers the business and signs the owner in',
      (tester) async {
    await tester.pumpWidget(_harness(bloc));
    await _fillForm(tester);
    await _submit(tester);

    expect(repository.lastRequest, isNotNull);
    expect(repository.lastRequest!.businessName, 'Ana Store');
    expect(repository.lastRequest!.displayName, 'Ana Owner');
    expect(repository.lastRequest!.email, 'ana@shop.com');
    expect(bloc.state, isA<AuthSuccess>());
  });

  testWidgets('surrounding whitespace is trimmed off everything but the password',
      (tester) async {
    // Phone keyboards add a trailing space after autocomplete. Trimming the
    // email matters because the account is looked up by it; not trimming the
    // password matters because the server stores exactly what it is sent, so a
    // silent trim here would create a password nobody can type again.
    await tester.pumpWidget(_harness(bloc));
    await _fillForm(
      tester,
      business: '  Ana Store  ',
      name: '  Ana Owner  ',
      email: '  ana@shop.com  ',
      password: ' secretpass ',
    );
    await _submit(tester);

    expect(repository.lastRequest!.email, 'ana@shop.com');
    expect(repository.lastRequest!.businessName, 'Ana Store');
    expect(repository.lastRequest!.displayName, 'Ana Owner');
    expect(repository.lastRequest!.password, ' secretpass ');
  });

  testWidgets('an empty form does not reach the server', (tester) async {
    await tester.pumpWidget(_harness(bloc));
    await _submit(tester);

    expect(repository.lastRequest, isNull);
    expect(find.text('Please enter your business name'), findsOneWidget);
  });

  testWidgets('mismatched passwords do not reach the server', (tester) async {
    await tester.pumpWidget(_harness(bloc));
    await _fillForm(tester, password: 'secretpass', confirm: 'secretpasss');
    await _submit(tester);

    expect(repository.lastRequest, isNull);
    expect(find.text('Passwords do not match'), findsOneWidget);
  });

  testWidgets('a password shorter than the server allows is caught here',
      (tester) async {
    // The server's rule is 8-100. Letting a 5-character password through would
    // spend a round trip to come back with "password: size must be between 8
    // and 100" in a snackbar.
    await tester.pumpWidget(_harness(bloc));
    await _fillForm(tester, password: 'short');
    await _submit(tester);

    expect(repository.lastRequest, isNull);
    expect(find.text('Password must be at least 8 characters'), findsOneWidget);
  });

  testWidgets('the server\'s reason is what the user is shown', (tester) async {
    repository.failWith =
        Exception('Registration could not be completed. Try a different email address.');

    await tester.pumpWidget(_harness(bloc));
    await _fillForm(tester);
    await _submit(tester);

    expect(bloc.state, isA<AuthRegistrationFailure>());
    // "Exception: " is stripped, and the message is not replaced by the generic
    // login-failure wording that AuthFailure triggers elsewhere.
    expect(
      find.text('Registration could not be completed. Try a different email address.'),
      findsOneWidget,
    );
  });
}
