import 'package:ehr_application/elements/ui_components/appointment_info_chip.dart';
import 'package:ehr_application/variables/constants.dart';
import 'package:figma_squircle_updated/figma_squircle.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class PatientCard extends StatelessWidget {
  const PatientCard({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        border: Border.all(
          color: Colors.black12,
        ),
        color: Colors.white,
        borderRadius: SmoothBorderRadius.all(
          SmoothRadius(
            cornerRadius: 8,
            cornerSmoothing: .6,
          ),
        ),
      ),
      //height: 142,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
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
                            fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: 12,
                ),
                // Provider Name and Appointment Time
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                  height: 8,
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
                        borderRadius: BorderRadius.all(Radius.zero),
                      ),
                    ),
                  ),
                  iconSize: 20,
                  onPressed: () {},
                  splashColor: Colors.blue,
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
                        borderRadius: BorderRadius.all(Radius.zero),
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
                    fixedSize: WidgetStatePropertyAll(Size(64, 40)),
                    shape: WidgetStatePropertyAll(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.zero),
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
                    fixedSize: WidgetStatePropertyAll(Size(67, 40)),
                    shape: WidgetStatePropertyAll(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.zero),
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
    );
  }
}
