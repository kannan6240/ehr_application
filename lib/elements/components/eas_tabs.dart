import 'package:ehr_application/elements/dashboards/eas_body.dart';
import 'package:figma_squircle_updated/figma_squircle.dart';
import 'package:flutter/material.dart';
import 'package:tab_container/tab_container.dart';

class EasTabs extends StatefulWidget {
  const EasTabs({super.key});

  @override
  State<EasTabs> createState() => _EasTabsState();
}

class _EasTabsState extends State<EasTabs> {
  Map<String, dynamic>? appointment;
  @override
  Widget build(BuildContext context) {
    return Container(
      height: double.infinity,
      width:double.infinity,
      color: const Color.fromRGBO(27, 63, 105, 1),
      padding: EdgeInsets.only(top:10),
      child: TabContainer(
        tabBorderRadius: SmoothBorderRadius(cornerRadius: 30, cornerSmoothing: .9),
        borderRadius: BorderRadius.all(Radius.zero),
        tabEdge: TabEdge.top,
        tabExtent: 50,
        tabsStart: .60,
        tabsEnd: .97,
        tabMaxLength: 160,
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
          Color.fromRGBO(245, 245, 245, 1),
          Colors.white,
          Colors.white,
          Colors.white,
        ],
        selectedTextStyle: TextStyle(fontSize: 14.0, color: Colors.black,fontWeight: FontWeight.w500),
        unselectedTextStyle: TextStyle(fontSize: 13.0, color: Colors.white70),
        tabs: [
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text('Case Details'),
            ),
          ),
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text('Demographics'),
            ),
          ),
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text('Surgery'),
            ),
          ),
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text('Documents'),
            ),
          ),
        ],
        children: [
          EASbody(appointment: appointment),
          Text('Demographics'),
          Text('Surgery'),
          Text('Documents'),
        ],
      ),
    );
  }
}
