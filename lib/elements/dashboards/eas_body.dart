import 'package:ehr_application/variables/constants.dart';
import 'package:figma_squircle_updated/figma_squircle.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class EASbody extends StatefulWidget {
  final Map<String, dynamic>? appointment;
  const EASbody({super.key, required this.appointment});

  @override
  State<EASbody> createState() => _EASbodyState();
}

class _EASbodyState extends State<EASbody> {
  bool isSidebarExpanded = false; // Control the state of the sidebar

  void toggleSidebar() {
    setState(() {
      isSidebarExpanded = !isSidebarExpanded;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 16, right: 84, top: 8, bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            spacing: 20,
            children: [
              SizedBox(
                width: 600,
                height: double.infinity,
                child: SvgPicture.asset(
                  'assets/images/human_anatomy.svg',
                  width: double.infinity,
                  height: double.infinity,
                ),
              ),
              Container(width: 1, color: Colors.grey.shade300),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  spacing: 12,
                  children: [
                    //Case Info
                    Expanded(
                      child: Card.filled(
                        margin: EdgeInsets.all(0),
                        color: Colors.white,
                        borderOnForeground: true,
                        shape: SmoothRectangleBorder(
                          side: BorderSide(color: AppColor.uiLightGrey),
                          borderRadius: SmoothBorderRadius.all(
                            SmoothRadius(
                              cornerRadius: 20,
                              cornerSmoothing: .6,
                            ),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                          child: Row(
                            spacing: AppSpacing.twelve,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Column(
                                children: [
                                  Container(
                                    clipBehavior: Clip.antiAlias,
                                    decoration: BoxDecoration(borderRadius: BorderRadius.all(Radius.circular(5))),
                                    width: 3,
                                    height: 100,
                                    child: ColoredBox(color: AppColor.brandColor),
                                  )
                                ],
                              ),
                              Column(
                                spacing: 8,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Case Info',
                                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                                  ),
                                  Column(
                                    spacing: 4,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'NY Workers’ Comp',
                                        style: TextStyle(
                                          fontSize: 14,
                                        ),
                                      ),
                                      RichText(
                                        text: TextSpan(
                                          text: 'Case #: ',
                                          style: TextStyle(
                                            fontSize: 14,
                                          ),
                                          children: [
                                            TextSpan(
                                              text: 'Y2401098.1',
                                              style: TextStyle(
                                                fontWeight: FontWeight.w600,
                                                color: AppColor.primaryColor,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      RichText(
                                        text: TextSpan(
                                          text: 'DOB: ',
                                          style: TextStyle(
                                            fontSize: 14,
                                          ),
                                          children: [
                                            TextSpan(
                                              text: '10/17/2023',
                                              style: TextStyle(
                                                fontWeight: FontWeight.w600,
                                                color: AppColor.primaryColor,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              )
                            ],
                          ),
                        ),
                      ),
                    ),
                    //Insurance Info
                    Expanded(
                      child: Card.filled(
                        margin: EdgeInsets.all(0),
                        color: Colors.white,
                        borderOnForeground: true,
                        shape: SmoothRectangleBorder(
                          side: BorderSide(color: AppColor.uiLightGrey),
                          borderRadius: SmoothBorderRadius.all(
                            SmoothRadius(
                              cornerRadius: 20,
                              cornerSmoothing: .6,
                            ),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                          child: Row(
                            spacing: AppSpacing.twelve,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Column(
                                children: [
                                  Container(
                                    clipBehavior: Clip.antiAlias,
                                    decoration: BoxDecoration(borderRadius: BorderRadius.all(Radius.circular(5))),
                                    width: 3,
                                    height: 100,
                                    child: ColoredBox(color: AppColor.brandColor),
                                  )
                                ],
                              ),
                              Column(
                                spacing: 8,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Insurance Info',
                                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, overflow: TextOverflow.ellipsis),
                                  ),
                                  Column(
                                    spacing: 4,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        spacing: 8,
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Employers Assurance',
                                            style: TextStyle(fontSize: 14, color: AppColor.textColorDark, overflow: TextOverflow.ellipsis),
                                          ),
                                        ],
                                      ),
                                      Row(
                                        spacing: 8,
                                        children: [
                                          RichText(
                                            text: TextSpan(
                                              text: 'WCB#: ',
                                              style: TextStyle(
                                                fontSize: 14,
                                              ),
                                              children: [
                                                TextSpan(
                                                  text: '2024017494',
                                                  style: TextStyle(fontWeight: FontWeight.w600, color: AppColor.primaryColor, overflow: TextOverflow.ellipsis),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      Row(
                                        spacing: 8,
                                        children: [
                                          RichText(
                                            text: TextSpan(
                                              text: 'Carrier Case #: ',
                                              style: TextStyle(
                                                fontSize: 14,
                                              ),
                                              children: [
                                                TextSpan(
                                                  text: '23000505',
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.w600,
                                                    color: AppColor.primaryColor,
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              )
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Adjuster Info
                    Expanded(
                      child: Card.filled(
                        margin: EdgeInsets.all(0),
                        color: Colors.white,
                        borderOnForeground: true,
                        shape: SmoothRectangleBorder(
                          side: BorderSide(color: AppColor.uiLightGrey),
                          borderRadius: SmoothBorderRadius.all(
                            SmoothRadius(
                              cornerRadius: 20,
                              cornerSmoothing: .6,
                            ),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                          child: Row(
                            spacing: AppSpacing.twelve,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Column(
                                children: [
                                  Container(
                                    clipBehavior: Clip.antiAlias,
                                    decoration: BoxDecoration(borderRadius: BorderRadius.all(Radius.circular(5))),
                                    width: 3,
                                    height: 100,
                                    child: ColoredBox(color: AppColor.brandColor),
                                  )
                                ],
                              ),
                              Expanded(
                                child: Column(
                                  spacing: 8,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Adjuster Info',
                                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                                    ),
                                    Column(
                                      spacing: 4,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          spacing: 8,
                                          children: [
                                            Icon(
                                              IconsaxPlusLinear.user,
                                              size: 16,
                                            ),
                                            Text(
                                              'Jennifer Bellucci',
                                              style: TextStyle(
                                                fontSize: 14,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Row(
                                          spacing: 8,
                                          children: [
                                            Icon(
                                              IconsaxPlusLinear.call,
                                              size: 16,
                                            ),
                                            Text(
                                              '(888) 682-6671',
                                              style: TextStyle(
                                                fontSize: 14,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Row(
                                          spacing: 8,
                                          children: [
                                            Icon(
                                              IconsaxPlusLinear.sms,
                                              size: 16,
                                            ),
                                            Expanded(
                                              child: Text(
                                                'jbellucci@employers.com',
                                                style: TextStyle(
                                                  overflow: TextOverflow.ellipsis,
                                                  fontSize: 14,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              )
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Attorney Infor
                    Expanded(
                      child: Card.filled(
                        margin: EdgeInsets.all(0),
                        color: Colors.white,
                        borderOnForeground: true,
                        shape: SmoothRectangleBorder(
                          side: BorderSide(color: AppColor.uiLightGrey),
                          borderRadius: SmoothBorderRadius.all(
                            SmoothRadius(
                              cornerRadius: 20,
                              cornerSmoothing: .6,
                            ),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                          child: Row(
                            spacing: AppSpacing.twelve,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Column(
                                children: [
                                  Container(
                                    clipBehavior: Clip.antiAlias,
                                    decoration: BoxDecoration(borderRadius: BorderRadius.all(Radius.circular(5))),
                                    width: 3,
                                    height: 100,
                                    child: ColoredBox(color: AppColor.brandColor),
                                  )
                                ],
                              ),
                              Column(
                                spacing: 8,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Attorney Info',
                                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                                  ),
                                  Column(
                                    spacing: 4,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        spacing: 8,
                                        children: [
                                          Icon(
                                            IconsaxPlusLinear.user,
                                            size: 16,
                                          ),
                                          Text(
                                            'Brandon Broderick',
                                            style: TextStyle(
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Row(
                                        spacing: 8,
                                        children: [
                                          Icon(
                                            IconsaxPlusLinear.call,
                                            size: 16,
                                          ),
                                          Text(
                                            '(201)853-1505',
                                            style: TextStyle(
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Row(
                                        spacing: 8,
                                        children: [
                                          Icon(
                                            IconsaxPlusLinear.sms,
                                            size: 16,
                                          ),
                                          Text(
                                            'email@domain.com',
                                            style: TextStyle(
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              )
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Positioned(
          right: 0,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              AnimatedContainer(
                curve: Curves.easeOutQuad,
                duration: const Duration(milliseconds: 300),
                decoration: BoxDecoration(
                  color: AppColor.uiLightGrey,
                  border: Border(
                    left: BorderSide(
                      color: Colors.grey.shade400,
                      width: 1,
                    ),
                  ),
                ),
                width: isSidebarExpanded ? AppSize.sidebarWidth(context) : 60,
                height: AppSize.bodyHeightMinusHeader(context),
                margin: const EdgeInsets.only(left: 12),
                child: Column(
                  children: [
                    AnimatedPadding(
                      duration: Duration(milliseconds: 300),
                      curve: Curves.easeOutQuad,
                      padding: isSidebarExpanded ? EdgeInsets.only(top: 20.0) : EdgeInsets.only(top: 72.0),
                      child: AnimatedRotation(
                        turns: isSidebarExpanded ? 0 : 0.25,
                        duration: const Duration(milliseconds: 300),
                        alignment: Alignment.center,
                        curve: Curves.easeOutQuad,
                        child: SizedBox(
                          width: 120,
                          child: const Text(
                            'Appointments',
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.visible,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: -4,
                top: 8,
                child: IconButton.outlined(
                  constraints: const BoxConstraints(
                    maxHeight: 48,
                    maxWidth: 48,
                  ),
                  padding: const EdgeInsets.all(8),
                  style: const ButtonStyle(
                    side: WidgetStatePropertyAll(
                      BorderSide(color: Colors.grey),
                    ),
                    backgroundColor: WidgetStatePropertyAll(
                      Colors.white,
                    ),
                  ),
                  onPressed: toggleSidebar,
                  icon: Icon(
                    isSidebarExpanded ? IconsaxPlusLinear.arrow_right_3 : IconsaxPlusLinear.arrow_left_1,
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
        )
      ],
    );
  }
}
