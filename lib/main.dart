import 'package:ehr_application/pages/home.dart';
import 'package:ehr_application/variables/colors.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(YourDrsMain());
}

class YourDrsMain extends StatelessWidget {
  const YourDrsMain({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Inter',
      ),
      home: Scaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            YourDrsHome(),
            Row(
              children: [
                Container(
                  width: MediaQuery.of(context).size.width * .8,
                  height:
                      MediaQuery.of(context).size.height - AppSize.headerHeight,
                  color: Colors.white,
                ),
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
                        child: TabBar(
                          tabs: [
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
      ), //YoudrsHome(),
    );
  }
}
