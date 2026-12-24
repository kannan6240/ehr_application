import 'package:ehr_application/elements/components/header_nav.dart';
import 'package:ehr_application/elements/ui_components/app_loading.dart';
import 'package:ehr_application/elements/ui_components/app_state.dart';
import 'package:ehr_application/elements/ui_components/end_drawer.dart';
import 'package:ehr_application/pages/episode_activity_statement.dart';
import 'package:ehr_application/pages/home.dart';
import 'package:ehr_application/pages/login_page.dart';
import 'package:ehr_application/pages/office_dashboard.dart';
import 'package:ehr_application/pages/provider_dashboard.dart';
import 'package:ehr_application/pages/virtual_office.dart';
import 'package:ehr_application/users/user_model.dart';
import 'package:ehr_application/users/user_preferences.dart';
import 'package:ehr_application/variables/constants.dart';
import 'package:flutter/gestures.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:get/get.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();
  runApp(const YourDrsMain());
}

class YourDrsMain extends StatefulWidget {
  const YourDrsMain({super.key});

  @override
  State<YourDrsMain> createState() => _YourDrsMainState();
}

class _YourDrsMainState extends State<YourDrsMain> {
  String _title = '';

  void _updateTitle(String newTitle) {
    setState(() {
      _title = newTitle;
    });
  }

  @override
  Widget build(BuildContext context) {
    final baseTheme = ThemeData(
      colorSchemeSeed: AppColor.primaryColor,
      useMaterial3: true,
      fontFamily: 'DMSans',
    );

    return AppState(
      title: _title,
      updateTitle: _updateTitle,
      child: GetMaterialApp(
        debugShowCheckedModeBanner: false,
        theme: baseTheme,
        defaultTransition: Transition.noTransition,
        transitionDuration: Duration.zero,
        initialRoute: '/',
        scrollBehavior: const MaterialScrollBehavior().copyWith(
          dragDevices: {
            PointerDeviceKind.touch,
            PointerDeviceKind.mouse,
            PointerDeviceKind.trackpad,
          },
        ),
        getPages: [
          GetPage(
            name: '/',
            page: () => const AuthGate(),
          ),
          GetPage(
            name: '/login',
            page: () => const LoginPage(),
          ),
          GetPage(
            name: '/dashboard',
            page: () => const AuthenticatedPage(
              child: YourDrsScaffold(initialPage: ShellPage.home),
            ),
          ),
          GetPage(
            name: '/office-dashboard',
            page: () => const AuthenticatedPage(
              child: YourDrsScaffold(initialPage: ShellPage.office),
            ),
          ),
          GetPage(
            name: '/provider-dashboard',
            page: () => const AuthenticatedPage(
              child: YourDrsScaffold(initialPage: ShellPage.provider),
            ),
          ),
          GetPage(
            name: '/virtual-office',
            page: () => const AuthenticatedPage(
              child: YourDrsScaffold(initialPage: ShellPage.virtualOffice),
            ),
          ),
          GetPage(
            name: '/episode_activity_statement',
            page: () => const AuthenticatedPage(
              child: EpisodeActivityStatement(),
            ),
          ),
        ],
        unknownRoute: GetPage(
          name: '/not-found',
          page: () => const AuthGate(),
        ),
      ),
    );
  }
}

enum ShellPage {
  home,
  office,
  provider,
  virtualOffice,
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final Future<User?> _userFuture;
  bool _hasRedirected = false;

  @override
  void initState() {
    super.initState();
    _userFuture = RememberUserPrefs.readUserInfo();
  }

  void _redirectOnce(String route) {
    if (_hasRedirected) return;
    _hasRedirected = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Get.offAllNamed(route);
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<User?>(
      future: _userFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: AppLoading(),
          );
        }

        if (snapshot.hasError || snapshot.data == null) {
          _redirectOnce('/login');
        } else {
          _redirectOnce('/dashboard');
        }

        return const Scaffold(
          body: SizedBox.shrink(),
        );
      },
    );
  }
}

class AuthenticatedPage extends StatefulWidget {
  final Widget child;

  const AuthenticatedPage({
    super.key,
    required this.child,
  });

  @override
  State<AuthenticatedPage> createState() => _AuthenticatedPageState();
}

class _AuthenticatedPageState extends State<AuthenticatedPage> {
  Future<User?>? _userFuture;
  bool _hasRedirected = false;

  @override
  void initState() {
    super.initState();
    if (RememberUserPrefs.cachedUser == null) {
      _userFuture = RememberUserPrefs.readUserInfo();
    }
  }

  void _redirectToLoginOnce() {
    if (_hasRedirected) return;
    _hasRedirected = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Get.offAllNamed('/login');
    });
  }

  @override
  Widget build(BuildContext context) {
    if (RememberUserPrefs.cachedUser != null) {
      return widget.child;
    }

    return FutureBuilder<User?>(
      future: _userFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: AppLoading(),
          );
        }

        if (snapshot.hasError || snapshot.data == null) {
          _redirectToLoginOnce();
          return const Scaffold(
            body: SizedBox.shrink(),
          );
        }

        return widget.child;
      },
    );
  }
}

class YourDrsScaffold extends StatefulWidget {
  final ShellPage initialPage;

  const YourDrsScaffold({
    super.key,
    this.initialPage = ShellPage.home,
  });

  @override
  State<YourDrsScaffold> createState() => _YourDrsScaffoldState();
}

class _YourDrsScaffoldState extends State<YourDrsScaffold> {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  late ShellPage currentPage;

  @override
  void initState() {
    super.initState();
    currentPage = widget.initialPage;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncHeaderTitle(currentPage);
    });
  }

  @override
  void didUpdateWidget(covariant YourDrsScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialPage != widget.initialPage) {
      currentPage = widget.initialPage;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _syncHeaderTitle(currentPage);
      });
    }
  }

  void _syncHeaderTitle(ShellPage page) {
    final appState = AppState.of(context);
    if (appState == null) return;

    final expectedTitle = switch (page) {
      ShellPage.office => 'Office Dashboard',
      ShellPage.provider => 'Provider Dashboard',
      ShellPage.virtualOffice => 'Virtual Office',
      ShellPage.home => '',
    };

    if (appState.title != expectedTitle) {
      appState.updateTitle(expectedTitle);
    }
  }

  Widget _bodyForPage(ShellPage page) {
    switch (page) {
      case ShellPage.office:
        return const OfficeDashboard();
      case ShellPage.provider:
        return const ProviderDashboard();
      case ShellPage.virtualOffice:
        return const VirtualOffice();
      case ShellPage.home:
        return const YourDrsHome();
    }
  }

  void updateBody(Widget newBody) {
    String path = '/dashboard';
    String title = '';
    ShellPage nextPage = ShellPage.home;

    if (newBody is ProviderDashboard) {
      path = '/provider-dashboard';
      title = 'Provider Dashboard';
      nextPage = ShellPage.provider;
    } else if (newBody is OfficeDashboard) {
      path = '/office-dashboard';
      title = 'Office Dashboard';
      nextPage = ShellPage.office;
    } else if (newBody is VirtualOffice) {
      path = '/virtual-office';
      title = 'Virtual Office';
      nextPage = ShellPage.virtualOffice;
    }

    AppState.of(context)?.updateTitle(title);

    if (currentPage != nextPage) {
      setState(() {
        currentPage = nextPage;
      });
    }

    SystemNavigator.routeInformationUpdated(
      uri: Uri.parse(path),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,
      appBar: YourDrsHeader(
        mainIndex: 0,
        subIndex: 0,
        scaffoldKey: scaffoldKey,
        onNavigate: updateBody,
      ),
      body: Material(
        color: Colors.transparent,
        child: KeyedSubtree(
          key: ValueKey<ShellPage>(currentPage),
          child: _bodyForPage(currentPage),
        ),
      ),
      endDrawer: const EndDrawer(),
    );
  }
}