import 'package:ehr_application/elements/components/header_nav.dart';
import 'package:ehr_application/elements/ui_components/app_state.dart';
import 'package:ehr_application/elements/ui_components/end_drawer.dart';
import 'package:ehr_application/pages/episode_activity_statement.dart';
import 'package:ehr_application/pages/home.dart';
import 'package:ehr_application/pages/login_page.dart';
import 'package:ehr_application/pages/office_dashboard.dart';
import 'package:ehr_application/pages/provider_dashboard.dart';
import 'package:ehr_application/users/user_preferences.dart';
import 'package:ehr_application/variables/constants.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
//import 'package:web/web.dart' as web;
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:web/web.dart' as web;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();
  runApp(YourDrsMain());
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
    return AppState(
      title: _title,
      updateTitle: _updateTitle,
      child: GetMaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: AppColor.primaryColor,
          useMaterial3: true,
          //fontFamily: 'DMSans'
          fontFamily: 'Plus Jakarta Sans',
          textTheme: GoogleFonts.dmSansTextTheme(Theme.of(context).textTheme),
        ),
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
            page: () => LoginPage(),
          ),
          GetPage(
            name: '/dashboard',
            page: () => const AuthenticatedShell(
              initialPage: ShellPage.home,
            ),
          ),
          GetPage(
            name: '/office-dashboard',
            page: () => const AuthenticatedShell(
              initialPage: ShellPage.office,
            ),
          ),
          GetPage(
            name: '/provider-dashboard',
            page: () => const AuthenticatedShell(
              initialPage: ShellPage.provider,
            ),
          ),
          GetPage(
            name: '/episode_activity_statement',
            page: () => const EpisodeActivityStatement(),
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
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: RememberUserPrefs.readUserInfo(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.data == null) {
          return LoginPage();
        }

        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (Get.currentRoute == '/') {
            Get.offNamed('/dashboard');
          }
        });

        return const Scaffold(
          body: SizedBox.shrink(),
        );
      },
    );
  }
}

class AuthenticatedShell extends StatelessWidget {
  final ShellPage initialPage;

  const AuthenticatedShell({
    super.key,
    required this.initialPage,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: RememberUserPrefs.readUserInfo(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.data == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Get.offAllNamed('/');
          });

          return const Scaffold(
            body: SizedBox.shrink(),
          );
        }

        // IMPORTANT:
        // The actual Scaffold + Header lives here.
        return YourDrsScaffold(
          initialPage: initialPage,
        );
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

  late Widget currentBody;
  late ShellPage currentPage;

  @override
  void initState() {
    super.initState();

    currentPage = widget.initialPage;
    currentBody = _bodyForPage(currentPage);
  }

  Widget _bodyForPage(ShellPage page) {
    switch (page) {
      case ShellPage.office:
        return const OfficeDashboard();

      case ShellPage.provider:
        return const ProviderDashboard();

      case ShellPage.home:
        return const YourDrsHome();
    }
  }

  void updateBody(Widget newBody) {
    String path = '/dashboard';
    ShellPage page = ShellPage.home;

    if (newBody is ProviderDashboard) {
      path = '/provider-dashboard';
      page = ShellPage.provider;
    } else if (newBody is OfficeDashboard) {
      path = '/office-dashboard';
      page = ShellPage.office;
    }

    setState(() {
      currentPage = page;
      currentBody = newBody;
    });

    web.window.history.pushState(
      null,
      '',
      path,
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
        child: currentBody,
      ),
      endDrawer: const EndDrawer(),
    );
  }
}
