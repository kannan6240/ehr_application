import 'package:ehr_application/elements/components/patient_card.dart';
import 'package:ehr_application/variables/constants.dart';
import 'package:figma_squircle_updated/figma_squircle.dart';
import 'package:flutter/material.dart';
import 'package:tab_container/tab_container.dart';

class OfficeDBTabs extends StatefulWidget {
  const OfficeDBTabs({super.key});

  @override
  State<OfficeDBTabs> createState() => _OfficeDBTabsState();
}

class _OfficeDBTabsState extends State<OfficeDBTabs>
    with SingleTickerProviderStateMixin {
  late final TabController _controller;
  late TextTheme textTheme;

  @override
  void initState() {
    super.initState();
    _controller = TabController(vsync: this, length: 3);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TabContainer(
      tabBorderRadius: BorderRadius.circular(20),
      borderRadius: BorderRadius.circular(0),
      tabEdge: TabEdge.top,
      tabExtent: 40,
      tabsStart: .81,
      tabsEnd: .981,
      curve: Curves.easeInOutQuart,
      transitionBuilder: (child, animation) {
        animation = CurvedAnimation(curve: Curves.easeIn, parent: animation);
        return SlideTransition(
          position: Tween(
            begin: const Offset(-0.2, 0.0),
            end: const Offset(0.0, 0.0),
          ).animate(animation),
          child: FadeTransition(
            opacity: animation,
            child: child,
          ),
        );
      },
      colors: const <Color>[
        Colors.white,
        Colors.white,
      ],
      selectedTextStyle: TextStyle(fontSize: 15.0),
      unselectedTextStyle: TextStyle(fontSize: 13.0),
      tabs: [
        MouseRegion(
            cursor: SystemMouseCursors.click,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text('Appointment'),
            )),
        MouseRegion(
            cursor: SystemMouseCursors.click,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text('Schedule'),
            ))
      ],
      children: [
        Container(
          margin: const EdgeInsets.symmetric(vertical: 24, horizontal: 24),
          child: ListView(
            // This next line does the trick.
            scrollDirection: Axis.horizontal,
            children: <Widget>[
              Container(
                //dropzone
                decoration: BoxDecoration(
                  borderRadius: SmoothBorderRadius.all(
                      SmoothRadius(cornerRadius: 16, cornerSmoothing: .6)),
                  color: AppColor.dropZoneColor,
                ),
                width: 300,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8),
                  child: Column(
                    //mainAxisSize: MainAxisSize.min,
                    children: [
                      PatientCard(), //draggable patient card
                    ],
                  ),
                ),
              ),
              SizedBox(
                width: 20,
              ),
              Container(
                //dropzone
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: AppColor.dropZoneColor,
                ),
                width: 300,
              ),
              SizedBox(
                width: 20,
              ),
              Container(
                //dropzone
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: AppColor.dropZoneColor,
                ),
                width: 300,
              ),
              SizedBox(
                width: 20,
              ),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: AppColor.dropZoneColor,
                ),
                width: 300,
              ),
              SizedBox(
                width: 20,
              ),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: AppColor.dropZoneColor,
                ),
                width: 300,
              ),
            ],
          ),
        ),
        Text('Child 2'),
      ],
    );
  }
}
