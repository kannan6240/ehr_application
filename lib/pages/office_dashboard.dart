import 'package:animated_custom_dropdown/custom_dropdown.dart';
import 'package:ehr_application/elements/components/filter_dropdown.dart';
import 'package:ehr_application/elements/components/officedb_tabs.dart';
import 'package:ehr_application/elements/components/quick_appointment.dart';
import 'package:ehr_application/elements/ui_components/checkbox.dart';
import 'package:ehr_application/elements/ui_components/date_picker_button.dart';
import 'package:ehr_application/elements/ui_components/like_button.dart';
import 'package:ehr_application/variables/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class OfficeDashboard extends StatefulWidget {
  final TabController? controller;

  final double borderRadius;
  const OfficeDashboard({super.key, this.controller, this.borderRadius = 12});

  @override
  State<OfficeDashboard> createState() => _OfficeDashboardState();
}

class _OfficeDashboardState extends State<OfficeDashboard> {
  final GlobalKey<OfficeDBTabsState> officeTabsKey =
    GlobalKey<OfficeDBTabsState>();
  // ignore: unused_field
  String? _selectedProvider;
  final bool _isHovered = false;

  bool isProviderChecked = false;
  bool isDetailsChecked = false;

  bool isFavorite = false;
  DateTime selectedDate = DateTime.now();

  // ignore: unused_element
  void _toggleFavorite() {
    setState(() {
      isFavorite = !isFavorite;
    });
  }

  final List<String> providerOptions = [
    'All',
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
                padding: const EdgeInsets.only(top: 8), //Padding for the top of the Tab Bars
                child: SizedBox(
                  width: MediaQuery.of(context).size.width,
                  height: MediaQuery.of(context).size.height - AppSize.headerHeight - 8, //Negative Padding to eliminate the overflow.
                  child: OfficeDBTabs(
                    key: officeTabsKey,
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    FilterDropdownButton(
                      label: 'Filter',
                      icon: SvgPicture.asset(
                        'assets/icons/filter-list.svg',
                        colorFilter: ColorFilter.mode(Colors.black, BlendMode.srcIn),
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
                      onApply: (
                        provider,
                        location,
                        favorite,
                      ) {
                        debugPrint('Provider: $provider');
                        debugPrint('Location: $location');
                        debugPrint('Favorite: $favorite');
                      },
                      onClear: () {
                        debugPrint('Filter cleared');
                      },
                    ),
                    SizedBox(
                      width: 16,
                    ),
                    SizedBox(
                      width: 171,
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: CustomDropdown(
                          hintText: 'Select Provider',
                          listItemPadding: EdgeInsets.symmetric(vertical: 5, horizontal: 12),
                          expandedHeaderPadding: EdgeInsets.symmetric(vertical: 5, horizontal: 12),
                          closedHeaderPadding: EdgeInsets.symmetric(vertical: 5, horizontal: 12),
                          decoration: CustomDropdownDecoration(
                            closedBorderRadius: BorderRadius.circular(widget.borderRadius),
                            expandedBorderRadius: BorderRadius.circular(widget.borderRadius),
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
                    YourDRSCheckboxWithText(labelText: 'Provider'),
                    SizedBox(
                      width: 16,
                    ),
                    YourDRSCheckboxWithText(labelText: 'Details'),
                    SizedBox(
                      width: 16,
                    ),
                    YourDRSLikeButton(),
                    SizedBox(
                      width: 16,
                    ),
                    QuickAppointment(),
                    SizedBox(
                      width: 16,
                    ),
                    DatePickerButton(
                      initialDate: DateTime.now(),
                      onDateChanged: (newDate) {
                        debugPrint(
                          "Selected Date: $newDate",
                        );

                        officeTabsKey.currentState?.loadAppointments(
                          newDate,
                        );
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
