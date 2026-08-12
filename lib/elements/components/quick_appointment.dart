import 'dart:convert';

import 'package:awesome_side_sheet/Enums/sheet_position.dart';
import 'package:awesome_side_sheet/side_sheet.dart';
import 'package:ehr_application/api_connection/api_connection.dart';
import 'package:ehr_application/elements/ui_components/app_loading.dart';
import 'package:ehr_application/elements/ui_components/section_divider.dart';
import 'package:ehr_application/elements/ui_components/custom_datepicker_field.dart';
import 'package:ehr_application/elements/ui_components/custom_dropdown.dart';
import 'package:ehr_application/elements/ui_components/phone_number_field.dart';
import 'package:ehr_application/elements/ui_components/profile_pic_upload.dart';
import 'package:ehr_application/variables/constants.dart';
import 'package:ehr_application/elements/ui_components/choice_chips.dart';
import 'package:figma_squircle_updated/figma_squircle.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:http/http.dart' as http;
import 'package:toastification/toastification.dart';

class QuickAppointment extends StatefulWidget {
  const QuickAppointment({super.key});

  @override
  State<QuickAppointment> createState() => _QuickAppointmentState();
}

class _QuickAppointmentState extends State<QuickAppointment> {
  final TextEditingController _patientFirstNameController = TextEditingController();
  final TextEditingController _patientLastNameController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _patientCellNumController = TextEditingController();
  final TextEditingController _patientHomeNumController = TextEditingController();
  final TextEditingController _patientWorkNumController = TextEditingController();
  final TextEditingController _patientEmailController = TextEditingController();
  final TextEditingController _dateOfIncidentController = TextEditingController();
  final TextEditingController _appointmentDateController = TextEditingController();
  final TextEditingController _appointmentMemoController = TextEditingController();

  String _selectedGender = 'Unknown';
  String _selectedAuth = 'Phone';
  String? _selectedAppointmentTime;
  String? _selectedCaseType;
  String? _selectedIncidentType;
  String? _selectedAppointmentType;
  String? _selectedProvider;
  String? _selectedReasonOfVisit;

  Future<void> _submitAppointment() async {
    try {
      final response = await http.post(
        Uri.parse(API.patientAppointment),
        body: {
          'patient_first_name': _patientFirstNameController.text.trim(),
          'patient_last_name': _patientLastNameController.text.trim(),
          'patient_dob': _dobController.text.trim(),
          'patient_gender': _selectedGender,
          'patient_cell_num': _patientCellNumController.text.trim(),
          'patient_home_num': _patientHomeNumController.text.trim(),
          'patient_work_num': _patientWorkNumController.text.trim(),
          'patient_email': _patientEmailController.text.trim(),
          'patient_auth': _selectedAuth,
          'case_type': _selectedCaseType ?? '',
          'incident_type': _selectedIncidentType ?? '',
          'date_of_incident': _dateOfIncidentController.text.trim(),
          'appointment_type': _selectedAppointmentType ?? '',
          'provider_name': _selectedProvider ?? '',
          'appointment_date': _appointmentDateController.text.trim(),
          'reason_of_visit': _selectedReasonOfVisit ?? '',
          'appointment_time': _selectedAppointmentTime ?? '',
          'appointment_memo': _appointmentMemoController.text.trim(),
        },
      );

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (result['success']) {
          final patientName = '${_patientFirstNameController.text.trim()} ${_patientLastNameController.text.trim()}';
          final appointmentDate = _appointmentDateController.text.trim();
          final appointmentTime = _selectedAppointmentTime;
          toastification.show(
            // ignore: use_build_context_synchronously
            context: context,
            type: ToastificationType.success,
            style: ToastificationStyle.flatColored,
            title: Text("Appointment Created"),
            description: RichText(
              text: TextSpan(
                // ignore: use_build_context_synchronously
                style: DefaultTextStyle.of(context).style,
                children: [
                  const TextSpan(text: "Appointment for "),
                  TextSpan(text: patientName, style: const TextStyle(fontWeight: FontWeight.bold)),
                  const TextSpan(text: " scheduled on "),
                  TextSpan(text: appointmentDate, style: const TextStyle(fontWeight: FontWeight.bold)),
                  const TextSpan(text: " at "),
                  TextSpan(text: appointmentTime, style: const TextStyle(fontWeight: FontWeight.bold)),
                  const TextSpan(text: "."),
                ],
              ),
            ),
            alignment: Alignment.topRight,
            autoCloseDuration: const Duration(seconds: 4),
            animationBuilder: (context, animation, alignment, child) {
              return ScaleTransition(scale: animation, child: child);
            },
            borderRadius: SmoothBorderRadius.all(SmoothRadius(cornerRadius: 20, cornerSmoothing: .6)),
            closeOnClick: true,
            pauseOnHover: true,
            applyBlurEffect: true,
          );
        } else {
          // ignore: use_build_context_synchronously
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to create appointment.')),
          );
        }
      } else {
        // ignore: use_build_context_synchronously
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${response.reasonPhrase}')),
        );
      }
    } catch (error) {
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('An error occurred: $error')),
      );
    }
  }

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

    return IconButton(
        style: primaryTheme.iconButtonTheme.style,
        padding: EdgeInsets.all(8),
        constraints: BoxConstraints(maxWidth: 48, maxHeight: 48),
        onPressed: () {
          aweSideSheet(
            transitionDuration: Duration(milliseconds: 300),
            context: context,
            sheetPosition: SheetPosition.right,
            safeAreaTop: true,
            showCloseButton: true,
            showBackButton: false,
            showHeaderDivider: true,
            sheetWidth: sheetWidth, //Width of the Sheet, defined in the variable above.
            confirmButtonBgColor: Colors.green,
            confirmButtonTextColor: Colors.white,
            borderRadius: 20,
            body: FutureBuilder(
              // Simulate a short delay to load the content
              future: Future.delayed(Duration(milliseconds: 300)),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  // Show a loader while waiting
                  return AppLoading();
                }
                // Load the main content after the delay
                return _buildSideSheetContent();
              },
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
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          SvgPicture.asset(
                            'assets/icons/calendar-plus.svg',
                            colorFilter: ColorFilter.mode(AppColor.textColorDark, BlendMode.srcIn),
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
                      IconButton(onPressed: () => Navigator.pop(context), icon: Icon(Icons.close))
                    ],
                  ),
                ),
              ),
            ),
            //Footer of the sheet
            footer: ClipRRect(
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(24),
              ),
              child: Container(
                height: AppSize.headerHeight,
                decoration: BoxDecoration(color: Colors.grey.shade200, border: Border(top: BorderSide(color: Colors.grey.shade300))),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: Container(
                          // optional
                          padding: const EdgeInsets.only(bottom: 1.0),
                          decoration: BoxDecoration(border: Border(bottom: BorderSide(width: 1.0, color: Colors.black87))),
                          child: Text('Clear'),
                        ),
                      ),
                      SizedBox(
                        width: 32,
                      ),
                      FilledButton(
                        style: ButtonStyle(
                            backgroundColor: WidgetStateProperty.resolveWith((states) {
                              if (states.contains(WidgetState.hovered)) {
                                return AppColor.primaryColor;
                              }
                              return AppColor.primaryColor;
                            }),
                            padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 48, vertical: 20))),
                        onPressed: () {
                          _submitAppointment();
                          Navigator.pop(context);
                        },
                        child: Text('Save'),
                      )
                    ],
                  ),
                ),
              ),
            ),
          );
        },
        iconSize: 20,
        icon: Icon(IconsaxPlusLinear.calendar_add));
  }

  Widget _buildSideSheetContent() {
    final double formBorderRadius = 12;

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, 24, 32, 24),
        child: Form(
          child: Column(
            children: [
              SectionDivider(
                sectionTitle: 'Patient Details',
              ),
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
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              //First Name
                              child: TextFormField(
                                autofocus: true,
                                controller: _patientFirstNameController,
                                decoration: InputDecoration(
                                  alignLabelWithHint: true,
                                  contentPadding: EdgeInsets.only(left: 16),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(formBorderRadius),
                                    borderSide: BorderSide(
                                      color: AppColor.formFieldColor,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      formBorderRadius,
                                    ),
                                    borderSide: BorderSide(
                                      color: AppColor.brandColor,
                                    ),
                                  ),
                                  fillColor: Colors.grey.shade100,
                                  filled: true,
                                  label: RichText(
                                    text: TextSpan(
                                      text: 'First Name',
                                      style: TextStyle(
                                        fontFamily: 'DMSans'
                                      ),
                                      children: [TextSpan(text: ' *', style: TextStyle(color: Colors.red))],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 20),
                            Expanded(
                              //Last Name
                              child: TextFormField(
                                controller: _patientLastNameController,
                                decoration: InputDecoration(
                                  alignLabelWithHint: true,
                                  contentPadding: EdgeInsets.only(left: 16),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(formBorderRadius),
                                    borderSide: BorderSide(color: AppColor.formFieldColor),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(formBorderRadius), borderSide: BorderSide(color: AppColor.brandColor)),
                                  fillColor: Colors.grey.shade100,
                                  filled: true,
                                  label: RichText(
                                    text: TextSpan(
                                      style: TextStyle(
                                        fontFamily: 'DMSans'
                                      ),
                                      text: 'Last Name',
                                      children: [TextSpan(text: ' *', style: TextStyle(color: Colors.red))],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 20),
                            Expanded(
                              child: DatePickerField(
                                key: ValueKey("dob"),
                                requiredField: true,
                                labelText: 'Date of Birth',
                                firstDate: DateTime(1900),
                                lastDate: DateTime.now(),
                                controller: _dobController,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(
                          height: 16,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            ChoiceChips(
                              key: ValueKey("gender"),
                              options: ['Male', 'Female', 'Unknown'],
                              initialChoice: 'Unknown',
                              title: 'Choose a Gender',
                              onSelected: (selected) {
                                setState(() {
                                  _selectedGender = selected;
                                });
                              },
                            ),
                            SizedBox(width: 20),
                            FilledButton(
                              style: ButtonStyle(
                                  backgroundColor: WidgetStateProperty.resolveWith((states) {
                                    if (states.contains(WidgetState.hovered)) {
                                      return AppColor.brandSecondaryColor;
                                    }
                                    return AppColor.primaryColor;
                                  }),
                                  padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 48, vertical: 20))),
                              onPressed: () {},
                              child: Text('Search'),
                            )
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 60,
              ),
              //Patient Contact Details
              SectionDivider(sectionTitle: 'Patient Contact Details'),
              Row(
                children: [
                  //Cell Number
                  Expanded(
                    child: InternationalCodeDropdown(
                      controller: _patientCellNumController,
                      hintText: 'Cell Number',
                    ),
                  ),
                  SizedBox(
                    width: 20,
                  ),
                  //Home Number
                  Expanded(
                    child: InternationalCodeDropdown(
                      controller: _patientHomeNumController,
                      hintText: 'Home Number',
                    ),
                  ),
                  SizedBox(
                    width: 20,
                  ),
                  //Work Number
                  Expanded(
                    child: InternationalCodeDropdown(
                      controller: _patientWorkNumController,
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
                    child: TextFormField(
                      controller: _patientEmailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        alignLabelWithHint: true,
                        contentPadding: EdgeInsets.only(left: 16),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(formBorderRadius),
                          borderSide: BorderSide(color: AppColor.formFieldColor),
                        ),
                        focusedBorder:
                            OutlineInputBorder(borderRadius: BorderRadius.circular(formBorderRadius), borderSide: BorderSide(color: AppColor.brandColor)),
                        fillColor: Colors.grey.shade100,
                        filled: true,
                        labelText: 'Email ID',
                        hintText: 'name@email.com',
                        hintStyle: TextStyle(
                          color: AppColor.textColorLight,
                          fontSize: 14,
                        ),
                        labelStyle: TextStyle(
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 20),
                  Expanded(
                    child: ChoiceChips(
                      key: ValueKey("Authorization"),
                      onSelected: (selected) {
                        setState(() {
                          _selectedAuth = selected;
                        });
                      },
                      options: ['Email', 'Phone', 'Text'],
                      initialChoice: 'Phone',
                      title: 'Authorization to Contact Patient on',
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 60,
              ),

              // Case Details
              SectionDivider(sectionTitle: 'Case Details'),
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
                      controller: _dateOfIncidentController,
                    ),
                  )
                ],
              ),
              SizedBox(
                height: 60,
              ),
              // Case Details
              SectionDivider(sectionTitle: 'Book Appointment'),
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
                            _selectedAppointmentType = value;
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
                            _selectedProvider = value;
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
                      controller: _appointmentDateController,
                      labelText: 'Date of Appointment',
                      firstDate: DateTime(1900),
                      lastDate: DateTime(DateTime.now().year + 1),
                    ),
                  ),
                  SizedBox(
                    width: 20,
                  ),
                  Expanded(
                    //flex: 1,
                    child: CustomDropdownWidget(
                      items: reasonVisitOptions,
                      hintText: 'Reason of Visit',
                      onChanged: (value) {
                        setState(
                          () {
                            _selectedReasonOfVisit = value;
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 20,
              ),
              //Apointment Slots
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: ChoiceChips(
                        key: ValueKey("AppointmentTime"),
                        initialChoice: '',
                        onSelected: (selected) {
                          setState(() {
                            _selectedAppointmentTime = selected;
                          });
                        },
                        options: ['10:00 AM', '11:00 AM', '12:00 AM', '1:00 PM', '2:00 PM', '3:00 PM', '4:00 PM', '5:00 PM', '6:00 PM', '7:00 PM', '8:00 PM'],
                        title: 'Choose the appointment time'),
                  ),
                ],
              ),
              SizedBox(
                height: 60,
              ),
              TextFormField(
                controller: _appointmentMemoController,
                keyboardType: TextInputType.multiline,
                maxLines: 3,
                decoration: InputDecoration(
                  alignLabelWithHint: true,
                  contentPadding: EdgeInsets.only(left: 16, top: 24),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(formBorderRadius),
                    borderSide: BorderSide(color: AppColor.formFieldColor),
                  ),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(formBorderRadius), borderSide: BorderSide(color: AppColor.brandColor)),
                  fillColor: Colors.grey.shade100,
                  filled: true,
                  labelText: 'Appointment Memo',
                  hintStyle: TextStyle(
                    fontSize: 14,
                  ),
                  labelStyle: TextStyle(
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
