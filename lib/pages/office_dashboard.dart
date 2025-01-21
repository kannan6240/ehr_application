import 'package:animated_custom_dropdown/custom_dropdown.dart';
import 'package:ehr_application/elements/components/filter_dropdown.dart';
import 'package:ehr_application/elements/components/quick_appointment.dart';
import 'package:ehr_application/elements/ui_components/appointment_info_chip.dart';
import 'package:ehr_application/elements/ui_components/date_picker_button.dart';
import 'package:ehr_application/variables/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:tab_container/tab_container.dart';

class OfficeDashboard extends StatefulWidget {
  final TabController? controller;

  final dynamic borderRadius;
  const OfficeDashboard({super.key, this.controller, this.borderRadius = 12});

  @override
  State<OfficeDashboard> createState() => _OfficeDashboardState();
}

class _OfficeDashboardState extends State<OfficeDashboard> {
  // ignore: unused_field
  String? _selectedProvider;
  final bool _isHovered = false;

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
                height: 48,
                color: AppColor.secondaryColor,
              ),
              Padding(
                padding: const EdgeInsets.only(
                    top: 8), //Padding for the top of the Tab Bars
                child: SizedBox(
                  width: MediaQuery.of(context).size.width,
                  height: MediaQuery.of(context).size.height -
                      AppSize.headerHeight -
                      8, //Negative Padding to eliminate the overflow.
                  child: OfficeDBTabs(),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 24,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    FilterDropdownButton(
                        label: 'Filter',
                        icon: SvgPicture.asset(
                          'assets/icons/filter-list.svg',
                          colorFilter:
                              ColorFilter.mode(Colors.black, BlendMode.srcIn),
                          width: 16,
                          height: 16,
                        ),
                        dropdownTitle: 'Filter',
                        dropdownItems: [
                          'HEASC @ 54 Dean',
                          'Bronx Cabatu',
                          'West New York',
                          'Staten Island',
                          'HEMA Astoria',
                        ],
                        onItemSelected: (selectedValue) {
                          debugPrint('Selected location: $selectedValue');
                        },
                        onApply: (widget) {
                          Navigator.pop(context);
                        }),
                    SizedBox(
                      width: 16,
                    ),
                    SizedBox(
                      width: 171,
                      height: 48,
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: CustomDropdown(
                          hintText: 'Select Provider',
                          listItemPadding:
                              EdgeInsets.symmetric(vertical: 5, horizontal: 12),
                          expandedHeaderPadding:
                              EdgeInsets.symmetric(vertical: 5, horizontal: 12),
                          closedHeaderPadding:
                              EdgeInsets.symmetric(vertical: 5, horizontal: 12),
                          decoration: CustomDropdownDecoration(
                            closedBorderRadius:
                                BorderRadius.circular(widget.borderRadius),
                            expandedBorderRadius:
                                BorderRadius.circular(widget.borderRadius),
                            expandedShadow: [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 20,
                              ),
                            ],
                            closedFillColor: _isHovered
                                ? Colors.grey.shade200 // Hover color
                                : Colors.grey.shade100,
                            closedBorder: Border.fromBorderSide(
                              BorderSide(
                                color: AppColor.formFieldColor,
                                width: 1,
                              ),
                            ),
                            expandedBorder: Border.fromBorderSide(
                              BorderSide(
                                color: Colors.blue,
                                width: 1,
                              ),
                            ),
                            hintStyle: TextStyle(fontSize: 14),
                            headerStyle: TextStyle(fontSize: 14),
                            listItemStyle: TextStyle(fontSize: 14),
                          ),
                          items: providerOptions,
                          onChanged: (value) {
                            setState(
                              () {
                                _selectedProvider = value;
                              },
                            );
                          },
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 16,
                    ),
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
                            Checkbox(
                              fillColor: WidgetStateProperty.resolveWith(
                                (states) {
                                  return states.contains(WidgetState.selected)
                                      ? AppColor.primaryColor
                                      : Colors.white;
                                },
                              ),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6)),
                              side: BorderSide(
                                  color: AppColor.tertiaryColor,
                                  width: 2,
                                  style: BorderStyle.solid),
                              value: isProviderChecked,
                              onChanged: (bool? value) {
                                setState(() {
                                  isProviderChecked = value!;
                                });
                              },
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
                            Checkbox(
                              fillColor: WidgetStateProperty.resolveWith(
                                (states) {
                                  return states.contains(WidgetState.selected)
                                      ? AppColor.primaryColor
                                      : Colors.white;
                                },
                              ),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6)),
                              side: BorderSide(
                                  color: AppColor.tertiaryColor,
                                  width: 2,
                                  style: BorderStyle.solid),
                              value: isDetailsChecked,
                              onChanged: (bool? value) {
                                setState(() {
                                  isDetailsChecked = value!;
                                });
                              },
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
                        isFavorite
                            ? IconsaxPlusBold.heart
                            : IconsaxPlusLinear.heart,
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
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: AppColor.dropZoneColor,
                ),
                width: 300,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8),
                  child: Column(
                    //mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8)),
                        //height: 142,
                        child: Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      //FUP Chip
                                      AppointmentInfoChip(
                                        variant: 'TEL',
                                      ),
                                      // 3 Dots Menu
                                      IconButton(
                                        iconSize: 20,
                                        constraints: BoxConstraints(
                                          maxHeight: 36,
                                          maxWidth: 36,
                                        ),
                                        onPressed: () {},
                                        icon: Icon(Icons.more_vert),
                                      ),
                                    ],
                                  ),
                                  //Patient Name
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          'Mattson Kenneth',
                                          style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600),
                                        ),
                                      ),
                                    ],
                                  ),

                                  // Provider Name and Appointment Time
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Jason Baynes',
                                        style: TextStyle(
                                          fontSize: 12,
                                        ),
                                      ),
                                      Text(
                                        '8:13 AM',
                                        style: TextStyle(fontSize: 12),
                                      )
                                    ],
                                  ),
                                  SizedBox(
                                    height: 12,
                                  ),
                                ],
                              ),
                            ),
                            Divider(
                              color: AppColor.uiLightGrey,
                              thickness: 1,
                              height: 1,
                            ),
                            //Card Action Buttons
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: IconButton(
                                    style: ButtonStyle(
                                      shape: WidgetStatePropertyAll(
                                        RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.all(Radius.zero),
                                        ),
                                      ),
                                    ),
                                    iconSize: 20,
                                    onPressed: () {},
                                    highlightColor: AppColor.primaryColor,
                                    splashColor: Colors.white,
                                    icon: Icon(IconsaxPlusLinear.sms_tracking),
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 40,
                                  color: AppColor.uiLightGrey,
                                ),
                                Expanded(
                                  child: IconButton(
                                    style: ButtonStyle(
                                      //fixedSize: WidgetStatePropertyAll(Size(64, 40)),
                                      shape: WidgetStatePropertyAll(
                                        RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.all(Radius.zero),
                                        ),
                                      ),
                                    ),
                                    iconSize: 20,
                                    onPressed: () {},
                                    icon: Icon(IconsaxPlusLinear.global),
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 40,
                                  color: AppColor.uiLightGrey,
                                ),
                                Expanded(
                                  child: IconButton(
                                    style: ButtonStyle(
                                      fixedSize:
                                          WidgetStatePropertyAll(Size(64, 40)),
                                      shape: WidgetStatePropertyAll(
                                        RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.all(Radius.zero),
                                        ),
                                      ),
                                    ),
                                    iconSize: 20,
                                    onPressed: () {},
                                    icon: Icon(IconsaxPlusLinear.info_circle),
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 40,
                                  color: AppColor.uiLightGrey,
                                ),
                                Expanded(
                                  child: IconButton(
                                    style: ButtonStyle(
                                      fixedSize:
                                          WidgetStatePropertyAll(Size(67, 40)),
                                      shape: WidgetStatePropertyAll(
                                        RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.all(Radius.zero),
                                        ),
                                      ),
                                    ),
                                    iconSize: 20,
                                    onPressed: () {},
                                    icon: Icon(IconsaxPlusLinear.arrow_right),
                                  ),
                                ),
                              ],
                            )
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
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
