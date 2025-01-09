import 'package:ehr_application/elements/components/header_nav.dart';
import 'package:ehr_application/elements/ui_components/end_drawer.dart';
import 'package:ehr_application/pages/home.dart';
import 'package:ehr_application/pages/office_dashboard.dart';
import 'package:ehr_application/pages/provider_dashboard.dart';
import 'package:ehr_application/variables/colors.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(YourDrsMain());
}

class YourDrsMain extends StatelessWidget {
  YourDrsMain({super.key});

  // GlobalKey for ScaffoldState
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: AppColor.primaryColor,
        useMaterial3: true,
        fontFamily: 'Inter',
      ),
      home: Scaffold(
        key: scaffoldKey,
        appBar: YourDrsHeader(
          scaffoldKey: scaffoldKey,
        ), // Passing the scaffoldKey here
        body: YourDrsHome(), // home.dart
        endDrawer: EndDrawer()
      ),
      // Defines Routes
      routes: {
        '/office_dashboard': (context) => OfficeDashboard(),
        '/provider_dashboard': (context) => ProviderDashboard(),
      },
    );
  }
}
