import 'package:ehr_application/elements/components/eas_tabs.dart';
import 'package:ehr_application/elements/ui_components/app_loading.dart';
import 'package:ehr_application/variables/constants.dart';
// ignore: deprecated_member_use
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

        if (data is Map && data['success'] == true && data['appointments'] is List) {
          final List<dynamic> appointments = data['appointments'] as List<dynamic>;

          // Find the patient matching the patient_id from URL
          final matchingAppointments = appointments.where(
            (item) => item is Map && item['patient_id'].toString() == patientId.toString(),
          );

          if (matchingAppointments.isNotEmpty) {
            setState(() {
              appointment = Map<String, dynamic>.from(
                matchingAppointments.first as Map,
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
          final message = (data is Map ? data['message'] : null)?.toString();
          setState(() {
            isLoading = false;
            errorMessage = message ?? 'Unable to load patient information.';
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
          child: AppLoading(),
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
      body: LayoutBuilder(
        builder: (context, constraints) {
          final appBarWidth = (constraints.maxWidth * 0.45).clamp(280.0, 500.0);

          return Stack(
            children: [
              Positioned.fill(
                child: EasTabs(
                  appointment: appointment,
                  reservedLeftWidth: appBarWidth,
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                width: appBarWidth,
                height: AppSize.headerHeight,
                child: EASAppBar(
                  appointment: appointment,
                ),
              ),
            ],
          );
        },
      ),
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
  Size get preferredSize => const Size.fromHeight(AppSize.headerHeight);
}

// HEADER
class EASAppBarState extends State<EASAppBar> {
  @override
  Widget build(BuildContext context) {
    final patientName = '${widget.appointment?['patient_first_name'] ?? ''} '
            '${widget.appointment?['patient_last_name'] ?? ''}'
        .trim();

    final gender = (widget.appointment?['patient_gender'] ?? 'N/A').toString();

    final dob = widget.appointment?['patient_dob']?.toString();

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
        child: Row(
          spacing: AppSpacing.eight,
          children: [
            IconButton(
              color: Colors.white,
              onPressed: () {
                final previousPage =
                    Get.parameters['from'] ?? '/provider-dashboard';

                Get.offNamed(previousPage);
              },
              icon: const Icon(
                IconsaxPlusLinear.arrow_left,
              ),
            ),
            const CircleAvatar(
              backgroundImage: AssetImage(
                'assets/images/profile-image-10.jpg',
              ),
            ),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Transform.translate(
                    offset: const Offset(0, 2),
                    child: Text(
                      patientName.isEmpty ? 'N/A' : patientName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  DateTime? _parseDob(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;

    final iso = DateTime.tryParse(trimmed);
    if (iso != null) return iso;

    final parts = trimmed.split(RegExp(r'[-/]'));
    if (parts.length == 3) {
      final a = int.tryParse(parts[0]);
      final b = int.tryParse(parts[1]);
      final c = int.tryParse(parts[2]);
      if (a != null && b != null && c != null && c > 31) {
        final day = a > 12 ? a : b;
        final month = a > 12 ? b : a;
        return DateTime(c, month, day);
      }
    }
    return null;
  }

  int? _calculateAge(String? dobString) {
    if (dobString == null || dobString.isEmpty) {
      return null;
    }

    final dob = _parseDob(dobString);

    if (dob == null) {
      return null;
    }

    final now = DateTime.now();

    int age = now.year - dob.year;

    if (now.month < dob.month ||
        (now.month == dob.month && now.day < dob.day)) {
      age--;
    }

    return age;
  }
}
