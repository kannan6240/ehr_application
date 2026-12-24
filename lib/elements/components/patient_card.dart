import 'package:ehr_application/elements/ui_components/appointment_info_chip.dart';
import 'package:ehr_application/variables/constants.dart';
import 'package:figma_squircle_updated/figma_squircle.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class PatientCard extends StatelessWidget {
  final int? patientId;
  final String patientName;
  final String providerName;
  final String appointmentTime;
  final String appointmentType;
  final String? appointmentDate;
  final String? caseType;
  final bool showProvider;
  final bool showDetails;

  const PatientCard({
    super.key,
    this.patientId,
    this.patientName = '',
    this.providerName = '',
    this.appointmentTime = '',
    this.appointmentType = '',
    this.appointmentDate,
    this.caseType,
    this.showProvider = true,
    this.showDetails = true,
  });

  // =========================================================
  // FORMAT APPOINTMENT TIME
  // Example:
  // 08:13:00 -> 8:13 AM
  // 14:30:00 -> 2:30 PM
  // =========================================================

  String _formatTime(String value) {
    if (value.trim().isEmpty) {
      return 'No time';
    }

    try {
      final parts = value.split(':');

      if (parts.length < 2) {
        return value;
      }

      var hour = int.tryParse(parts[0]) ?? 0;
      final minute = parts[1];

      final period = hour >= 12 ? 'PM' : 'AM';

      if (hour == 0) {
        hour = 12;
      } else if (hour > 12) {
        hour -= 12;
      }

      return '$hour:$minute $period';
    } catch (_) {
      return value;
    }
  }

  void _openEpisodeActivityStatement() {
    if (patientId == null) {
      debugPrint('No patient ID available for this appointment.');
      return;
    }

    Get.toNamed(
      '/episode_activity_statement',
      parameters: {
        'patient_id': patientId.toString(),
        'from': '/office-dashboard',
      },
    );
  }

  void _showInfoDialog(
    BuildContext context, {
    required String displayPatientName,
    required String displayProviderName,
    required String displayAppointmentTime,
    required String displayAppointmentType,
  }) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(displayPatientName),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (patientId != null) Text('Patient ID: $patientId'),
            Text('Provider: $displayProviderName'),
            Text('Type: $displayAppointmentType'),
            Text('Time: $displayAppointmentTime'),
            if (appointmentDate != null && appointmentDate!.isNotEmpty)
              Text('Date: $appointmentDate'),
            if (caseType != null && caseType!.isNotEmpty)
              Text('Case Type: $caseType'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _openEpisodeActivityStatement();
            },
            child: const Text('Open EAS'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Safe display values
    final displayPatientName =
        patientName.trim().isNotEmpty ? patientName.trim() : 'Unknown Patient';

    final displayProviderName =
        providerName.trim().isNotEmpty ? providerName.trim() : 'No Provider';

    final displayAppointmentType =
        appointmentType.trim().isNotEmpty ? appointmentType.trim() : 'N/A';

    final displayAppointmentTime = _formatTime(
      appointmentTime,
    );

    return Container(
      width: double.infinity,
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // =================================================
          // CARD INFORMATION
          // =================================================

          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // =============================================
                // APPOINTMENT TYPE + MENU
                // =============================================

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (showDetails)
                      AppointmentInfoChip(
                        variant: displayAppointmentType,
                      )
                    else
                      const SizedBox.shrink(),
                    PopupMenuButton<String>(
                      iconSize: 20,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        maxHeight: 36,
                        maxWidth: 36,
                      ),
                      icon: const Icon(Icons.more_vert),
                      onSelected: (value) {
                        if (value == 'open') {
                          _openEpisodeActivityStatement();
                        } else if (value == 'info') {
                          _showInfoDialog(
                            context,
                            displayPatientName: displayPatientName,
                            displayProviderName: displayProviderName,
                            displayAppointmentTime: displayAppointmentTime,
                            displayAppointmentType: displayAppointmentType,
                          );
                        }
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(
                          value: 'info',
                          child: Text('View Details'),
                        ),
                        PopupMenuItem(
                          value: 'open',
                          child: Text('Open EAS'),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(
                  height: 4,
                ),

                // =============================================
                // PATIENT NAME
                // =============================================

                SizedBox(
                  width: double.infinity,
                  child: Text(
                    displayPatientName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                if (showProvider || showDetails) ...[
                  const SizedBox(
                    height: 12,
                  ),

                  // =============================================
                  // PROVIDER + APPOINTMENT TIME
                  // =============================================

                  Row(
                    children: [
                      if (showProvider)
                        Expanded(
                          child: Text(
                            displayProviderName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                            ),
                          ),
                        )
                      else
                        const Spacer(),
                      if (showDetails) ...[
                        const SizedBox(
                          width: 8,
                        ),
                        Text(
                          displayAppointmentTime,
                          style: const TextStyle(
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],

                const SizedBox(
                  height: 8,
                ),
              ],
            ),
          ),

          const Divider(
            color: AppColor.uiLightGrey,
            thickness: 1,
            height: 1,
          ),

          // =================================================
          // CARD ACTION BUTTONS
          // =================================================

          Row(
            children: [
              // MESSAGE
              Expanded(
                child: IconButton(
                  tooltip: 'Send message',
                  style: const ButtonStyle(
                    shape: WidgetStatePropertyAll(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(
                          Radius.zero,
                        ),
                      ),
                    ),
                  ),
                  iconSize: 20,
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Messaging $displayPatientName...'),
                      ),
                    );
                  },
                  icon: const Icon(
                    IconsaxPlusLinear.sms_tracking,
                  ),
                ),
              ),

              Container(
                width: 1,
                height: 40,
                color: AppColor.uiLightGrey,
              ),

              // WEB / PORTAL
              Expanded(
                child: IconButton(
                  tooltip: 'Patient portal',
                  style: const ButtonStyle(
                    shape: WidgetStatePropertyAll(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(
                          Radius.zero,
                        ),
                      ),
                    ),
                  ),
                  iconSize: 20,
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Patient portal status for $displayPatientName',
                        ),
                      ),
                    );
                  },
                  icon: const Icon(
                    IconsaxPlusLinear.global,
                  ),
                ),
              ),

              Container(
                width: 1,
                height: 40,
                color: AppColor.uiLightGrey,
              ),

              // PATIENT INFO
              Expanded(
                child: IconButton(
                  tooltip: 'Appointment info',
                  style: const ButtonStyle(
                    shape: WidgetStatePropertyAll(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(
                          Radius.zero,
                        ),
                      ),
                    ),
                  ),
                  iconSize: 20,
                  onPressed: () => _showInfoDialog(
                    context,
                    displayPatientName: displayPatientName,
                    displayProviderName: displayProviderName,
                    displayAppointmentTime: displayAppointmentTime,
                    displayAppointmentType: displayAppointmentType,
                  ),
                  icon: const Icon(
                    IconsaxPlusLinear.info_circle,
                  ),
                ),
              ),

              Container(
                width: 1,
                height: 40,
                color: AppColor.uiLightGrey,
              ),

              // OPEN APPOINTMENT
              Expanded(
                child: IconButton(
                  tooltip: 'Open Episode Activity Statement',
                  style: const ButtonStyle(
                    shape: WidgetStatePropertyAll(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(
                          Radius.zero,
                        ),
                      ),
                    ),
                  ),
                  iconSize: 20,
                  onPressed: _openEpisodeActivityStatement,
                  icon: const Icon(
                    IconsaxPlusLinear.arrow_right,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
