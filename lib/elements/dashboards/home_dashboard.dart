import 'package:ehr_application/elements/ui_components/date_picker_button.dart';
import 'package:ehr_application/elements/components/quick_appointment.dart';
import 'package:ehr_application/users/current_user.dart';
import 'package:figma_squircle_updated/figma_squircle.dart';
import 'package:flutter/material.dart';
import 'package:ehr_application/variables/constants.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'dart:async';

class HomeDashboard extends StatelessWidget {
  HomeDashboard({super.key});

  final CurrentUser _currentUser = Get.put(CurrentUser());

  @override
  Widget build(BuildContext context) {
    final dashboardWidth = MediaQuery.of(context).size.width * .8;

    // Initialize timezones
    tz.initializeTimeZones();

    return FutureBuilder(
      future: _currentUser.getUserInfo(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          // Show a loading indicator while waiting for the data
          return Center(child: CircularProgressIndicator());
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
                          initialDate: DateTime.now(),
                          onDateChanged: (newDate) {
                            //print("Selected date: $newDate");
                          },
                        ),
                        QuickAppointment()
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(48),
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
                fontSize: 16,
                fontWeight: FontWeight.w500,
            ),
          ),
        if (widget.isTime)
          RichText(
            text: TextSpan(
              style: TextStyle(
                color: AppColor.textColorGrey,
                fontFamily: 'DMSans',
                fontSize: 14,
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

