import 'package:animated_custom_dropdown/custom_dropdown.dart';
import 'package:ehr_application/elements/components/filter_dropdown.dart';
import 'package:ehr_application/elements/components/officedb_tabs.dart';
import 'package:ehr_application/elements/components/quick_appointment.dart';
import 'package:ehr_application/elements/ui_components/checkbox.dart';
import 'package:ehr_application/elements/ui_components/date_picker_button.dart';
import 'package:ehr_application/elements/ui_components/like_button.dart';
import 'package:ehr_application/variables/constants.dart';
// ignore: deprecated_member_use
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
  String? _selectedProvider;
  String? _selectedLocation;

  bool isProviderChecked = true;
  bool isDetailsChecked = true;

  DateTime selectedDate = DateTime.now();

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

  void _syncFilters() {
    officeTabsKey.currentState?.applyFilters(
      provider: (_selectedProvider == null || _selectedProvider == 'All')
          ? null
          : _selectedProvider,
      location: _selectedLocation,
      showProvider: isProviderChecked,
      showDetails: isDetailsChecked,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: MediaQuery.of(context).size.height - AppSize.headerHeight,
      color: Colors.white,
      child: Stack(
        children: [
          Container(
            width: double.infinity,
            height: 48,
            color: AppColor.secondaryColor,
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: OfficeDBTabs(
              key: officeTabsKey,
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 48,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  FilterDropdownButton(
                    label: 'Filter',
                    icon: SvgPicture.asset(
                      'assets/icons/filter-list.svg',
                      colorFilter:
                          const ColorFilter.mode(Colors.black, BlendMode.srcIn),
                      width: 16,
                      height: 16,
                    ),
                    dropdownTitle: 'Filter',
                    dropdownItems: const [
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
                      setState(() {
                        _selectedProvider = provider ?? _selectedProvider;
                        _selectedLocation = location ?? favorite;
                      });
                      _syncFilters();
                    },
                    onClear: () {
                      setState(() {
                        _selectedProvider = null;
                        _selectedLocation = null;
                      });
                      officeTabsKey.currentState?.clearFilters();
                    },
                  ),
                  const SizedBox(width: 16),
                  SizedBox(
                    width: 171,
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: CustomDropdown(
                        hintText: 'Select Provider',
                        listItemPadding: const EdgeInsets.symmetric(
                          vertical: 5,
                          horizontal: 12,
                        ),
                        expandedHeaderPadding: const EdgeInsets.symmetric(
                          vertical: 5,
                          horizontal: 12,
                        ),
                        closedHeaderPadding: const EdgeInsets.symmetric(
                          vertical: 5,
                          horizontal: 12,
                        ),
                        decoration: CustomDropdownDecoration(
                          closedBorderRadius:
                              BorderRadius.circular(widget.borderRadius),
                          expandedBorderRadius:
                              BorderRadius.circular(widget.borderRadius),
                          expandedShadow: const [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 20,
                            ),
                          ],
                          closedFillColor: Colors.grey.shade100,
                          closedBorder: const Border.fromBorderSide(
                            BorderSide(
                              color: AppColor.formFieldColor,
                              width: 1,
                            ),
                          ),
                          expandedBorder: const Border.fromBorderSide(
                            BorderSide(
                              color: AppColor.brandColor,
                              width: 1,
                            ),
                          ),
                          hintStyle: const TextStyle(fontSize: 14),
                          headerStyle: const TextStyle(fontSize: 14),
                          listItemStyle: const TextStyle(fontSize: 14),
                        ),
                        items: providerOptions,
                        onChanged: (value) {
                          setState(() {
                            _selectedProvider = value;
                          });
                          _syncFilters();
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  YourDRSCheckboxWithText(
                    labelText: 'Provider',
                    value: isProviderChecked,
                    onChanged: (value) {
                      setState(() {
                        isProviderChecked = value;
                      });
                      officeTabsKey.currentState?.setDisplayOptions(
                        showProvider: value,
                      );
                    },
                  ),
                  const SizedBox(width: 16),
                  YourDRSCheckboxWithText(
                    labelText: 'Details',
                    value: isDetailsChecked,
                    onChanged: (value) {
                      setState(() {
                        isDetailsChecked = value;
                      });
                      officeTabsKey.currentState?.setDisplayOptions(
                        showDetails: value,
                      );
                    },
                  ),
                  const SizedBox(width: 16),
                  const YourDRSLikeButton(),
                  const SizedBox(width: 16),
                  const QuickAppointment(),
                  const SizedBox(width: 16),
                  DatePickerButton(
                    initialDate: selectedDate,
                    onDateChanged: (newDate) {
                      setState(() {
                        selectedDate = newDate;
                      });
                      officeTabsKey.currentState?.loadAppointments(
                        newDate,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
