import 'package:ehr_application/elements/header_nav.dart';
import 'package:ehr_application/elements/home_dashboard.dart';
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
        appBar: YoudrsHeader(
            scaffoldKey: scaffoldKey), // Passing the scaffoldKey here
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //YourDrsHome(),
            Row(
              children: [
                HomeDashboard(),
                Container(
                  width: MediaQuery.of(context).size.width * .2,
                  height:
                      MediaQuery.of(context).size.height - AppSize.headerHeight,
                  color: AppColor.secondaryColor,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DefaultTabController(
                        length: 3,
                        child: TabBar(tabs: [
                          Tab(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.task_alt_rounded,
                                  size: 16,
                                ),
                                SizedBox(
                                  width: 4,
                                ),
                                Text('Tasks'),
                              ],
                            ),
                          ),
                          Tab(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.alarm_add_rounded,
                                  size: 16,
                                ),
                                SizedBox(
                                  width: 4,
                                ),
                                Text('Reminders'),
                              ],
                            ),
                          ),
                        ]),
                      )
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        endDrawer: Drawer(
          width: MediaQuery.of(context).size.width * .2,
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  "Notifications",
                  style: TextStyle(
                    fontSize: 20,
                  ),
                ),
                Divider(
                  indent: 10,
                  thickness: 1,
                )
              ],
            ),
          ),
        ),
      ),
      //YoudrsHome(),
    );
  }
}
