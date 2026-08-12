import 'dart:convert';

import 'package:ehr_application/api_connection/api_connection.dart';
import 'package:ehr_application/elements/ui_components/app_loading.dart';
import 'package:ehr_application/elements/ui_components/date_picker_button.dart';
import 'package:ehr_application/elements/components/quick_appointment.dart';
import 'package:ehr_application/elements/ui_components/section_divider.dart';
import 'package:ehr_application/users/current_user.dart';
import 'package:figma_squircle_updated/figma_squircle.dart';
import 'package:flutter/material.dart';
import 'package:ehr_application/variables/constants.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'dart:async';

class HomeDashboard extends StatefulWidget {
  const HomeDashboard({super.key});

  @override
  State<HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<HomeDashboard> {
  final CurrentUser _currentUser = Get.put(CurrentUser());

  final ScrollController _scrollController1 = ScrollController();

  final ScrollController _scrollController2 = ScrollController();

  final ScrollController _scrollController3 = ScrollController();

  List<dynamic> _appointments = [];

  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    fetchAppointments();
  }

  Future<void> fetchAppointments({String? date}) async {
    setState(() {});

    try {
      final response = await http.get(Uri.parse(API.patientAppointment));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success']) {
          setState(() {
            _appointments = data['appointments'].where((appointment) {
              return date == null || appointment['appointment_date'] == date;
            }).toList();
          });
        } else {
          _showError(data['message']);
        }
      } else {
        _showError('Failed to load data');
      }
    } catch (e) {
      _showError(e.toString());
    } finally {
      setState(() {});
    }
  }

  Map<String, int> getProviderAppointmentsCount() {
    final Map<String, int> providerCount = {};
    for (var appointment in _appointments) {
      final providerName = appointment['provider_name'] ?? 'Unknown Provider';
      providerCount[providerName] = (providerCount[providerName] ?? 0) + 1;
    }
    return providerCount;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dashboardWidth = MediaQuery.of(context).size.width * .8;
    final providerAppointments = getProviderAppointmentsCount();

    // Initialize timezones
    tz.initializeTimeZones();

    return FutureBuilder(
      future: _currentUser.getUserInfo(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          // Show a loading indicator while waiting for the data
          return AppLoading();
        } else if (snapshot.hasError) {
          // Handle any errors here
          return Center(child: Text("Error loading user data"));
        } else {
          // Once the data is loaded, show the main UI
          return Container(
            width: dashboardWidth,
            height: MediaQuery.of(context).size.height - AppSize.headerHeight,
            color: Colors.white,
            child: Column(
              children: [
                Container(
                  width: dashboardWidth,
                  height: AppSize.filterbarHeight,
                  color: AppColor.uiLightGrey,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        DatePickerButton(
                          initialDate: _selectedDate ?? DateTime.now(),
                          onDateChanged: (newDate) {
                            if (newDate != _selectedDate) {
                              setState(() {
                                _selectedDate = newDate;
                              });
                              fetchAppointments(date: newDate.toIso8601String().split('T')[0]);
                            }
                          },
                        ),
                        QuickAppointment()
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(48, 48, 48, 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Obx(
                            () => Text(
                              'Hi, ${_currentUser.user.user_name}',
                              style: TextStyle(
                                color: AppColor.textColorDark,
                                fontSize: 24,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          SizedBox(
                              width: 200,
                              child: Divider(
                                color: AppColor.uiLightGrey,
                                height: 16,
                                thickness: 1,
                              )),
                          Text(
                            DateFormat('EEEE, MMMM d, y').format(DateTime.now()),
                            style: TextStyle(
                              color: AppColor.textColorDark,
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          BlinkingTime(
                            timeZone: 'Asia/Kolkata',
                            isDate: false,
                            isNamed: false,
                            isTime: true,
                          ),
                        ],
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                        decoration: BoxDecoration(
                          color: AppColor.dropZoneColor,
                          border: Border.fromBorderSide(BorderSide(
                            color: AppColor.uiLightGrey,
                            width: 1,
                          )),
                          borderRadius: SmoothBorderRadius.all(
                            SmoothRadius(
                              cornerRadius: 20,
                              cornerSmoothing: .6,
                            ),
                          ),
                        ),
                        child: BlinkingTime(
                          isTime: true,
                          timeZone: 'America/New_York',
                          isDate: true,
                          isNamed: true,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 48,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 48,
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: SectionDivider(sectionTitle: 'Schedule Snapshot'),
                          ),
                        ],
                      ),
                      Row(
                        spacing: 24,
                        children: [
                          Expanded(
                            child: Container(
                              clipBehavior: Clip.antiAlias,
                              decoration: BoxDecoration(
                                color: AppColor.uiLightGrey.withAlpha(64),
                                border: Border.all(
                                  color: AppColor.uiLightGrey,
                                ),
                                borderRadius: SmoothBorderRadius.all(
                                  SmoothRadius(
                                    cornerRadius: 20,
                                    cornerSmoothing: .6,
                                  ),
                                ),
                              ),
                              height: 200,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                        border: Border(
                                          bottom: BorderSide(
                                            color: Colors.black12,
                                          ),
                                        ),
                                        color: AppColor.textColorLight.withAlpha(24)),
                                    child: Text(
                                      'Provider',
                                      style: TextStyle(fontSize: 16),
                                    ),
                                  ),
                                  Expanded(
                                    child: RefreshIndicator(
                                      onRefresh: () async => fetchAppointments(date: _selectedDate?.toIso8601String().split('T')[0]),
                                      child: Scrollbar(
                                        interactive: true,
                                        controller: _scrollController1,
                                        thumbVisibility: true,
                                        child: ListView.builder(
                                          controller: _scrollController1,
                                          itemCount: providerAppointments.length,
                                          itemBuilder: (context, index) {
                                            final providerAppointments = getProviderAppointmentsCount();
                                            final providerName = providerAppointments.keys.elementAt(index);
                                            final appointmentCount = providerAppointments[providerName];
                                            return Material(
                                              color: Colors.transparent,
                                              child: ListTile(
                                                title: Row(
                                                  children: [
                                                    Text(
                                                      // ignore: unnecessary_string_interpolations
                                                      '$providerName',
                                                      style: const TextStyle(
                                                        fontSize: 14,
                                                      ),
                                                    ),
                                                    const Expanded(
                                                      child: Divider(
                                                        indent: 20,
                                                        endIndent: 20,
                                                        color: Colors.grey,
                                                        thickness: 1,
                                                        height: 1,
                                                      ),
                                                    ),
                                                    Text(
                                                      '$appointmentCount',
                                                      style: const TextStyle(
                                                        fontSize: 14,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                onTap: () {
                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                    SnackBar(
                                                      content: Text(
                                                        'Tapped on $providerName',
                                                      ),
                                                    ),
                                                  );
                                                },
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Expanded(
                            child: Container(
                              clipBehavior: Clip.antiAlias,
                              decoration: BoxDecoration(
                                color: AppColor.uiLightGrey.withAlpha(64),
                                border: Border.all(
                                  color: AppColor.uiLightGrey,
                                ),
                                borderRadius: SmoothBorderRadius.all(
                                  SmoothRadius(
                                    cornerRadius: 20,
                                    cornerSmoothing: .6,
                                  ),
                                ),
                              ),
                              height: 200,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                        border: Border(
                                          bottom: BorderSide(
                                            color: Colors.black12,
                                          ),
                                        ),
                                        color: AppColor.textColorLight.withAlpha(24)),
                                    child: Text(
                                      'Provider',
                                      style: TextStyle(fontSize: 16),
                                    ),
                                  ),
                                  Expanded(
                                    child: Scrollbar(
                                      interactive: true,
                                      controller: _scrollController2,
                                      thumbVisibility: true,
                                      child: SingleChildScrollView(
                                        controller: _scrollController2,
                                        physics: BouncingScrollPhysics(),
                                        padding: EdgeInsets.all(8),
                                        child: Column(
                                          children: List.generate(
                                            20,
                                            (index) => Material(
                                              color: Colors.transparent,
                                              child: ListTile(
                                                title: Row(
                                                  children: [
                                                    Text(
                                                      'Provider Item ${index + 1}',
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                      ),
                                                    ),
                                                    Expanded(
                                                      child: Divider(
                                                        indent: 20,
                                                        endIndent: 20,
                                                        color: AppColor.textColorLight,
                                                        thickness: 1,
                                                        height: 1,
                                                      ),
                                                    ),
                                                    Text(
                                                      'provider data',
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                      ),
                                                    )
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Expanded(
                            child: Container(
                              clipBehavior: Clip.antiAlias,
                              decoration: BoxDecoration(
                                color: AppColor.uiLightGrey.withAlpha(64),
                                border: Border.all(
                                  color: AppColor.uiLightGrey,
                                ),
                                borderRadius: SmoothBorderRadius.all(
                                  SmoothRadius(
                                    cornerRadius: 20,
                                    cornerSmoothing: .6,
                                  ),
                                ),
                              ),
                              height: 200,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                        border: Border(
                                          bottom: BorderSide(
                                            color: Colors.black12,
                                          ),
                                        ),
                                        color: AppColor.textColorLight.withAlpha(24)),
                                    child: Text(
                                      'Provider',
                                      style: TextStyle(fontSize: 16),
                                    ),
                                  ),
                                  Expanded(
                                    child: Scrollbar(
                                      interactive: true,
                                      controller: _scrollController3,
                                      thumbVisibility: true,
                                      child: SingleChildScrollView(
                                        controller: _scrollController3,
                                        physics: BouncingScrollPhysics(),
                                        padding: EdgeInsets.all(8),
                                        child: Column(
                                          children: List.generate(
                                            20,
                                            (index) => Material(
                                              color: Colors.transparent,
                                              child: ListTile(
                                                title: Row(
                                                  children: [
                                                    Text(
                                                      'Provider Item ${index + 1}',
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                      ),
                                                    ),
                                                    Expanded(
                                                      child: Divider(
                                                        indent: 20,
                                                        endIndent: 20,
                                                        color: AppColor.textColorLight,
                                                        thickness: 1,
                                                        height: 1,
                                                      ),
                                                    ),
                                                    Text(
                                                      'provider data',
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                      ),
                                                    )
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                )
              ],
            ),
          );
        }
      },
    );
  }
}

class BlinkingTime extends StatefulWidget {
  final String timeZone;
  final bool isNamed;
  final bool isDate;
  final bool isTime;

  const BlinkingTime({
    super.key,
    required this.timeZone,
    required this.isNamed,
    required this.isDate,
    required this.isTime,
  });

  @override
  // ignore: library_private_types_in_public_api
  _BlinkingTimeState createState() => _BlinkingTimeState();
}

class _BlinkingTimeState extends State<BlinkingTime> {
  Timer? _timer;
  bool _showColon = true;

  @override
  void initState() {
    super.initState();
    // Set up a timer to refresh the time every second
    _timer = Timer.periodic(Duration(milliseconds: 500), (timer) {
      setState(() {
        _showColon = !_showColon;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now().toUtc();
    final timeZone = tz.getLocation(widget.timeZone);
    final time = tz.TZDateTime.from(now, timeZone);
    final hour = DateFormat('hh').format(time);
    final minute = DateFormat('mm').format(time);
    final period = DateFormat('a').format(time);
    final formattedDate = DateFormat('MMMM dd, yyyy').format(time);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.isNamed)
          Text(
            widget.timeZone.split('/').last.replaceAll('_', ' '),
            style: TextStyle(
              color: AppColor.textColorGrey,
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
          ),
        if (widget.isTime)
          RichText(
            text: TextSpan(
              style: TextStyle(
                color: AppColor.textColorGrey,
                fontFamily: 'DMSans',
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
              children: [
                TextSpan(text: hour),
                TextSpan(
                  text: ':',
                  style: TextStyle(
                    color: _showColon ? AppColor.textColorGrey : Colors.transparent,
                  ),
                ),
                TextSpan(text: minute),
                TextSpan(text: ' $period'),
              ],
            ),
          ),
        if (widget.isDate)
          Text(
            formattedDate,
            style: TextStyle(color: AppColor.textColorGrey),
          ),
      ],
    );
  }
}
