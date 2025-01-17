import 'package:animated_custom_dropdown/custom_dropdown.dart';
import 'package:ehr_application/elements/components/quick_appointment.dart';
import 'package:ehr_application/elements/ui_components/date_picker_button.dart';
import 'package:ehr_application/variables/colors.dart';
import 'package:flutter/material.dart';
import 'package:tab_container/tab_container.dart';

class OfficeDashboard extends StatefulWidget {
  final TabController? controller;
  const OfficeDashboard({super.key, this.controller});

  @override
  State<OfficeDashboard> createState() => _OfficeDashboardState();
}

class _OfficeDashboardState extends State<OfficeDashboard> {
  // ignore: unused_field
  String? _selectedProvider;

  bool isProviderChecked = false;
  bool isDetailsChecked = false;

  bool isFavorite = false;

  void _toggleFavorite() {
    setState(() {
      isFavorite = !isFavorite;
    });
  }

  final List<String> providerOptions = [
    'Abhishek Kumar',
    'Anson Moise',
    'Thomas Scilaris',
    'Hossam Mohammed',
    'Jason Baynes',
    'Kirill Ilalov',
    'Vipul Patel',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      height: MediaQuery.of(context).size.height - AppSize.headerHeight,
      color: Colors.white,
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                width: MediaQuery.of(context).size.width,
                height: 50,
                color: AppColor.uiLightGrey,
              ),
              SizedBox(
                width: MediaQuery.of(context).size.width,
                height:
                    MediaQuery.of(context).size.height - AppSize.headerHeight,
                child: OfficeDBTabs(),
              ),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 24,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    SizedBox(
                        width: 200,
                        height: 36,
                        child: CustomDropdown(closedHeaderPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                          items: providerOptions,
                          onChanged: (value) {
                            setState(
                              () {
                                _selectedProvider = value;
                              },
                            );
                          },
                        )),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          isProviderChecked = !isProviderChecked;
                        });
                      },
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: Row(
                          children: [
                            Transform.scale(
                              scale: .81,
                              child: Checkbox(
                                value: isProviderChecked,
                                onChanged: (bool? value) {
                                  setState(() {
                                    isProviderChecked = value!;
                                  });
                                },
                              ),
                            ),
                            const Text('Provider'),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 16,
                    ),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          isDetailsChecked = !isDetailsChecked;
                        });
                      },
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: Row(
                          children: [
                            Transform.scale(
                              scale: .81,
                              child: Checkbox(
                                value: isDetailsChecked,
                                onChanged: (bool? value) {
                                  setState(() {
                                    isDetailsChecked = value!;
                                  });
                                },
                              ),
                            ),
                            const Text('Details'),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 16,
                    ),
                    IconButton(
                      icon: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: isFavorite ? Colors.red : Colors.grey,
                      ),
                      onPressed: _toggleFavorite,
                    ),
                    SizedBox(
                      width: 16,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: QuickAppointment(),
                    ),
                    SizedBox(
                      width: 16,
                    ),
                    DatePickerButton(
                      initialDate: DateTime.now(),
                      onDateChanged: (newDate) {
                        //print("Selected date: $newDate");
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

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
      tabsStart: .81,
      tabsEnd: .981,
      curve: Curves.easeInOutQuart,
      transitionBuilder: (child, animation) {
        animation = CurvedAnimation(curve: Curves.easeIn, parent: animation);
        return SlideTransition(
          position: Tween(
            begin: const Offset(0.2, 0.0),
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
      tabs: [Text('Appointment'), Text('Schedule')],
      children: [
        Container(
          child: Text('Child 1'),
        ),
        Container(
          child: Text('Child 2'),
        ),
      ],
    );
  }
}
