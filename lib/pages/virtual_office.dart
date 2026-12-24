import 'package:ehr_application/variables/constants.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class VirtualOffice extends StatelessWidget {
  const VirtualOffice({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: Colors.white,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Card.outlined(
            color: AppColor.dropZoneColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: AppColor.uiLightGrey),
            ),
            child: const Padding(
              padding: EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    IconsaxPlusLinear.video,
                    size: 48,
                    color: AppColor.primaryColor,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Virtual Office',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: AppColor.textColorDark,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Telehealth waiting room and live virtual visits will appear here when a session is active.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColor.textColorGrey,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
