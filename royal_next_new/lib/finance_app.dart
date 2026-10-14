import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:royal_next_app/model/app_version_response.dart';
import 'package:royal_next_app/network/remote_service.dart';
import 'package:royal_next_app/providers/app_providers.dart';
import 'package:royal_next_app/routes/route_utils.dart';
import 'package:royal_next_app/theme/theme.dart';
import 'package:royal_next_app/widgets/bottom_bar.dart';
import 'package:royal_next_app/widgets/drawer.dart';
import 'package:royal_next_app/widgets/login/login.dart';
import 'package:royal_next_app/widgets/onboarding/onboarding.dart';
import 'package:royal_next_app/widgets/pages/page_1.dart';
import 'package:royal_next_app/widgets/pages/page_2.dart';
import 'package:royal_next_app/widgets/pages/page_3.dart';
import 'package:royal_next_app/widgets/pages/page_4.dart';
import 'package:royal_next_app/widgets/pages/page_5.dart';
import 'package:url_launcher/url_launcher.dart';

class FinanceApp extends StatefulWidget {
  const FinanceApp({
    super.key,
  });

  // This widget is the home bg of your application. It is stateful, meaning
  // that it has a State object (defined below) that contains fields that affect
  // how it looks.

  // This class is the configuration for the state. It holds the values (in this
  // case the title) provided by the parent (in this case the App widget) and
  // used by the build method of the State. Fields in a Widget subclass are
  // always marked "final".

  @override
  State<FinanceApp> createState() => _FinanceAppState();
}

class _FinanceAppState extends State<FinanceApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkForAppUpdate();
    });
  }

  Future<void> _checkForAppUpdate() async {
    final platform = defaultTargetPlatform;
    if (platform != TargetPlatform.android && platform != TargetPlatform.iOS) {
      return;
    }

    try {
      final appVersion = await PackageInfo.fromPlatform();
      final update = await RemoteService.fetchAppVersion();
      final isAndroid = platform == TargetPlatform.android;
      final latestVersion =
          isAndroid ? update.androidAppVersion : update.iosAppVersion;

      if (!_isNewerVersion(latestVersion, appVersion.version) || !mounted) {
        return;
      }

      await _showRequiredUpdateDialog(
        update,
        isAndroid ? update.androidAppUrl : update.iosAppUrl,
      );
    } catch (error, stackTrace) {
      debugPrint('Unable to check the app version: $error\n$stackTrace');
    }
  }

  bool _isNewerVersion(String latestVersion, String installedVersion) {
    final latest = _parseVersion(latestVersion);
    final installed = _parseVersion(installedVersion);

    for (var index = 0; index < 3; index++) {
      if (latest[index] != installed[index]) {
        return latest[index] > installed[index];
      }
    }
    return false;
  }

  List<int> _parseVersion(String version) {
    final coreVersion = version.split(RegExp(r'[-+]')).first;
    final parts = coreVersion.split('.');
    if (parts.isEmpty ||
        parts.length > 3 ||
        parts.any((part) => int.tryParse(part) == null)) {
      throw FormatException('Invalid app version: $version');
    }

    return [
      ...parts.map(int.parse),
      ...List<int>.filled(3 - parts.length, 0),
    ];
  }

  Future<void> _showRequiredUpdateDialog(
    AppVersionResponse update,
    String storeUrl,
  ) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => PopScope(
        canPop: false,
        child: AlertDialog(
          title: const Text('Update Required'),
          content: Text(update.appUpdateMessage),
          actions: [
            TextButton(
              onPressed: () async {
                try {
                  final opened = await launchUrl(
                    Uri.parse(storeUrl),
                    mode: LaunchMode.externalApplication,
                  );
                  if (!opened && dialogContext.mounted) {
                    ScaffoldMessenger.of(dialogContext).showSnackBar(
                      const SnackBar(
                        content: Text('Could not open the app store.'),
                      ),
                    );
                  }
                } catch (error, stackTrace) {
                  debugPrint('Unable to open the app store: $error\n$stackTrace');
                  if (dialogContext.mounted) {
                    ScaffoldMessenger.of(dialogContext).showSnackBar(
                      const SnackBar(
                        content: Text('Could not open the app store.'),
                      ),
                    );
                  }
                }
              },
              child: const Text('Update now'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // This method is rerun every time setState is called, for instance as done
    // by the _incrementCounter method above.
    //
    // The Flutter framework has been optimized to make rerunning build methods
    // fast, so that you can just rebuild anything that needs updating rather
    // than having to individually change instances of widgets.
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeProvider>(
          create: (_) => ThemeProvider(),
        ),
        ChangeNotifierProvider<PageIndexProvider>(
          create: (_) => PageIndexProvider(),
        ),
        ChangeNotifierProvider<AppState>(
          create: (_) => AppState(),
        ),
        ChangeNotifierProvider<LoginStageIndexProvider>(
          create: (_) => LoginStageIndexProvider(),
        ),
        ChangeNotifierProvider<NewsSectionProvider>(
          create: (_) => NewsSectionProvider(),
        ),
      ],
      child: const MaterialApp(
        debugShowCheckedModeBanner: false,
        // showPerformanceOverlay: true,
        home: MainHome(),
      ),
    );
  }
}

class MainHome extends StatefulWidget {
  const MainHome({
    super.key,
  });

  @override
  State<MainHome> createState() => _MainHomeState();
}

class _MainHomeState extends State<MainHome> {
  final GlobalKey<NavigatorState> mainNavigatorKey =
      GlobalKey<NavigatorState>();
  final GlobalKey<NavigatorState> bgNavigatorKey = GlobalKey<NavigatorState>();
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // showPerformanceOverlay: true,
      debugShowCheckedModeBanner: false,
      navigatorKey: mainNavigatorKey,
      initialRoute: '/',
      routes: {
        '/': (context) => const Login(),
        '/onboarding': (context) => const Onboarding(),
        '/home': (context) => Home(
              mainNavigatorKey: mainNavigatorKey,
              bgNavigatorKey: bgNavigatorKey,
            ),
      },
      theme: ThemeData(
        dividerColor: Colors.transparent,
        bottomNavigationBarTheme:
            getBottomNavBarTheme(context.watch<ThemeProvider>().theme_is_light),
        colorScheme:
            getColorScheme(context.read<ThemeProvider>().theme_is_light),
      ),
    );
  }
}

class Home extends StatefulWidget {
  Home({
    super.key,
    required this.mainNavigatorKey,
    required this.bgNavigatorKey,
  });
  final GlobalKey<NavigatorState> mainNavigatorKey;
  final GlobalKey<NavigatorState> bgNavigatorKey;
  final GlobalKey<NavigatorState> pageNavigatorKey =
      GlobalKey<NavigatorState>();
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: App4Drawer(bgNavigatorKey: widget.bgNavigatorKey),
      bottomNavigationBar: FinanceBottomBar(
        bgNavigatorKey: widget.bgNavigatorKey,
        pageNavigatorKey: widget.pageNavigatorKey,
      ),
      appBar: const StatefulAppBar(),
      body: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          dividerColor: Colors.transparent,
          colorScheme:
              getColorScheme(context.watch<ThemeProvider>().theme_is_light),
        ),
        home: Stack(children: [
          OffstgedPage(
            index: 0,
            page: Page1(
              navigatorKey: widget.mainNavigatorKey,
            ),
          ),
          OffstgedPage(
            index: 1,
            page: ChangeNotifierProvider(
              create: (context) => CryptoSectionProvider(),
              child: Page2(
                navigatorKey: widget.mainNavigatorKey,
              ),
            ),
          ),
          OffstgedPage(
            index: 2,
            page: ChangeNotifierProvider(
              create: (context) => StocksSectionProvider(),
              child: Page3(
                navigatorKey: widget.mainNavigatorKey,
              ),
            ),
          ),
          /*OffstgedPage(
            index: 3,
            page: Page4(
              navigatorKey: widget.mainNavigatorKey,
            ),
          ),*/
          OffstgedPage(
            index: 3,
            page: ChangeNotifierProvider(
              create: (context) => WaletServiceProvider(),
              child: Page4(
                navigatorKey: widget.mainNavigatorKey,
              ),
            ),
          ),
          OffstgedPage(
            index: 4,
            page: ChangeNotifierProvider(
              create: (context) => NotificationsProvider(),
              child: Page5(
                navigatorKey: widget.mainNavigatorKey,
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class OffstgedPage extends StatelessWidget {
  final Widget page;
  final int index;
  const OffstgedPage({super.key, required this.page, required this.index});
  @override
  Widget build(BuildContext context) {
    return Offstage(
      offstage:
          context.watch<PageIndexProvider>().finance_app_bg_index != index,
      child: page,
    );
  }
}

class FadeInPageTransitionsBuilder extends PageTransitionsBuilder {
  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    // Check if it's a forward or backward transition
    if (route.settings.name == '/') {
      return child; // No animation for the initial route
    } else {
      const begin = 1.0;
      const end = 1.0;
      var curve = Curves.easeInOut;

      var fadeAnimation = Tween(begin: begin, end: end).animate(
        CurvedAnimation(
          parent: animation,
          curve: curve,
        ),
      );

      return FadeTransition(
        opacity: fadeAnimation,
        child: child,
      );
    }
  }
}

class StatefulAppBar extends StatelessWidget implements PreferredSizeWidget {
  const StatefulAppBar({super.key});
  @override
  Size get preferredSize => AppBar().preferredSize;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      // backgroundColor: getColor(context.watch<PageIndexProvider>().finance_app_bg_index),
      backgroundColor: Colors.transparent,
      title: Text(getRouteName(
          context.watch<PageIndexProvider>().finance_app_bg_index)),
      actions: [
        //IconButton(
        //onPressed: () {
        //context.read<ThemeProvider>().toggle_theme();
        //},
        //icon: const Icon(Icons.color_lens)),
      ],
    );
  }
}
