import 'dart:convert';

import 'package:ehr_application/api_connection/api_connection.dart';
import 'package:ehr_application/variables/constants.dart';
import 'package:figma_squircle_updated/figma_squircle.dart';
import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:http/http.dart' as http;
import 'package:iconsax_plus/iconsax_plus.dart';

class EASbody extends StatefulWidget {
  final Map<String, dynamic>? appointment;
  const EASbody({super.key, required this.appointment});

  @override
  State<EASbody> createState() => _EASbodyState();
}

class _EASbodyState extends State<EASbody> {
  bool isSidebarExpanded = true; // Control the state of the sidebar
  Map<String, dynamic>? appointment;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchAppointment();
  }

  Future<void> _fetchAppointment() async {
    final id = Get.parameters['patient_id'];
    if (id == null) {
      setState(() => isLoading = false);
      return;
    }
    final response = await http.get(Uri.parse('${API.patientAppointment}?id=$id'));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['success']) {
        setState(() {
          appointment = data['appointment'];
          isLoading = false;
        });
      }
    }
  }

  void toggleSidebar() {
    setState(() {
      isSidebarExpanded = !isSidebarExpanded;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: MediaQuery.of(context).size.height - AppSize.headerHeight,
      child: Expanded(
        child: Row(
          children: [
            Expanded(
              child: Column(
                children: [
                  AnimatedContainer(
                    duration: Duration(milliseconds: 300),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      child: Row(
                        spacing: 12,
                        children: [
                          //Contact Info
                          Expanded(
                            child: Card.filled(
                              margin: EdgeInsets.all(0),
                              color: Colors.white,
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
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 16),
                                child: Row(
                                  spacing: AppSpacing.twelve,
                                  mainAxisSize: MainAxisSize.max,
                                  children: [
                                    Container(
                                      clipBehavior: Clip.antiAlias,
                                      decoration: BoxDecoration(
                                          borderRadius: BorderRadius.all(
                                              Radius.circular(5))),
                                      width: 3,
                                      height: 100,
                                      child: ColoredBox(
                                          color: AppColor.brandColor),
                                    ),
                                    Column(
                                      spacing: 8,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Contact Info',
                                          style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600),
                                        ),
                                        Column(
                                          spacing: 4,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              mainAxisSize: MainAxisSize.max,
                                              children: [
                                                Row(
                                                  children: [
                                                    Icon(
                                                      IconsaxPlusLinear.call,
                                                      size: 16,
                                                    ),
                                                    SizedBox(
                                                      width: 8,
                                                    ),
                                                    Text(
                                                      '(123)456-7890',
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                SizedBox(
                                                  width: 12,
                                                ),
                                                IconButton(
                                                  style: ButtonStyle(
                                                    visualDensity:
                                                        VisualDensity(
                                                      horizontal: -4,
                                                      vertical: -4,
                                                    ),
                                                    side:
                                                        WidgetStatePropertyAll(
                                                      BorderSide(
                                                        color: AppColor
                                                            .primaryColor
                                                            .withAlpha(64),
                                                        width: 1,
                                                      ),
                                                    ),
                                                    //padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 4, vertical: 0)),
                                                    foregroundColor:
                                                        WidgetStatePropertyAll(
                                                      AppColor.primaryColor,
                                                    ),
                                                  ),
                                                  onPressed: () {},
                                                  icon: Icon(
                                                    IconsaxPlusLinear.send_1,
                                                    size: 14,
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
                                                  'Johndoe@gmail.com',
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Row(
                                              children: [],
                                            )
                                          ],
                                        ),
                                      ],
                                    )
                                  ],
                                ),
                              ),
                            ),
                          ),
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
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 16),
                                child: Row(
                                  spacing: AppSpacing.twelve,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Column(
                                      children: [
                                        Container(
                                          clipBehavior: Clip.antiAlias,
                                          decoration: BoxDecoration(
                                              borderRadius: BorderRadius.all(
                                                  Radius.circular(5))),
                                          width: 3,
                                          height: 100,
                                          child: ColoredBox(
                                              color: AppColor.brandColor),
                                        )
                                      ],
                                    ),
                                    Column(
                                      spacing: 8,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Case Info',
                                          style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600),
                                        ),
                                        Column(
                                          spacing: 4,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'NY Workers’ Compensation',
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
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color:
                                                          AppColor.primaryColor,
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
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color:
                                                          AppColor.primaryColor,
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
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 16),
                                child: Row(
                                  spacing: AppSpacing.twelve,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Column(
                                      children: [
                                        Container(
                                          clipBehavior: Clip.antiAlias,
                                          decoration: BoxDecoration(
                                              borderRadius: BorderRadius.all(
                                                  Radius.circular(5))),
                                          width: 3,
                                          height: 100,
                                          child: ColoredBox(
                                              color: AppColor.brandColor),
                                        )
                                      ],
                                    ),
                                    Column(
                                      spacing: 8,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Insurance Info',
                                          style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              overflow: TextOverflow.ellipsis),
                                        ),
                                        Column(
                                          spacing: 4,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              spacing: 8,
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Text(
                                                  'Employers Assurance',
                                                  style: TextStyle(
                                                      fontSize: 14,
                                                      color: AppColor
                                                          .textColorDark,
                                                      overflow: TextOverflow
                                                          .ellipsis),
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
                                                        style: TextStyle(
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            color: AppColor
                                                                .primaryColor,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis),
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
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color: AppColor
                                                              .primaryColor,
                                                          overflow: TextOverflow
                                                              .ellipsis,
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
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 16),
                                child: Row(
                                  spacing: AppSpacing.twelve,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Column(
                                      children: [
                                        Container(
                                          clipBehavior: Clip.antiAlias,
                                          decoration: BoxDecoration(
                                              borderRadius: BorderRadius.all(
                                                  Radius.circular(5))),
                                          width: 3,
                                          height: 100,
                                          child: ColoredBox(
                                              color: AppColor.brandColor),
                                        )
                                      ],
                                    ),
                                    Column(
                                      spacing: 8,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Adjuster Info',
                                          style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600),
                                        ),
                                        Column(
                                          spacing: 4,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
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
                                                Text(
                                                  'jbellucci@employers.com',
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
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 16),
                                child: Row(
                                  spacing: AppSpacing.twelve,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Column(
                                      children: [
                                        Container(
                                          clipBehavior: Clip.antiAlias,
                                          decoration: BoxDecoration(
                                              borderRadius: BorderRadius.all(
                                                  Radius.circular(5))),
                                          width: 3,
                                          height: 100,
                                          child: ColoredBox(
                                              color: AppColor.brandColor),
                                        )
                                      ],
                                    ),
                                    Column(
                                      spacing: 8,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Attorney Info',
                                          style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600),
                                        ),
                                        Column(
                                          spacing: 4,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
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
                  )
                ],
              ),
            ),
            Column(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AnimatedContainer(
                      curve: Curves.easeOutQuad,
                      duration: Duration(milliseconds: 300),
                      color: AppColor.uiLightGrey,
                      width: isSidebarExpanded
                          ? AppSize.sidebarWidth(context)
                          : 60,
                      height: AppSize.bodyHeightMinusHeader(context),
                    ),
                    Positioned(
                      left: -8,
                      top: 8,
                      child: IconButton.outlined(
                        constraints:
                            BoxConstraints(maxHeight: 32, maxWidth: 32),
                        padding: EdgeInsets.all(4),
                        style: ButtonStyle(
                          side: WidgetStatePropertyAll(
                              BorderSide(color: Colors.grey)),
                          backgroundColor: WidgetStatePropertyAll(Colors.white),
                        ),
                        onPressed: toggleSidebar,
                        icon: Icon(
                          isSidebarExpanded
                              ? IconsaxPlusLinear.arrow_right_3
                              : IconsaxPlusLinear.arrow_left_1,
                          size: 18,
                        ),
                      ),
                    )
                  ],
                )
              ],
            )
          ],
        ),
      ),
    );
  }
}
