import 'package:ehr_application/elements/dashboards/home_dashboard.dart';
import 'package:ehr_application/variables/constants.dart';
import 'package:flutter/material.dart';


class YourDrsHome extends StatelessWidget {
  const YourDrsHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            HomeDashboard(),
            Container(
              width: AppSize.sidebarWidth(context),
              height: AppSize.bodyHeightMinusHeader(context),
              color: AppColor.secondaryColor,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DefaultTabController(
                    length: 2,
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
    ); //YoudrsHeader();
  }
}
