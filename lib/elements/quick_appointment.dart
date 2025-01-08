import 'package:awesome_side_sheet/Enums/sheet_position.dart';
import 'package:awesome_side_sheet/side_sheet.dart';
import 'package:ehr_application/elements/custom_datepicker_field.dart';
import 'package:ehr_application/elements/custom_dropdown.dart';
import 'package:ehr_application/elements/phone_field.dart';
import 'package:ehr_application/elements/profile_pic_upload.dart';
import 'package:ehr_application/variables/colors.dart';
import 'package:ehr_application/elements/gender_chips.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';

class QuickAppointment extends StatefulWidget {
  const QuickAppointment({super.key});

  @override
  State<QuickAppointment> createState() => _QuickAppointmentState();
}

class _QuickAppointmentState extends State<QuickAppointment> {
  final TextEditingController _dateController = TextEditingController();
  final DateTime _selectedDate = DateTime.now();

  // ignore: unused_field
  String? _selectedCaseType;
  // ignore: unused_field
  String? _selectedIncidentType;

  final List<String> caseTypeOptions = [
    'Workers Compensation',
    'Liability',
    'Auto Accident',
    'Group Health',
    'Surgery',
    'Other',
  ];

  final List<String> incidentTypeOptions = [
    'Accident - Work and Motor Vehicle Related',
    'Accident - Work Related',
    'Accident - Motor Vehicle Related',
    'Personal Injury',
    'Slip and Fall',
    'Assault',
    'Other',
  ];

  @override
  Widget build(BuildContext context) {
    final sheetWidth = MediaQuery.of(context).size.width * .7;
    final double formBorderRadius = 12;

    return IconButton(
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
          sheetWidth:
              sheetWidth, //Width of the Sheet, defined in the variable above.
          confirmButtonBgColor: Colors.green,
          confirmButtonTextColor: Colors.white,
          borderRadius: 20,
          body: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.fromLTRB(24, 24, 32, 24),
              child: Column(
                children: [
                  Row(
                    children: [
                      Text(
                        "Patient Details",
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                      Expanded(
                          child: Divider(
                        indent: 24,
                        endIndent: 12,
                      ))
                    ],
                  ),
                  SizedBox(
                    height: 24,
                  ),
                  Column(
                    children: [
                      // First row with 3 Expanded widgets
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          HoverProfileImage(),
                          SizedBox(width: 32),
                          SizedBox(
                            height: 90,
                            child: VerticalDivider(
                              width: 1,
                              thickness: 1,
                              color: AppColor.uiLightGrey,
                            ),
                          ),
                          SizedBox(width: 32),
                          Expanded(
                            child: SizedBox(
                              height: 130,
                              width: 130,
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        //First Name
                                        child: TextField(
                                          autofocus: true,
                                          decoration: InputDecoration(
                                            alignLabelWithHint: true,
                                            contentPadding:
                                                EdgeInsets.only(left: 16),
                                            enabledBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(
                                                      formBorderRadius),
                                              borderSide: BorderSide(
                                                  color:
                                                      AppColor.formFieldColor),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        formBorderRadius),
                                                borderSide: BorderSide(
                                                    color:
                                                        AppColor.brandColor)),
                                            fillColor: Colors.grey.shade100,
                                            filled: true,
                                            label: RichText(
                                              text: TextSpan(
                                                text: 'First Name',
                                                children: [
                                                  TextSpan(
                                                      text: ' *',
                                                      style: TextStyle(
                                                          color: Colors.red))
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 20),
                                      Expanded(
                                        //Last Name
                                        child: TextField(
                                          decoration: InputDecoration(
                                            alignLabelWithHint: true,
                                            contentPadding:
                                                EdgeInsets.only(left: 16),
                                            enabledBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(
                                                      formBorderRadius),
                                              borderSide: BorderSide(
                                                  color:
                                                      AppColor.formFieldColor),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        formBorderRadius),
                                                borderSide: BorderSide(
                                                    color:
                                                        AppColor.brandColor)),
                                            fillColor: Colors.grey.shade100,
                                            filled: true,
                                            label: RichText(
                                              text: TextSpan(
                                                text: 'Last Name',
                                                children: [
                                                  TextSpan(
                                                      text: ' *',
                                                      style: TextStyle(
                                                          color: Colors.red))
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 20),
                                      Expanded(
                                          child: DatePickerField(
                                              requiredField: true,
                                              labelText: 'Date of Birth',
                                              firstDate: DateTime(1900),
                                              lastDate: DateTime.now())),
                                    ],
                                  ),
                                  SizedBox(
                                    height: 16,
                                  ),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      GenderChoiceChips(),
                                      SizedBox(width: 20),
                                      FilledButton(
                                          style: ButtonStyle(
                                              backgroundColor:
                                                  WidgetStateProperty
                                                      .resolveWith((states) {
                                                if (states.contains(
                                                    WidgetState.hovered)) {
                                                  return AppColor
                                                      .brandSecondaryColor;
                                                }
                                                return AppColor.primaryColor;
                                              }),
                                              padding: WidgetStatePropertyAll(
                                                  EdgeInsets.symmetric(
                                                      horizontal: 48,
                                                      vertical: 20))),
                                          onPressed: () {},
                                          child: Text('Search'))
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 60,
                  ),
                  Row(
                    children: [
                      Text(
                        "Patient Contact Details",
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                      Expanded(
                          child: Divider(
                        indent: 24,
                        endIndent: 12,
                      ))
                    ],
                  ),
                  SizedBox(
                    height: 24,
                  ),
                  PhoneField(),
                  SizedBox(
                    height: 60,
                  ),
                  Row(
                    children: [
                      Text(
                        "Case Details",
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                      Expanded(
                          child: Divider(
                        indent: 24,
                        endIndent: 12,
                      ))
                    ],
                  ),
                  SizedBox(
                    height: 24,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: CustomDropdownWidget(
                          items: caseTypeOptions,
                          hintText: 'Case Type',
                          onChanged: (value) {
                            setState(
                              () {
                                _selectedCaseType = value;
                              },
                            );
                          },
                        ),
                      ),
                      SizedBox(
                        width: 24,
                      ),
                      Expanded(
                        child: CustomDropdownWidget(
                          items: incidentTypeOptions,
                          hintText: 'Incident Type',
                          onChanged: (value) {
                            setState(
                              () {
                                _selectedIncidentType = value;
                              },
                            );
                          },
                        ),
                      ),
                      SizedBox(
                        width: 24,
                      ),
                      Expanded(
                        child: DatePickerField(
                          labelText: 'Date of Incident',
                          firstDate: DateTime(1900),
                          lastDate: DateTime.now(),
                        ),
                      )
                    ],
                  ),
                  SizedBox(
                    height: 24,
                  ),
                  Container(
                    padding: EdgeInsets.all(16),
                  )
                ],
              ),
            ),
          ),
          header: ClipRRect(
            borderRadius: BorderRadius.only(topLeft: Radius.circular(24)),
            child: Container(
              height: AppSize.headerHeight,
              color: AppColor.secondaryColor,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                ),
                child: Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          SvgPicture.asset(
                            'assets/icons/calendar-plus.svg',
                            colorFilter: ColorFilter.mode(
                                AppColor.textColorDark, BlendMode.srcIn),
                            width: 18,
                            height: 18,
                          ),
                          SizedBox(
                            width: 8,
                          ),
                          Text(
                            'Quick Appointment',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(Icons.close))
                    ],
                  ),
                ),
              ),
            ),
          ),
          footer: ClipRRect(
            borderRadius: BorderRadius.only(bottomLeft: Radius.circular(24)),
            child: Container(
              height: AppSize.headerHeight,
              decoration: BoxDecoration(
                  gradient:
                      LinearGradient(colors: [Colors.white10, Colors.white])),
            ),
          ),
        );
      },
      icon: SvgPicture.asset(
        'assets/icons/calendar-plus.svg',
        colorFilter: ColorFilter.mode(AppColor.textColorDark, BlendMode.srcIn),
        width: 16,
        height: 16,
      ),
    );
  }

  void _pickDate(BuildContext context) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(1900),
      lastDate: DateTime(2050),
    );
    if (pickedDate != null) {
      _dateController.text = DateFormat('dd-MM-yyyy')
          .format(pickedDate); // Update the text field with selected date
    }
  }
}

class _DateInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    // Extract only digits
    String newText = newValue.text.replaceAll(RegExp(r'\D'), '');

    // Add dashes based on the length of the input
    if (newText.length > 2 && newText.length <= 4) {
      newText = '${newText.substring(0, 2)}-${newText.substring(2)}';
    } else if (newText.length > 4) {
      newText =
          '${newText.substring(0, 2)}-${newText.substring(2, 4)}-${newText.substring(4)}';
    }

    // Clamp the day (dd)
    if (newText.length >= 2) {
      String day = newText.substring(0, 2);
      int clampedDay = int.parse(day).clamp(1, 30);
      newText = clampedDay.toString().padLeft(2, '0') + newText.substring(2);
    }

    // Clamp the month (MM)
    if (newText.length >= 5) {
      String month = newText.substring(3, 5);
      int clampedMonth = int.parse(month).clamp(1, 12);
      newText = newText.substring(0, 3) +
          clampedMonth.toString().padLeft(2, '0') +
          newText.substring(5);
    }

    // Clamp the year (yyyy) only when it's fully entered
    if (newText.length == 10) {
      String year = newText.substring(6);
      int clampedYear = int.parse(year).clamp(1900, DateTime.now().year);
      newText = newText.substring(0, 6) + clampedYear.toString();
    }

    // Limit the text length to 10 characters (dd-MM-yyyy)
    if (newText.length > 10) {
      newText = newText.substring(0, 10);
    }

    return TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}
