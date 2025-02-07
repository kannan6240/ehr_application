import 'package:ehr_application/elements/ui_components/date_picker_button.dart';
import 'package:ehr_application/elements/components/quick_appointment.dart';
import 'package:flutter/material.dart';
import 'package:ehr_application/variables/constants.dart';

class HomeDashboard extends StatelessWidget {
  const HomeDashboard({super.key});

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
          )
        ],
      ),
    );
  }
}
