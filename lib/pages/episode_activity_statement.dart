import 'package:ehr_application/elements/components/eas_tabs.dart';
import 'package:ehr_application/elements/components/officedb_tabs.dart';
import 'package:ehr_application/elements/dashboards/eas_body.dart';
import 'package:ehr_application/variables/constants.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:ehr_application/api_connection/api_connection.dart';
import 'package:get/get.dart';

class EpisodeActivityStatement extends StatefulWidget {
  const EpisodeActivityStatement({super.key});

  @override
  State<EpisodeActivityStatement> createState() => _EpisodeActivityStatementState();
}

class _EpisodeActivityStatementState extends State<EpisodeActivityStatement> {
  Map<String, dynamic>? appointment;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchAppointment();
  }

  Future<void> _fetchAppointment() async {
    final patientId = Get.parameters['patient_id'] ?? Uri.base.queryParameters['patient_id'];

    debugPrint('Patient ID from URL: $patientId');

    if (patientId == null || patientId.isEmpty) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = 'No patient ID found in URL.';
      });

      return;
    }

    try {
      final url = Uri.parse(
        '${API.patientAppointment}?patient_id=$patientId',
      );

      final response = await http.get(url);

      debugPrint(
        'Appointment API status: ${response.statusCode}',
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['success'] == true) {
          final List<dynamic> appointments = data['appointments'] ?? [];

          // Find the patient matching the patient_id from URL
          final matchingAppointments = appointments.where(
            (item) => item['patient_id'].toString() == patientId.toString(),
          );

          if (matchingAppointments.isNotEmpty) {
            setState(() {
              appointment = Map<String, dynamic>.from(
                matchingAppointments.first,
              );

              isLoading = false;
              errorMessage = null;
            });

            debugPrint(
              'Selected patient: ${appointment?['patient_first_name']} '
              '${appointment?['patient_last_name']}',
            );
          } else {
            setState(() {
              isLoading = false;
              errorMessage = 'No patient found with ID $patientId.';
            });
          }
        } else {
          setState(() {
            isLoading = false;
            errorMessage = data['message'] ?? 'Unable to load patient information.';
          });
        }
      } else {
        setState(() {
          isLoading = false;
          errorMessage = 'Server error: ${response.statusCode}';
        });
      }
    } catch (e) {
      debugPrint(
        'Patient fetch error: $e',
      );

      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = 'Failed to load patient information: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (errorMessage != null) {
      return Scaffold(
        body: Center(
          child: Text(
            errorMessage!,
          ),
        ),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          SizedBox(
            width: double.infinity,
            height: AppSize.headerHeight,
            child: EASAppBar(
              appointment: appointment,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top:10.0),
            child: SizedBox(
              width: double.infinity,
              child: EasTabs(),
            ),
          ),
        ],
      ),
      /* body: EASbody(
        appointment: appointment,
      ), */
    );
  }
}

class EASAppBar extends StatefulWidget implements PreferredSizeWidget {
  final Map<String, dynamic>? appointment;

  const EASAppBar({
    super.key,
    required this.appointment,
  });

  @override
  EASAppBarState createState() => EASAppBarState();

  @override
  Size get preferredSize => Size.fromHeight(AppSize.headerHeight);
}

// HEADER
class EASAppBarState extends State<EASAppBar> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();

    _tabController = TabController(
      length: 5,
      vsync: this,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final patientName = '${widget.appointment?['patient_first_name'] ?? ''} '
            '${widget.appointment?['patient_last_name'] ?? ''}'
        .trim();

    final gender = widget.appointment?['patient_gender'] ?? 'N/A';

    final dob = widget.appointment?['patient_dob'];

    final age = _calculateAge(dob);

    return Container(
      width: double.infinity,
      height: double.infinity,
      color: const Color.fromRGBO(27, 63, 105, 1),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 0,
          horizontal: 16,
        ),
        child: Stack(
          children: [
            Row(
              children: [
                Expanded(
                  child: Row(
                    spacing: AppSpacing.eight,
                    children: [
                      IconButton(
                        color: Colors.white,
                        onPressed: () => Get.back(),
                        icon: const Icon(
                          IconsaxPlusLinear.arrow_left,
                        ),
                      ),
                      const CircleAvatar(
                        backgroundImage: AssetImage(
                          'assets/images/profile-image-10.jpg',
                        ),
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Transform.translate(
                            offset: const Offset(0, 2),
                            child: Text(
                              patientName.isEmpty ? 'N/A' : patientName,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                                letterSpacing: 1,
                                wordSpacing: 2,
                              ),
                            ),
                          ),
                          Transform.translate(
                            offset: const Offset(0, -2),
                            child: Text(
                              age != null ? '$gender, $age years' : gender,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  int? _calculateAge(String? dobString) {
    if (dobString == null || dobString.isEmpty) {
      return null;
    }

    final dob = DateTime.tryParse(dobString);

    if (dob == null) {
      return null;
    }

    final now = DateTime.now();

    int age = now.year - dob.year;

    if (now.month < dob.month || (now.month == dob.month && now.day < dob.day)) {
      age--;
    }

    return age;
  }
}
