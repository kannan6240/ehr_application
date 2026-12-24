import 'dart:convert';

import 'package:awesome_side_sheet/Enums/sheet_position.dart';
import 'package:awesome_side_sheet/side_sheet.dart';
import 'package:ehr_application/api_connection/api_connection.dart';
import 'package:ehr_application/api_connection/appointment_events.dart';
import 'package:ehr_application/elements/ui_components/app_loading.dart';
import 'package:ehr_application/elements/ui_components/section_divider.dart';
import 'package:ehr_application/elements/ui_components/custom_datepicker_field.dart';
import 'package:ehr_application/elements/ui_components/custom_dropdown.dart';
import 'package:ehr_application/elements/ui_components/phone_number_field.dart';
import 'package:ehr_application/elements/ui_components/profile_pic_upload.dart';
import 'package:ehr_application/variables/constants.dart';
import 'package:ehr_application/elements/ui_components/choice_chips.dart';
import 'package:figma_squircle_updated/figma_squircle.dart';
// ignore: deprecated_member_use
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
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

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

  final ValueNotifier<bool> _isSubmittingNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<int> _formResetCounter = ValueNotifier<int>(0);
  final ValueNotifier<({String message, bool isError})?> _panelBannerNotifier = ValueNotifier<({String message, bool isError})?>(null);

  String _selectedGender = 'Unknown';
  String _selectedAuth = 'Phone';
  String? _selectedAppointmentTime;
  String? _selectedCaseType;
  String? _selectedIncidentType;
  String? _selectedAppointmentType;
  String? _selectedProvider;
  String? _selectedReasonOfVisit;

  @override
  void dispose() {
    _patientFirstNameController.dispose();
    _patientLastNameController.dispose();
    _dobController.dispose();
    _patientCellNumController.dispose();
    _patientHomeNumController.dispose();
    _patientWorkNumController.dispose();
    _patientEmailController.dispose();
    _dateOfIncidentController.dispose();
    _appointmentDateController.dispose();
    _appointmentMemoController.dispose();
    _isSubmittingNotifier.dispose();
    _formResetCounter.dispose();
    _panelBannerNotifier.dispose();
    super.dispose();
  }

  void _showPanelMessage(String message, {bool isError = true}) {
    _panelBannerNotifier.value = (message: message, isError: isError);
  }

  void _clearPanelMessage() {
    _panelBannerNotifier.value = null;
  }

  void _clearForm() {
    _clearPanelMessage();
    _patientFirstNameController.clear();
    _patientLastNameController.clear();
    _dobController.clear();
    _patientCellNumController.clear();
    _patientHomeNumController.clear();
    _patientWorkNumController.clear();
    _patientEmailController.clear();
    _dateOfIncidentController.clear();
    _appointmentDateController.clear();
    _appointmentMemoController.clear();

    _selectedGender = 'Unknown';
    _selectedAuth = 'Phone';
    _selectedAppointmentTime = null;
    _selectedCaseType = null;
    _selectedIncidentType = null;
    _selectedAppointmentType = null;
    _selectedProvider = null;
    _selectedReasonOfVisit = null;

    _formResetCounter.value++;
  }

  String _formatPhoneDigits(String number) {
    final digits = number.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 10) {
      return digits.substring(digits.length - 10);
    }
    return digits;
  }

  String _to24HourTime(String displayTime) {
    final trimmed = displayTime.trim().toUpperCase();
    if (trimmed.isEmpty) return '';

    final match = RegExp(r'^(\d{1,2}):(\d{2})\s*(AM|PM)$').firstMatch(trimmed);
    if (match == null) return displayTime;

    var hour = int.parse(match.group(1)!);
    final minute = match.group(2)!;
    final period = match.group(3)!;

    if (period == 'PM' && hour < 12) {
      hour += 12;
    } else if (period == 'AM' && hour == 12) {
      hour = 0;
    }

    return '${hour.toString().padLeft(2, '0')}:$minute:00';
  }

  Map<String, dynamic>? _tryDecodeResponseJson(String body) {
    final trimmed = body.trim();
    if (trimmed.isEmpty) return null;
    try {
      final decoded = jsonDecode(trimmed);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {
      final start = trimmed.indexOf('{');
      final end = trimmed.lastIndexOf('}');
      if (start != -1 && end > start) {
        try {
          final decoded = jsonDecode(trimmed.substring(start, end + 1));
          if (decoded is Map) return Map<String, dynamic>.from(decoded);
        } catch (_) {}
      }
    }
    return null;
  }

  String _stripHtmlTags(String raw) {
    return raw.replaceAll(RegExp(r'<[^>]*>'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  Future<void> _searchExistingPatient() async {
    _clearPanelMessage();
    final first = _patientFirstNameController.text.trim().toLowerCase();
    final last = _patientLastNameController.text.trim().toLowerCase();

    if (first.isEmpty && last.isEmpty) {
      _showPanelMessage('Enter first or last name to search existing patients.');
      return;
    }

    try {
      final response = await http.get(Uri.parse(API.patientAppointment));
      if (!mounted) return;
      if (response.statusCode != 200) {
        _showPanelMessage('Search failed (${response.statusCode}).');
        return;
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map || decoded['appointments'] is! List) return;

      final List<dynamic> list = decoded['appointments'] as List<dynamic>;
      final match = list.cast<Map>().where((item) {
        final f = (item['patient_first_name'] ?? '').toString().trim().toLowerCase();
        final l = (item['patient_last_name'] ?? '').toString().trim().toLowerCase();
        return (first.isEmpty || f.contains(first)) && (last.isEmpty || l.contains(last));
      }).toList();

      if (match.isEmpty) {
        _showPanelMessage('No matching patient record found.');
        return;
      }

      final p = match.first;
      _patientFirstNameController.text = (p['patient_first_name'] ?? '').toString();
      _patientLastNameController.text = (p['patient_last_name'] ?? '').toString();
      _dobController.text = (p['patient_dob'] ?? '').toString();
      _patientCellNumController.text = (p['patient_cell_num'] ?? '').toString();
      _patientHomeNumController.text = (p['patient_home_num'] ?? '').toString();
      _patientWorkNumController.text = (p['patient_work_num'] ?? '').toString();
      _patientEmailController.text = (p['patient_email'] ?? '').toString();

      _showPanelMessage(
        'Loaded patient ${_patientFirstNameController.text} ${_patientLastNameController.text}.',
        isError: false,
      );
    } catch (e) {
      if (!mounted) return;
      _showPanelMessage('Search error: $e');
    }
  }

  Future<bool> _submitAppointment() async {
    if (_isSubmittingNotifier.value) return false;
    _clearPanelMessage();

    final isFormValid = _formKey.currentState?.validate() ?? false;
    if (!isFormValid) {
      _showPanelMessage('Please fill in all required fields.');
      return false;
    }

    _isSubmittingNotifier.value = true;

    try {
      final response = await http.post(
        Uri.parse(API.patientAppointment),
        body: {
          'patient_first_name': _patientFirstNameController.text.trim(),
          'patient_last_name': _patientLastNameController.text.trim(),
          'patient_dob': _dobController.text.trim(),
          'patient_gender': _selectedGender,
          'patient_cell_num': _formatPhoneDigits(_patientCellNumController.text),
          'patient_home_num': _formatPhoneDigits(_patientHomeNumController.text),
          'patient_work_num': _formatPhoneDigits(_patientWorkNumController.text),
          'patient_email': _patientEmailController.text.trim(),
          'patient_auth': _selectedAuth,
          'case_type': _selectedCaseType ?? '',
          'incident_type': _selectedIncidentType ?? '',
          'date_of_incident': _dateOfIncidentController.text.trim(),
          'appointment_type': _selectedAppointmentType ?? '',
          'provider_name': _selectedProvider ?? '',
          'appointment_date': _appointmentDateController.text.trim(),
          'reason_of_visit': _selectedReasonOfVisit ?? '',
          'appointment_time': _to24HourTime(_selectedAppointmentTime ?? ''),
          'appointment_memo': _appointmentMemoController.text.trim(),
        },
      );

      if (!mounted) return false;

      debugPrint('STATUS CODE: ${response.statusCode}');
      debugPrint('API RESPONSE: ${response.body}');

      if (response.statusCode == 200) {
        final result = _tryDecodeResponseJson(response.body);
        if (result == null) {
          final readableError = _stripHtmlTags(response.body);
          _showPanelMessage(
            readableError.isEmpty ? 'Server returned an empty or invalid response.' : 'Server error: $readableError',
          );
          return false;
        }
        if (result['success'] == true) {
          final patientName = '${_patientFirstNameController.text.trim()} ${_patientLastNameController.text.trim()}';
          final appointmentDate = _appointmentDateController.text.trim();
          final appointmentTime = _selectedAppointmentTime ?? '';
          toastification.show(
            context: context,
            type: ToastificationType.success,
            style: ToastificationStyle.flatColored,
            title: const Text("Appointment Created"),
            description: RichText(
              text: TextSpan(
                style: DefaultTextStyle.of(context).style,
                children: [
                  const TextSpan(text: "Appointment for "),
                  TextSpan(
                    text: patientName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  if (appointmentDate.isNotEmpty) ...[
                    const TextSpan(text: " scheduled on "),
                    TextSpan(
                      text: appointmentDate,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                  if (appointmentTime.isNotEmpty) ...[
                    const TextSpan(text: " at "),
                    TextSpan(
                      text: appointmentTime,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                  const TextSpan(text: "."),
                ],
              ),
            ),
            alignment: Alignment.topRight,
            autoCloseDuration: const Duration(seconds: 4),
            animationDuration: const Duration(milliseconds: 650),
            animationBuilder: (context, animation, alignment, child) {
              return FadeTransition(opacity: animation, child: child);
            },
            borderRadius: SmoothBorderRadius.all(
              SmoothRadius(cornerRadius: 20, cornerSmoothing: .6),
            ),
            closeOnClick: true,
            pauseOnHover: true,
            applyBlurEffect: true,
          );
          _clearForm();
          AppointmentEvents.notifyChanged();
          return true;
        } else {
          final msg = result['message']?.toString() ?? 'Failed to create appointment.';
          _showPanelMessage(msg);
        }
      } else {
        _showPanelMessage('Server error (${response.statusCode}): ${response.reasonPhrase}');
      }
    } catch (error) {
      if (!mounted) return false;
      _showPanelMessage('An error occurred: $error');
    } finally {
      _isSubmittingNotifier.value = false;
    }

    return false;
  }

  final List<String> caseTypeOptions = [
    'Workers Compensation',
    'Personal Injury',
    'Private Insurance',
    'Medicare',
    'Self Pay',
  ];

  final List<String> incidentTypeOptions = [
    'Work Injury',
    'Motor Vehicle Accident',
    'Slip and Fall',
    'Sports Injury',
    'Other',
  ];

  final List<String> appointmentTypeOptions = [
    'NP',
    'FUP',
    'IE',
    'TEL',
    'WC',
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
    final sheetWidth = (MediaQuery.of(context).size.width * .7).clamp(360.0, 1100.0);

    return IconButton(
      style: primaryTheme.iconButtonTheme.style,
      padding: const EdgeInsets.all(8),
      constraints: const BoxConstraints(maxWidth: 48, maxHeight: 48),
      onPressed: () {
        _clearPanelMessage();
        aweSideSheet(
          transitionDuration: const Duration(milliseconds: 300),
          context: context,
          sheetPosition: SheetPosition.right,
          safeAreaTop: true,
          showCloseButton: true,
          showBackButton: false,
          showHeaderDivider: true,
          sheetWidth: sheetWidth,
          confirmButtonBgColor: Colors.green,
          confirmButtonTextColor: Colors.white,
          borderRadius: 20,
          body: FutureBuilder(
            future: Future.delayed(const Duration(milliseconds: 300)),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const AppLoading();
              }
              return Column(
                children: [
                  _buildPanelBanner(),
                  Expanded(
                    child: ValueListenableBuilder<int>(
                      valueListenable: _formResetCounter,
                      builder: (context, resetCount, _) {
                        return _buildSideSheetContent(resetCount);
                      },
                    ),
                  ),
                ],
              );
            },
          ),
          header: ClipRRect(
            borderRadius: const BorderRadius.only(topLeft: Radius.circular(24)),
            child: Container(
              height: AppSize.headerHeight,
              color: AppColor.secondaryColor,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        SvgPicture.asset(
                          'assets/icons/calendar-plus.svg',
                          colorFilter: const ColorFilter.mode(
                            AppColor.textColorDark,
                            BlendMode.srcIn,
                          ),
                          width: 18,
                          height: 18,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Quick Appointment',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
            ),
          ),
          footer: ClipRRect(
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(24),
            ),
            child: Container(
              height: AppSize.headerHeight,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                border: Border(
                  top: BorderSide(color: Colors.grey.shade300),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    GestureDetector(
                      onTap: _clearForm,
                      child: Container(
                        padding: const EdgeInsets.only(bottom: 1.0),
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              width: 1.0,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        child: const Text('Clear'),
                      ),
                    ),
                    const SizedBox(width: 32),
                    ValueListenableBuilder<bool>(
                      valueListenable: _isSubmittingNotifier,
                      builder: (sheetContext, isSubmitting, _) {
                        return FilledButton(
                          style: const ButtonStyle(
                            backgroundColor: WidgetStatePropertyAll(
                              AppColor.primaryColor,
                            ),
                            padding: WidgetStatePropertyAll(
                              EdgeInsets.symmetric(
                                horizontal: 48,
                                vertical: 20,
                              ),
                            ),
                          ),
                          onPressed: isSubmitting
                              ? null
                              : () async {
                                  final ok = await _submitAppointment();
                                  if (ok && sheetContext.mounted) {
                                    Navigator.pop(sheetContext);
                                  }
                                },
                          child: isSubmitting
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Save'),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      iconSize: 20,
      icon: const Icon(IconsaxPlusLinear.calendar_add),
    );
  }

  Widget _buildPanelBanner() {
    return ValueListenableBuilder<({String message, bool isError})?>(
      valueListenable: _panelBannerNotifier,
      builder: (context, banner, _) {
        if (banner == null) {
          return const SizedBox.shrink();
        }

        final isError = banner.isError;
        final bgColor = isError ? Colors.red.shade50 : Colors.green.shade50;
        final borderColor = isError ? Colors.red.shade300 : Colors.green.shade300;
        final accentColor = isError ? Colors.red.shade700 : Colors.green.shade700;

        return Container(
          width: double.infinity,
          margin: const EdgeInsets.fromLTRB(24, 16, 32, 0),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: bgColor,
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(
                  isError ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded,
                  color: accentColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 120),
                  child: SingleChildScrollView(
                    child: SelectableText(
                      banner.message,
                      style: TextStyle(
                        color: accentColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(
                  minWidth: 28,
                  minHeight: 28,
                ),
                iconSize: 18,
                color: accentColor,
                tooltip: 'Dismiss',
                onPressed: _clearPanelMessage,
                icon: const Icon(Icons.close),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSideSheetContent(int resetCount) {
    const double formBorderRadius = 12;

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 32, 24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SectionDivider(
                sectionTitle: 'Patient Details',
              ),
              LayoutBuilder(
                builder: (context, constraints) {
                  final isNarrow = constraints.maxWidth < 720;
                  final fieldsSection = Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              autofocus: true,
                              controller: _patientFirstNameController,
                              validator: (val) => (val == null || val.trim().isEmpty) ? 'First Name is required' : null,
                              decoration: InputDecoration(
                                alignLabelWithHint: true,
                                contentPadding: const EdgeInsets.only(left: 16),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(formBorderRadius),
                                  borderSide: const BorderSide(
                                    color: AppColor.formFieldColor,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(formBorderRadius),
                                  borderSide: const BorderSide(
                                    color: AppColor.brandColor,
                                  ),
                                ),
                                errorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(formBorderRadius),
                                  borderSide: const BorderSide(color: Colors.red),
                                ),
                                focusedErrorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(formBorderRadius),
                                  borderSide: const BorderSide(color: Colors.red),
                                ),
                                fillColor: Colors.grey.shade100,
                                filled: true,
                                label: RichText(
                                  text: const TextSpan(
                                    text: 'First Name',
                                    style: TextStyle(
                                      fontFamily: 'DMSans',
                                      color: AppColor.textColorDark,
                                      fontSize: 14,
                                    ),
                                    children: [
                                      TextSpan(
                                        text: ' *',
                                        style: TextStyle(color: Colors.red),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: TextFormField(
                              controller: _patientLastNameController,
                              validator: (val) => (val == null || val.trim().isEmpty) ? 'Last Name is required' : null,
                              decoration: InputDecoration(
                                alignLabelWithHint: true,
                                contentPadding: const EdgeInsets.only(left: 16),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(formBorderRadius),
                                  borderSide: const BorderSide(
                                    color: AppColor.formFieldColor,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(formBorderRadius),
                                  borderSide: const BorderSide(
                                    color: AppColor.brandColor,
                                  ),
                                ),
                                errorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(formBorderRadius),
                                  borderSide: const BorderSide(color: Colors.red),
                                ),
                                focusedErrorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(formBorderRadius),
                                  borderSide: const BorderSide(color: Colors.red),
                                ),
                                fillColor: Colors.grey.shade100,
                                filled: true,
                                label: RichText(
                                  text: const TextSpan(
                                    style: TextStyle(
                                      fontFamily: 'DMSans',
                                      color: AppColor.textColorDark,
                                      fontSize: 14,
                                    ),
                                    text: 'Last Name',
                                    children: [
                                      TextSpan(
                                        text: ' *',
                                        style: TextStyle(color: Colors.red),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: DatePickerField(
                              key: ValueKey("dob_$resetCount"),
                              requiredField: true,
                              labelText: 'Date of Birth',
                              firstDate: DateTime(1900),
                              lastDate: DateTime.now(),
                              controller: _dobController,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Flexible(
                            child: ChoiceChips(
                              key: ValueKey("gender_$resetCount"),
                              options: const ['Male', 'Female', 'Unknown'],
                              initialChoice: 'Unknown',
                              title: 'Choose a Gender',
                              onSelected: (selected) {
                                _selectedGender = selected;
                              },
                            ),
                          ),
                          const SizedBox(width: 20),
                          FilledButton(
                            style: ButtonStyle(
                              backgroundColor: WidgetStateProperty.resolveWith(
                                (states) {
                                  if (states.contains(WidgetState.hovered)) {
                                    return AppColor.brandSecondaryColor;
                                  }
                                  return AppColor.primaryColor;
                                },
                              ),
                              padding: const WidgetStatePropertyAll(
                                EdgeInsets.symmetric(
                                  horizontal: 48,
                                  vertical: 20,
                                ),
                              ),
                            ),
                            onPressed: _searchExistingPatient,
                            child: const Text('Search'),
                          ),
                        ],
                      ),
                    ],
                  );

                  if (isNarrow) {
                    return Column(
                      children: [
                        const HoverProfileImage(),
                        const SizedBox(height: 24),
                        fieldsSection,
                      ],
                    );
                  }

                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const HoverProfileImage(),
                      const SizedBox(width: 32),
                      const SizedBox(
                        height: 90,
                        child: VerticalDivider(
                          width: 1,
                          thickness: 1,
                          color: AppColor.uiLightGrey,
                        ),
                      ),
                      const SizedBox(width: 32),
                      Expanded(child: fieldsSection),
                    ],
                  );
                },
              ),
              const SizedBox(height: 60),
              // Patient Contact Details
              const SectionDivider(sectionTitle: 'Patient Contact Details'),
              FormField<String>(
                key: ValueKey("phones_$resetCount"),
                initialValue: '',
                validator: (_) {
                  final hasPhone = _formatPhoneDigits(_patientCellNumController.text).isNotEmpty ||
                      _formatPhoneDigits(_patientHomeNumController.text).isNotEmpty ||
                      _formatPhoneDigits(_patientWorkNumController.text).isNotEmpty;
                  if (!hasPhone) {
                    return 'Phone number (at least 1 of Cell, Home, or Work) is required';
                  }
                  return null;
                },
                builder: (phoneField) {
                  void syncPhones(String _) {
                    phoneField.didChange(
                      '${_patientCellNumController.text}|${_patientHomeNumController.text}|${_patientWorkNumController.text}',
                    );
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: InternationalCodeDropdown(
                              key: ValueKey("cell_$resetCount"),
                              controller: _patientCellNumController,
                              onNumberChanged: syncPhones,
                              hintText: 'Cell Number',
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: InternationalCodeDropdown(
                              key: ValueKey("home_$resetCount"),
                              controller: _patientHomeNumController,
                              onNumberChanged: syncPhones,
                              hintText: 'Home Number',
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: InternationalCodeDropdown(
                              key: ValueKey("work_$resetCount"),
                              controller: _patientWorkNumController,
                              onNumberChanged: syncPhones,
                              hintText: 'Work Number',
                            ),
                          ),
                        ],
                      ),
                      if (phoneField.hasError && phoneField.errorText != null)
                        Padding(
                          padding: const EdgeInsets.only(left: 16, top: 8),
                          child: Text(
                            phoneField.errorText!,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                              fontSize: 12,
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    flex: 1,
                    child: TextFormField(
                      controller: _patientEmailController,
                      keyboardType: TextInputType.emailAddress,
                      validator: (val) {
                        final email = val?.trim() ?? '';
                        if (email.isEmpty) {
                          return 'Email ID is required';
                        }
                        if (!RegExp(r'^[\w\.\+\-]+@[\w\-]+\.[a-zA-Z]{2,}$').hasMatch(email)) {
                          return 'Please enter a valid Email ID';
                        }
                        return null;
                      },
                      decoration: InputDecoration(
                        alignLabelWithHint: true,
                        contentPadding: const EdgeInsets.only(left: 16),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(formBorderRadius),
                          borderSide: const BorderSide(
                            color: AppColor.formFieldColor,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(formBorderRadius),
                          borderSide: const BorderSide(
                            color: AppColor.brandColor,
                          ),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(formBorderRadius),
                          borderSide: const BorderSide(color: Colors.red),
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(formBorderRadius),
                          borderSide: const BorderSide(color: Colors.red),
                        ),
                        fillColor: Colors.grey.shade100,
                        filled: true,
                        label: RichText(
                          text: const TextSpan(
                            text: 'Email ID',
                            style: TextStyle(
                              fontFamily: 'DMSans',
                              color: AppColor.textColorDark,
                              fontSize: 14,
                            ),
                            children: [
                              TextSpan(
                                text: ' *',
                                style: TextStyle(color: Colors.red),
                              ),
                            ],
                          ),
                        ),
                        hintText: 'name@email.com',
                        hintStyle: const TextStyle(
                          color: AppColor.textColorLight,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: ChoiceChips(
                      key: ValueKey("Authorization_$resetCount"),
                      onSelected: (selected) {
                        _selectedAuth = selected;
                      },
                      options: const ['Email', 'Phone', 'Work'],
                      initialChoice: 'Phone',
                      title: 'Authorization to Contact Patient on',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 60),
              // Case Details
              const SectionDivider(sectionTitle: 'Case Details'),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: CustomDropdownWidget(
                      key: ValueKey("caseType_$resetCount"),
                      items: caseTypeOptions,
                      hintText: 'Case Type',
                      requiredField: true,
                      onChanged: (value) {
                        _selectedCaseType = value;
                      },
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: CustomDropdownWidget(
                      key: ValueKey("incidentType_$resetCount"),
                      items: incidentTypeOptions,
                      hintText: 'Incident Type',
                      requiredField: true,
                      onChanged: (value) {
                        _selectedIncidentType = value;
                      },
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: DatePickerField(
                      key: ValueKey("incidentDate_$resetCount"),
                      requiredField: true,
                      labelText: 'Date of Incident',
                      firstDate: DateTime(1900),
                      lastDate: DateTime.now(),
                      controller: _dateOfIncidentController,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 60),
              // Book Appointment
              const SectionDivider(sectionTitle: 'Book Appointment'),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: CustomDropdownWidget(
                      key: ValueKey("aptType_$resetCount"),
                      items: appointmentTypeOptions,
                      hintText: 'Appointment Type',
                      requiredField: true,
                      onChanged: (value) {
                        _selectedAppointmentType = value;
                      },
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: CustomDropdownWidget(
                      key: ValueKey("provider_$resetCount"),
                      items: providerOptions,
                      hintText: 'Provider',
                      requiredField: true,
                      onChanged: (value) {
                        _selectedProvider = value;
                      },
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: DatePickerField(
                      key: ValueKey("aptDate_$resetCount"),
                      requiredField: true,
                      controller: _appointmentDateController,
                      labelText: 'Date of Appointment',
                      firstDate: DateTime(1900),
                      lastDate: DateTime(DateTime.now().year + 1),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: CustomDropdownWidget(
                      key: ValueKey("reason_$resetCount"),
                      items: reasonVisitOptions,
                      hintText: 'Reason of Visit',
                      requiredField: true,
                      onChanged: (value) {
                        _selectedReasonOfVisit = value;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: ChoiceChips(
                      key: ValueKey("AppointmentTime_$resetCount"),
                      initialChoice: '',
                      requiredField: true,
                      errorLabel: 'Appointment Time',
                      onSelected: (selected) {
                        _selectedAppointmentTime = selected;
                      },
                      options: const [
                        '10:00 AM',
                        '11:00 AM',
                        '12:00 PM',
                        '1:00 PM',
                        '2:00 PM',
                        '3:00 PM',
                        '4:00 PM',
                        '5:00 PM',
                        '6:00 PM',
                        '7:00 PM',
                        '8:00 PM',
                      ],
                      title: 'Choose the appointment time',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 60),
              TextFormField(
                controller: _appointmentMemoController,
                keyboardType: TextInputType.multiline,
                maxLines: 3,
                decoration: InputDecoration(
                  alignLabelWithHint: true,
                  contentPadding: const EdgeInsets.only(left: 16, top: 24),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(formBorderRadius),
                    borderSide: const BorderSide(color: AppColor.formFieldColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(formBorderRadius),
                    borderSide: const BorderSide(color: AppColor.brandColor),
                  ),
                  fillColor: Colors.grey.shade100,
                  filled: true,
                  labelText: 'Appointment Memo',
                  hintStyle: const TextStyle(fontSize: 14),
                  labelStyle: const TextStyle(fontSize: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
