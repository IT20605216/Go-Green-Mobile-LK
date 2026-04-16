import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';

import 'package:gogreen/core/services/internet_provider.dart';
import 'package:gogreen/core/services/notification_service.dart';
import 'package:gogreen/core/services/sign_in_provider.dart';
import 'package:gogreen/screen/common/auth/splash/splash_screen.dart';
import 'package:gogreen/screen/common/auth/signUp/sign_up_bloc.dart';
import 'package:gogreen/screen/common/loading_cubit.dart';
import 'package:provider/provider.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gogreen/shared/routes/routes.dart';
import 'package:gogreen/core/utils/app_localizations.dart';
import 'package:gogreen/core/services/firebase_options.dart';
import 'package:gogreen/screen/common/auth/authentication_bloc.dart';
import 'package:flutter/services.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  final NotificationService notificationService = NotificationService();
  await notificationService.init();
  await dotenv.load(fileName: 'lib/config/.env');
  SharedPreferences prefs = await SharedPreferences.getInstance();
  String? languageCode = prefs.getString('languageCode') ?? 'en';

  runApp(MyApp(initialLocale: Locale(languageCode)));
}

class MyApp extends StatefulWidget {
  final Locale initialLocale;

  const MyApp({Key? key, required this.initialLocale}) : super(key: key);

  @override
  MyAppState createState() => MyAppState();
}

class MyAppState extends State<MyApp> with WidgetsBindingObserver {
  bool _initialized = false;
  bool _error = false;
  late Locale _locale;
  StreamSubscription? _sub;

  @override
  void initState() {
    super.initState();
    _locale = widget.initialLocale;
    initializeFlutterFire();
  }

  void setLocale(Locale locale) async {
    setState(() {
      _locale = locale;
    });
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('languageCode', locale.languageCode);
  }

  void initializeFlutterFire() async {
    try {
      // Firebase is already initialized in main(), just load locale
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? languageCode = prefs.getString('languageCode') ?? 'en';
      _locale = Locale(languageCode);
      setState(() {
        _initialized = true;
      });
    } catch (e) {
      setState(() {
        _error = true;
      });
    }
  }

  void handleDeepLink(String link) {
    Uri uri = Uri.parse(link);
    if (uri.path == '/open') {
      Navigator.pushNamed(context, '/home', arguments: uri.queryParameters);
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_error) {
      return const MaterialApp(
          home: Scaffold(
              body: Center(child: Text('Failed to initialise firebase!'))));
    }

    if (!_initialized) {
      return Container(
          color: Colors.white,
          child: const Center(child: CircularProgressIndicator()));
    }

    return BlocProvider<AuthenticationBloc>(
      create: (_) => AuthenticationBloc(),
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => SignInProvider()),
          ChangeNotifierProvider(create: (_) => InternetProvider()),
          BlocProvider<LoadingCubit>(
            create: (context) => LoadingCubit(),
          ),
          BlocProvider<SignUpBloc>(
            create: (context) => SignUpBloc(),
          ),
        ],
        child: ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (context, child) => MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: _locale,
            supportedLocales: const [Locale('en'), Locale('si')],
            localizationsDelegates: const [
              AppLocalizationsDelegate(),
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            initialRoute: SplashScreen.routeName,
            routes: routes,
            builder: EasyLoading.init(),
          ),
        ),
      ),
    );
  }
}
