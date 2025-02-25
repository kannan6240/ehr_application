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
                          SizedBox(width: 200, child: Divider(color: AppColor.uiLightGrey, height: 16, thickness: 1,)),
                          Text(
                            DateFormat('EEEE, MMMM d, y')
                                .format(DateTime.now()),
                            style: TextStyle(
                              color: AppColor.textColorDark,
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          Text(
                            DateFormat('hh:mm a').format(DateTime.now()),
                            style: TextStyle(
                              color: AppColor.textColorDark,
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding:
                            EdgeInsets.symmetric(horizontal: 20, vertical: 16),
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
                        child: _buildNewYorkTimeAndDate(),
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

  Widget _buildNewYorkTimeAndDate() {
    final now = DateTime.now().toUtc();
    final nyTimezone = tz.getLocation('America/New_York');
    final nyTime = tz.TZDateTime.from(now, nyTimezone);
    final formattedTime = DateFormat('hh:mm a').format(nyTime);
    final formattedDate = DateFormat('MMMM dd, yyyy').format(nyTime);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'New York',
          style: TextStyle(
              color: AppColor.textColorGrey,
              fontSize: 16,
              fontWeight: FontWeight.w500),
        ),
        Text(
          formattedTime,
          style: TextStyle(color: AppColor.textColorGrey),
        ),
        Text(
          formattedDate,
          style: TextStyle(color: AppColor.textColorGrey),
        ),
      ],
    );
  }
}
