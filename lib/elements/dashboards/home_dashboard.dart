import 'package:ehr_application/elements/ui_components/date_picker_button.dart';
import 'package:ehr_application/elements/components/quick_appointment.dart';
import 'package:ehr_application/users/current_user.dart';
import 'package:flutter/material.dart';
import 'package:ehr_application/variables/constants.dart';
import 'package:get/get.dart';

class HomeDashboard extends StatelessWidget {
  HomeDashboard({super.key});

  final CurrentUser _currentUser = Get.put(CurrentUser());

  @override
  Widget build(BuildContext context) {
    final dashboardWidth = MediaQuery.of(context).size.width * .8;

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
            padding: EdgeInsets.all(24),
            child: Row(
              children: [
                Text(_currentUser.user.user_name)
              ],
            ),
          ),
        ],
      ),
    );
  }
}
