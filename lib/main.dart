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
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:web/web.dart' as web;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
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
        getPages: [
          GetPage(
            name: '/episode_activity_statement',
            page: () => const EpisodeActivityStatement(),
          ),
        ],
        home: Builder(
          builder: (context) {
            final path = Uri.base.path;

            if (path == '/episode_activity_statement') {
              return const EpisodeActivityStatement();
            }

            return FutureBuilder(
              future: RememberUserPrefs.readUserInfo(),
              builder: (context, dataSnapShot) {
                if (dataSnapShot.data == null) {
                  return LoginPage();
                }

                return const YourDrsScaffold();
              },
            );
          },
        ),
        routes: {
          '/dashboard': (context) => YourDrsScaffold(),
          '/office-dashboard': (context) => OfficeDashboard(),
          '/provider-dashboard': (context) => ProviderDashboard(),
          '/episode_activity_statement': (context) => EpisodeActivityStatement(),
        },
      ),
    );
  }
}

class YourDrsScaffold extends StatefulWidget {
  const YourDrsScaffold({super.key});

  @override
  State<YourDrsScaffold> createState() => _YourDrsScaffoldState();
}

class _YourDrsScaffoldState extends State<YourDrsScaffold> {
  // GlobalKey for ScaffoldState
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  // Current page widget
  Widget currentBody = YourDrsHome(); // Default page

  // Method to update the body
  // Method to update the body and URL
  void updateBody(Widget newBody) {
    setState(() {
      currentBody = newBody;
    });

    // Update the URL based on the new body
    if (newBody is OfficeDashboard) {
      web.window.history.pushState(null, 'Office Dashboard', '/office-dashboard');
    } else if (newBody is ProviderDashboard) {
      web.window.history.pushState(null, 'Provider Dashboard', '/provider-dashboard');
    } else if (newBody is EpisodeActivityStatement) {
      web.window.history.pushState(null, 'Episode Activity Statement', '/episode_activity_statement');
    } else {
      web.window.history.pushState(null, 'Home', '/');
    }
  }

  //CurrentUser rememberCurrentUser = Get.put(CurrentUser());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,
      appBar: YourDrsHeader(
        mainIndex: 0,
        subIndex: 0,
        scaffoldKey: scaffoldKey,
        onNavigate: updateBody, // Pass the new body and URL
      ),
      body: currentBody,
      endDrawer: EndDrawer(),
    );
  }
}
