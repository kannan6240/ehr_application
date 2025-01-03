import 'package:ehr_application/elements/date_picker_button.dart';
import 'package:flutter/material.dart';
import 'package:ehr_application/variables/colors.dart';
import 'package:flutter_svg/flutter_svg.dart';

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
            height: 48,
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
                  IconButton(style: IconButton.styleFrom(backgroundColor: Colors.white,),
                  constraints: BoxConstraints(
                    maxWidth: 32,
                    maxHeight: 32
                  ),
                    onPressed: () {},
                    icon: SvgPicture.asset(
                      'assets/icons/calendar-plus.svg',
                      colorFilter: ColorFilter.mode(
                          AppColor.textColorDark, BlendMode.srcIn),
                      width: 16,
                      height: 16,
                    ),
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
