import 'package:ehr_application/elements/components/patient_card.dart';
import 'package:ehr_application/variables/constants.dart';
import 'package:figma_squircle_updated/figma_squircle.dart';
import 'package:flutter/material.dart';
import 'package:tab_container/tab_container.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:ehr_application/api_connection/api_connection.dart';

class OfficeDBTabs extends StatefulWidget {
  const OfficeDBTabs({super.key});

  @override
  State<OfficeDBTabs> createState() => OfficeDBTabsState();
}

class OfficeDBTabsState extends State<OfficeDBTabs> with SingleTickerProviderStateMixin {
  late final TabController _controller;
  late TextTheme textTheme;

  final List<String> statuses = [
    'Scheduled',
    'Unresponsive',
    'Confirmed by Patient',
    'Checked In',
    'Registered',
    'In Progress',
    'Checked Out',
    'Completed',
  ];

  late final ScrollController _horizontalScrollController;
  List<KanbanAppointment> appointments = [];
  List<KanbanAppointment> filteredAppointments = [];

  bool isLoadingAppointments = true;
  String? appointmentError;

  @override
  void initState() {
    super.initState();

    _controller = TabController(
      vsync: this,
      length: 2,
    );

    _horizontalScrollController = ScrollController();

    _fetchAppointments();
  }

  Future<void> _fetchAppointments() async {
    try {
      debugPrint('==============================');
      debugPrint('FETCHING APPOINTMENTS');
      debugPrint('URL: ${API.patientAppointment}');
      debugPrint('==============================');

      final response = await http.get(
        Uri.parse(API.patientAppointment),
      );

      debugPrint('STATUS CODE: ${response.statusCode}');
      debugPrint('RAW RESPONSE:');
      debugPrint(response.body);

      if (response.statusCode != 200) {
        throw Exception(
          'Server returned ${response.statusCode}',
        );
      }

      if (response.body.trim().isEmpty) {
        throw Exception(
          'API returned an empty response',
        );
      }

      final dynamic decoded = jsonDecode(response.body);

      debugPrint(
        'DECODED TYPE: ${decoded.runtimeType}',
      );

      if (decoded is! Map<String, dynamic>) {
        throw Exception(
          'Expected JSON object but received '
          '${decoded.runtimeType}',
        );
      }

      if (decoded['success'] != true) {
        throw Exception(
          decoded['message']?.toString() ?? 'API returned success=false',
        );
      }

      final dynamic appointmentData = decoded['appointments'];

      if (appointmentData == null) {
        throw Exception(
          'API response does not contain "appointments"',
        );
      }

      if (appointmentData is! List) {
        throw Exception(
          '"appointments" is not a List. '
          'Received: ${appointmentData.runtimeType}',
        );
      }

      final List<KanbanAppointment> loadedAppointments = [];

      for (int i = 0; i < appointmentData.length; i++) {
        try {
          final item = appointmentData[i];

          if (item is! Map) {
            debugPrint(
              'Skipping appointment $i: '
              'not a Map',
            );
            continue;
          }

          final appointment = KanbanAppointment.fromJson(
            Map<String, dynamic>.from(item),
          );

          debugPrint(
            'Appointment $i -> '
            'ID: ${appointment.appointmentId}, '
            'Patient: ${appointment.patientName}, '
            'Status: ${appointment.status}',
          );

          if (appointment.appointmentId > 0) {
            loadedAppointments.add(
              appointment,
            );
          }
        } catch (e, stackTrace) {
          debugPrint(
            'ERROR PARSING APPOINTMENT $i',
          );
          debugPrint('$e');
          debugPrint('$stackTrace');
        }
      }

      if (!mounted) return;

      setState(() {
        appointments = loadedAppointments;
        //filteredAppointments = List.from(loadedAppointments);
        filterByDate(DateTime.now());
        isLoadingAppointments = false;
        appointmentError = null;
      });

      debugPrint(
        'SUCCESSFULLY LOADED '
        '${appointments.length} APPOINTMENTS',
      );
    } catch (e, stackTrace) {
      debugPrint('==============================');
      debugPrint('APPOINTMENT API ERROR');
      debugPrint('$e');
      debugPrint('$stackTrace');
      debugPrint('==============================');

      if (!mounted) return;

      setState(() {
        appointments = [];
        isLoadingAppointments = false;
        appointmentError = e.toString();
      });
    }
  }

  void filterByDate(DateTime date) {
    final selectedDate = "${date.year.toString().padLeft(4, '0')}-"
        "${date.month.toString().padLeft(2, '0')}-"
        "${date.day.toString().padLeft(2, '0')}";

    setState(() {
      filteredAppointments = appointments.where((appointment) {
        return appointment.appointmentDate == selectedDate;
      }).toList();
    });
  }

  void clearDateFilter() {
    setState(() {
      filteredAppointments = List.from(appointments);
    });
  }

  Widget _buildKanbanColumn(String status) {
    final statusAppointments = filteredAppointments
        .where(
          (appointment) => appointment.status == status,
        )
        .toList();

    return DragTarget<KanbanAppointment>(
      onWillAcceptWithDetails: (details) {
        return details.data.status != status;
      },
      onAcceptWithDetails: (details) async {
        final appointment = details.data;

        if (appointment.status == status) {
          return;
        }

        final oldStatus = appointment.status;

        // Move instantly in UI
        setState(() {
          appointment.status = status;
        });

        debugPrint(
          'Appointment ${appointment.appointmentId}: '
          '$oldStatus -> $status',
        );

        final success = await _updateAppointmentStatus(
          appointment.appointmentId,
          status,
        );

        if (!success) {
          if (!mounted) return;

          // API failed, put it back
          setState(() {
            appointment.status = oldStatus;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Could not update appointment status.',
              ),
            ),
          );
        }
      },
      builder: (
        context,
        candidateData,
        rejectedData,
      ) {
        final isHovering = candidateData.isNotEmpty;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 300,
          decoration: BoxDecoration(
            borderRadius: SmoothBorderRadius.all(
              SmoothRadius(
                cornerRadius: 16,
                cornerSmoothing: .6,
              ),
            ),
            color: isHovering ? AppColor.dropZoneColor.withValues(alpha: 0.7) : AppColor.dropZoneColor,
            border: isHovering
                ? Border.all(
                    color: AppColor.primaryColor,
                    width: 2,
                  )
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // COLUMN HEADER
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        status,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(
                          20,
                        ),
                      ),
                      child: Text(
                        statusAppointments.length.toString(),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // CARDS
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    8,
                    0,
                    8,
                    8,
                  ),
                  itemCount: statusAppointments.length,
                  separatorBuilder: (context, index) => const SizedBox(
                    height: 8,
                  ),
                  itemBuilder: (context, index) {
                    final appointment = statusAppointments[index];

                    return _buildDraggableCard(
                      appointment,
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDraggableCard(
    KanbanAppointment appointment,
  ) {
    return Draggable<KanbanAppointment>(
      data: appointment,

      // =========================================
      // CARD SHOWN WHILE DRAGGING
      // =========================================

      feedback: Material(
        color: Colors.transparent,
        child: SizedBox(
          width: 284,
          child: Opacity(
            opacity: 0.9,
            child: PatientCard(
              patientName: appointment.patientName,
              providerName: appointment.providerName,
              appointmentTime: appointment.appointmentTime,
              appointmentType: appointment.appointmentType,
            ),
          ),
        ),
      ),

      // =========================================
      // ORIGINAL CARD WHILE DRAGGING
      // =========================================

      childWhenDragging: Opacity(
        opacity: 0.25,
        child: PatientCard(
          patientName: appointment.patientName,
          providerName: appointment.providerName,
          appointmentTime: appointment.appointmentTime,
          appointmentType: appointment.appointmentType,
        ),
      ),

      // =========================================
      // NORMAL CARD
      // =========================================

      child: PatientCard(
        patientName: appointment.patientName,
        providerName: appointment.providerName,
        appointmentTime: appointment.appointmentTime,
        appointmentType: appointment.appointmentType,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _horizontalScrollController.dispose();
    super.dispose();
  }

  Future<bool> _updateAppointmentStatus(
    int appointmentId,
    String newStatus,
  ) async {
    try {
      final response = await http.post(
        Uri.parse(API.patientAppointment),
        body: {
          'action': 'update_status',
          'appointment_id': appointmentId.toString(),
          'appointment_status': newStatus,
        },
      );

      debugPrint(
        'UPDATE STATUS: ${response.body}',
      );

      if (response.statusCode != 200) {
        return false;
      }

      final data = jsonDecode(response.body);

      return data['success'] == true;
    } catch (e) {
      debugPrint(
        'Status update error: $e',
      );

      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return TabContainer(
      tabBorderRadius: BorderRadius.circular(20),
      borderRadius: BorderRadius.circular(0),
      tabEdge: TabEdge.top,
      tabExtent: 40,
      tabsStart: .81,
      tabsEnd: .981,
      curve: Curves.easeInOutQuart,
      transitionBuilder: (child, animation) {
        animation = CurvedAnimation(curve: Curves.easeIn, parent: animation);
        return SlideTransition(
          position: Tween(
            begin: const Offset(-0.2, 0.0),
            end: const Offset(0.0, 0.0),
          ).animate(animation),
          child: FadeTransition(
            opacity: animation,
            child: child,
          ),
        );
      },
      colors: const <Color>[
        Colors.white,
        Colors.white,
      ],
      selectedTextStyle: TextStyle(fontSize: 15.0),
      unselectedTextStyle: TextStyle(fontSize: 13.0),
      tabs: [
        MouseRegion(
            cursor: SystemMouseCursors.click,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text('Appointment'),
            )),
        MouseRegion(
            cursor: SystemMouseCursors.click,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text('Schedule'),
            ))
      ],
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            vertical: 0,
          ),
          child: isLoadingAppointments
              ? const Center(
                  child: CircularProgressIndicator(),
                )
              : appointmentError != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: SelectableText(
                          appointmentError!,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    )
                  : Scrollbar(
                      controller: _horizontalScrollController,
                      thumbVisibility: true,
                      trackVisibility: true,
                      interactive: true,
                      scrollbarOrientation: ScrollbarOrientation.bottom,
                      child: ListView.separated(
                        controller: _horizontalScrollController,
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.only(left: 24, right: 24, bottom: 24, top: 24),
                        itemCount: statuses.length,
                        separatorBuilder: (
                          context,
                          index,
                        ) =>
                            const SizedBox(width: 20),
                        itemBuilder: (
                          context,
                          index,
                        ) {
                          return _buildKanbanColumn(
                            statuses[index],
                          );
                        },
                      ),
                    ),
        ),
        Text('Child 2'),
      ],
    );
  }
}

class KanbanAppointment {
  final int appointmentId;
  final int patientId;
  final String patientFirstName;
  final String patientLastName;
  final String appointmentDate;
  final String appointmentTime;
  final String appointmentType;
  final String providerName;
  final String caseType;

  String status;

  KanbanAppointment({
    required this.appointmentId,
    required this.patientId,
    required this.patientFirstName,
    required this.patientLastName,
    required this.appointmentDate,
    required this.appointmentTime,
    required this.appointmentType,
    required this.providerName,
    required this.caseType,
    required this.status,
  });

  String get patientName => '$patientFirstName $patientLastName'.trim();

  factory KanbanAppointment.fromJson(
    Map<String, dynamic> json,
  ) {
    return KanbanAppointment(
      appointmentId: int.tryParse(
            json['appointment_id']?.toString() ?? '',
          ) ??
          0,
      patientId: int.tryParse(
            json['patient_id']?.toString() ?? '',
          ) ??
          0,
      patientFirstName: json['patient_first_name']?.toString() ?? '',
      patientLastName: json['patient_last_name']?.toString() ?? '',
      appointmentDate: json['appointment_date']?.toString() ?? '',
      appointmentTime: json['appointment_time']?.toString() ?? '',
      appointmentType: json['appointment_type']?.toString() ?? '',
      providerName: json['provider_name']?.toString() ?? '',
      caseType: json['case_type']?.toString() ?? '',
      status: json['appointment_status']?.toString() ?? 'Scheduled',
    );
  }
}
