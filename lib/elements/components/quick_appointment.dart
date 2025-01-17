import 'package:awesome_side_sheet/Enums/sheet_position.dart';
import 'package:awesome_side_sheet/side_sheet.dart';
import 'package:ehr_application/elements/ui_components/custom_datepicker_field.dart';
import 'package:ehr_application/elements/ui_components/custom_dropdown.dart';
import 'package:ehr_application/elements/ui_components/phone_number_field.dart';
import 'package:ehr_application/elements/ui_components/profile_pic_upload.dart';
import 'package:ehr_application/variables/colors.dart';
import 'package:ehr_application/elements/ui_components/choice_chips.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class QuickAppointment extends StatefulWidget {
  const QuickAppointment({super.key});

  @override
  State<QuickAppointment> createState() => _QuickAppointmentState();
}

class _QuickAppointmentState extends State<QuickAppointment> {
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

  final List<String> appointmentTypeOptions = [
    'Follow Up Visit',
    'Wellness Exam',
    'Initial Evaluation',
    'Surgery',
    'System Generated',
    'Physical Therapy Visit',
    'In Office Procedure',
  ];

  final List<String> providerOptions = [
    'Abhishek Kumar',
    'Anson Moise',
    'Thomas Scilaris',
    'Hossam Mohammed',
    'Jason Baynes',
    'Kirill Ilalov',
    'Vipul Patel',
  ];

  final List<String> reasonVisitOptions = [
    'Follow Up Visit',
    'MRI Review',
    'New Patient',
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
                                      ChoiceChips(
                                        options: ['Male', 'Female', 'Unknown'],
                                        initialChoice: 'Unknown',
                                        title: 'Choose a Gender',
                                      ),
                                      SizedBox(width: 20),
                                      FilledButton(
                                        style: ButtonStyle(
                                            backgroundColor:
                                                WidgetStateProperty.resolveWith(
                                                    (states) {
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
                                        child: Text('Search'),
                                      )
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
                  //Patient Contact Details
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
                  Row(
                    children: [
                      //Cell Number
                      Expanded(
                        child: InternationalCodeDropdown(
                          hintText: 'Cell Number',
                        ),
                      ),
                      SizedBox(
                        width: 20,
                      ),
                      //Home Number
                      Expanded(
                        child: InternationalCodeDropdown(
                          hintText: 'Home Number',
                        ),
                      ),
                      SizedBox(
                        width: 20,
                      ),
                      //Work Number
                      Expanded(
                        child: InternationalCodeDropdown(
                          hintText: 'Work Number',
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        flex: 1,
                        //Last Name
                        child: TextField(
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                              alignLabelWithHint: true,
                              contentPadding: EdgeInsets.only(left: 16),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(formBorderRadius),
                                borderSide:
                                    BorderSide(color: AppColor.formFieldColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.circular(formBorderRadius),
                                  borderSide:
                                      BorderSide(color: AppColor.brandColor)),
                              fillColor: Colors.grey.shade100,
                              filled: true,
                              labelText: 'Email ID',
                              hintText: 'name@email.com',
                              hintStyle: TextStyle(
<<<<<<< HEAD
                                color: AppColor.textColorLight,
=======
>>>>>>> b53b8750be5f1395ce1a08475193df9638392024
                                fontSize: 14,
                              ),
                              labelStyle: TextStyle(
                                fontSize: 14,
                              )),
                        ),
                      ),
                      SizedBox(width: 20),
                      Expanded(
                        child: ChoiceChips(
                          options: ['Email', 'Phone', 'Text'],
                          initialChoice: 'Phone',
                          title: 'Authorization to Contact Patient on',
                        ),
                      )
                    ],
                  ),
                  SizedBox(
                    height: 60,
                  ),

                  // Case Details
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
                        width: 20,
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
                        width: 20,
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
                    height: 60,
                  ),
                  // Case Details
                  Row(
                    children: [
                      Text(
                        "Appointment Details",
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
<<<<<<< HEAD
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: CustomDropdownWidget(
                          items: appointmentTypeOptions,
                          hintText: 'Appointment Type',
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
                        width: 20,
                      ),
                      Expanded(
                        child: CustomDropdownWidget(
                          items: providerOptions,
                          hintText: 'Provider',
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
                        width: 20,
                      ),
                      Expanded(
                        child: DatePickerField(
                          labelText: 'Date of Service',
                          firstDate: DateTime(1900),
                          lastDate: DateTime.now(),
                        ),
                      )
                    ],
                  ),
                  SizedBox(
                    height: 60,
                  ),
                  //Apointment Slots
                  Row(
                    children: [
                      Text(
                        "Appointment Details",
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
                        flex: 1,
                        child: CustomDropdownWidget(
                          items: reasonVisitOptions,
                          hintText: 'Reason of Visit',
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
                        width: 20,
                      ),
                      Expanded(
                        flex: 2,
                        child: ChoiceChips(options: [
                          '10:00 AM',
                          '11:00 AM',
                          '12:00 AM',
                          '1:00 PM',
                          '2:00 PM',
                          '3:00 PM',
                          '4:00 PM',
                          '5:00 PM',
                          '6:00 PM',
                          '7:00 PM',
                          '8:00 PM'
                        ], title: 'Appointment Slots'),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 60,
                  ),
=======
>>>>>>> b53b8750be5f1395ce1a08475193df9638392024
                  TextField(
                    keyboardType: TextInputType.multiline,
                    maxLines: 3,
                    decoration: InputDecoration(
                        alignLabelWithHint: true,
                        contentPadding: EdgeInsets.only(left: 16, top: 24),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(formBorderRadius),
                          borderSide:
                              BorderSide(color: AppColor.formFieldColor),
                        ),
                        focusedBorder: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(formBorderRadius),
                            borderSide: BorderSide(color: AppColor.brandColor)),
                        fillColor: Colors.grey.shade100,
                        filled: true,
                        labelText: 'Appointment Memo',
                        hintStyle: TextStyle(
                          fontSize: 14,
                        ),
                        labelStyle: TextStyle(
                          fontSize: 14,
                        )),
                  ),
                  Container(
                    padding: EdgeInsets.all(16),
                  )
                ],
              ),
            ),
          ),
          //Header of the sheet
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
          //Footer of the sheet
          footer: ClipRRect(
            borderRadius: BorderRadius.only(bottomLeft: Radius.circular(24)),
            child: Container(
              height: AppSize.headerHeight,
              decoration: BoxDecoration(
                gradient:
<<<<<<< HEAD
                    LinearGradient(colors: [Colors.grey.shade300, Colors.white]),
=======
                    LinearGradient(colors: [Colors.white10, Colors.white]),
>>>>>>> b53b8750be5f1395ce1a08475193df9638392024
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      // optional
                      padding: const EdgeInsets.only(bottom: 1.0),
                      decoration: BoxDecoration(
                          border: Border(
                              bottom: BorderSide(
                                  width: 1.0, color: Colors.black87))),
                      child: Text('Clear'),
                    ),
                    SizedBox(
                      width: 32,
                    ),
                    FilledButton(
                      style: ButtonStyle(
                          backgroundColor:
                              WidgetStateProperty.resolveWith((states) {
                            if (states.contains(WidgetState.hovered)) {
                              return AppColor.brandSecondaryColor;
                            }
                            return AppColor.primaryColor;
                          }),
                          padding: WidgetStatePropertyAll(EdgeInsets.symmetric(
                              horizontal: 48, vertical: 20))),
                      onPressed: () {},
                      child: Text('Save'),
                    )
                  ],
                ),
              ),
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
}
