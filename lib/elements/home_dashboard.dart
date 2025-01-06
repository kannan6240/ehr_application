
import 'package:awesome_side_sheet/Enums/sheet_position.dart';
import 'package:awesome_side_sheet/side_sheet.dart';
import 'package:ehr_application/elements/date_picker_button.dart';
import 'package:flutter/material.dart';
import 'package:ehr_application/variables/colors.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker_for_web/image_picker_for_web.dart';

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
                  IconButton(
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white,
                    ),
                    constraints: BoxConstraints(maxWidth: 32, maxHeight: 32),
                    onPressed: () {
                      aweSideSheet(
                          transitionDuration: Duration(milliseconds: 300),
                          context: context,
                          sheetPosition: SheetPosition.right,
                          safeAreaTop: true,
                          showCloseButton: true,
                          showBackButton: false,
                          showHeaderDivider: true,
                          body: SingleChildScrollView(
                            child: Padding(
                              padding: const EdgeInsets.all(24.0),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Text("Patient Details", style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600
                                      ),),
                                      Expanded(child: Divider(indent: 24,endIndent: 12,))
                                    ],
                                  ),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      GestureDetector(
                                        onTap: (){},
                                        child: Container(
                                          width: 130,
                                          height: 130,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            image: DecorationImage(image: AssetImage('assets/image/user-profile.png')),
                                            //color: Colors.white,
                                          ),
                                          
                                        ),
                                      ),
                                      Container(
                                        color: Colors.red,
                                        width: 100,
                                        height: 150,
                                      ),
                                      Container(
                                        color: Colors.green,
                                        width: 100,
                                        height: 150,
                                      ),
                                    ],
                                  )
                                ],
                              ),
                            ),
                          ),
                          header: ClipRRect(
                            borderRadius:
                                BorderRadius.only(topLeft: Radius.circular(24)),
                            child: Container(
                              height: AppSize.headerHeight,
                              color: AppColor.secondaryColor,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                ),
                                child: Center(
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          SvgPicture.asset(
                                            'assets/icons/calendar-plus.svg',
                                            colorFilter: ColorFilter.mode(
                                                AppColor.textColorDark,
                                                BlendMode.srcIn),
                                            width: 18,
                                            height: 18,
                                          ),
                                          SizedBox(
                                            width: 8,
                                          ),
                                          Text(
                                            'Quick Appointment',
                                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                                          ),
                                        ],
                                      ),
                                      IconButton(
                                          onPressed: () =>
                                              Navigator.pop(context),
                                          icon: Icon(Icons.close))
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          confirmButtonBgColor: Colors.green,
                          confirmButtonTextColor: Colors.white,
                          borderRadius: 20,
                          sheetWidth: MediaQuery.of(context).size.width * .7);
                    },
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
