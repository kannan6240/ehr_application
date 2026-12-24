import 'package:ehr_application/api_connection/api_connection.dart';
import 'package:ehr_application/api_connection/appointment_events.dart';
import 'package:ehr_application/elements/components/patient_card.dart';
import 'package:ehr_application/elements/ui_components/app_loading.dart';
import 'package:ehr_application/variables/constants.dart';
import 'package:figma_squircle_updated/figma_squircle.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:tab_container/tab_container.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class OfficeDBTabs extends StatefulWidget {
  const OfficeDBTabs({super.key});

  @override
  State<OfficeDBTabs> createState() => OfficeDBTabsState();
}

class OfficeDBTabsState extends State<OfficeDBTabs> {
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

  bool isLoadingAppointments = true;
  String? appointmentError;

  String? _providerFilter;
  String? _locationFilter;
  bool _showProvider = true;
  bool _showDetails = true;
  DateTime _currentDate = DateTime.now();
  bool _suppressNextExternalRefresh = false;

  @override
  void initState() {
    super.initState();
    _horizontalScrollController = ScrollController();
    AppointmentEvents.refreshTrigger.addListener(_onAppointmentsChanged);

    loadAppointments(_currentDate);
  }

  void _onAppointmentsChanged() {
    if (_suppressNextExternalRefresh) {
      _suppressNextExternalRefresh = false;
      return;
    }
    loadAppointments(_currentDate);
  }

  void applyFilters({
    String? provider,
    String? location,
    bool? showProvider,
    bool? showDetails,
  }) {
    setState(() {
      _providerFilter = provider;
      _locationFilter = location;
      if (showProvider != null) _showProvider = showProvider;
      if (showDetails != null) _showDetails = showDetails;
    });
  }

  void setDisplayOptions({
    bool? showProvider,
    bool? showDetails,
  }) {
    setState(() {
      if (showProvider != null) _showProvider = showProvider;
      if (showDetails != null) _showDetails = showDetails;
    });
  }

  void clearFilters() {
    setState(() {
      _providerFilter = null;
      _locationFilter = null;
    });
  }

  List<KanbanAppointment> get _filteredAppointments {
    return appointments.where((appointment) {
      if (_providerFilter != null && _providerFilter!.trim().isNotEmpty) {
        if (appointment.providerName.trim().toLowerCase() !=
            _providerFilter!.trim().toLowerCase()) {
          return false;
        }
      }
      if (_locationFilter != null && _locationFilter!.trim().isNotEmpty) {
        if (appointment.location.trim().toLowerCase() !=
            _locationFilter!.trim().toLowerCase()) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  Future<void> loadAppointments(
    DateTime selectedDate,
  ) async {
    _currentDate = selectedDate;

    if (mounted) {
      setState(() {
        isLoadingAppointments = true;
        appointmentError = null;
      });
    }

    final formattedDate = "${selectedDate.year.toString().padLeft(4, '0')}-"
        "${selectedDate.month.toString().padLeft(2, '0')}-"
        "${selectedDate.day.toString().padLeft(2, '0')}";
    try {
      final cacheBuster = DateTime.now().millisecondsSinceEpoch;
      final url = "${API.patientAppointment}?_t=$cacheBuster";
      debugPrint('==============================');
      debugPrint('FETCHING APPOINTMENTS FOR $formattedDate');
      debugPrint('URL: $url');
      debugPrint('==============================');

      final response = await http.get(Uri.parse(url));

      debugPrint('STATUS CODE: ${response.statusCode}');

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

          if (appointment.appointmentId > 0 &&
              appointment.appointmentDate == formattedDate) {
            loadedAppointments.add(
              appointment,
            );
          }
        } catch (e, stackTrace) {
          debugPrint('ERROR PARSING APPOINTMENT $i');
          debugPrint('$e');
          debugPrint('$stackTrace');
        }
      }

      if (!mounted) return;

      setState(() {
        appointments = loadedAppointments;
        isLoadingAppointments = false;
        appointmentError = null;
      });
    } catch (e, stackTrace) {
      debugPrint('APPOINTMENT API ERROR: $e');
      debugPrint('$stackTrace');

      if (!mounted) return;

      setState(() {
        appointments = [];
        isLoadingAppointments = false;
        appointmentError = e.toString();
      });
    }
  }

  Future<void> _moveAppointmentToStatus(
    KanbanAppointment appointment,
    String newStatus,
  ) async {
    if (appointment.status == newStatus) {
      return;
    }

    final oldStatus = appointment.status;

    setState(() {
      appointment.status = newStatus;
    });

    debugPrint(
      'Appointment ${appointment.appointmentId}: '
      '$oldStatus -> $newStatus',
    );

    final errorMessage = await _updateAppointmentStatus(
      appointment.appointmentId,
      newStatus,
    );

    if (errorMessage != null) {
      if (!mounted) return;

      setState(() {
        appointment.status = oldStatus;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
        ),
      );
      return;
    }

    _suppressNextExternalRefresh = true;
    AppointmentEvents.notifyChanged();
  }

  Widget _buildKanbanColumn(String status) {
    final statusAppointments = _filteredAppointments
        .where(
          (appointment) => appointment.status == status,
        )
        .toList();

    return DragTarget<KanbanAppointment>(
      onWillAcceptWithDetails: (details) {
        return details.data.status != status;
      },
      onAcceptWithDetails: (details) async {
        await _moveAppointmentToStatus(details.data, status);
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
            color: isHovering
                ? AppColor.dropZoneColor.withValues(alpha: 0.7)
                : AppColor.dropZoneColor,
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
    final card = PatientCard(
      patientId: appointment.patientId,
      patientName: appointment.patientName,
      providerName: appointment.providerName,
      appointmentTime: appointment.appointmentTime,
      appointmentType: appointment.appointmentType,
      appointmentDate: appointment.appointmentDate,
      caseType: appointment.caseType,
      currentStatus: appointment.status,
      availableStatuses: statuses,
      onMoveToStatus: (newStatus) =>
          _moveAppointmentToStatus(appointment, newStatus),
      showProvider: _showProvider,
      showDetails: _showDetails,
    );

    return Draggable<KanbanAppointment>(
      data: appointment,
      feedback: Material(
        color: Colors.transparent,
        child: SizedBox(
          width: 284,
          child: Opacity(
            opacity: 0.9,
            child: card,
          ),
        ),
      ),
      childWhenDragging: Opacity(
        opacity: 0.25,
        child: card,
      ),
      child: card,
    );
  }

  @override
  void dispose() {
    AppointmentEvents.refreshTrigger.removeListener(_onAppointmentsChanged);
    _horizontalScrollController.dispose();
    super.dispose();
  }

  Map<String, dynamic>? _tryDecodeJson(String body) {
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

  Future<String?> _updateAppointmentStatus(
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
        'UPDATE STATUS (${response.statusCode}): ${response.body}',
      );

      if (response.statusCode != 200) {
        return 'Failed to update status (HTTP ${response.statusCode}).';
      }

      final data = _tryDecodeJson(response.body);
      if (data == null) {
        return 'Invalid server response when updating status.';
      }

      if (data['success'] == true) {
        return null;
      }

      return data['message']?.toString() ??
          'Could not update appointment status.';
    } catch (e) {
      debugPrint(
        'Status update error: $e',
      );

      return 'Could not update appointment status: $e';
    }
  }

  Widget _buildScheduleTab() {
    if (isLoadingAppointments) {
      return const AppLoading();
    }
    if (appointmentError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SelectableText(
            appointmentError!,
            style: const TextStyle(color: Colors.red, fontSize: 14),
          ),
        ),
      );
    }

    final list = List<KanbanAppointment>.from(_filteredAppointments)
      ..sort((a, b) => a.appointmentTime.compareTo(b.appointmentTime));

    if (list.isEmpty) {
      return const Center(
        child: Text(
          'No appointments scheduled for the selected filters.',
          style: TextStyle(color: AppColor.textColorGrey),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(24),
      itemCount: list.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = list[index];
        return Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: AppColor.uiLightGrey),
          ),
          child: ListTile(
            title: Text(
              item.patientName.isEmpty ? 'Unknown Patient' : item.patientName,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              '${item.providerName.isEmpty ? 'No Provider' : item.providerName} • ${item.appointmentType}',
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  item.appointmentTime,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  item.status,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColor.textColorGrey,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth > 0 ? constraints.maxWidth : 1200.0;
        final double tabsStart =
            ((width - 260) / width).clamp(0.55, 0.81).toDouble();

        return TabContainer(
          tabBorderRadius: BorderRadius.circular(20),
          borderRadius: BorderRadius.circular(0),
          tabEdge: TabEdge.top,
          tabExtent: 40,
          tabsStart: tabsStart,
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
          selectedTextStyle: const TextStyle(fontSize: 15.0),
          unselectedTextStyle: const TextStyle(fontSize: 13.0),
          tabs: const [
            MouseRegion(
              cursor: SystemMouseCursors.click,
              child: Padding(
                padding: EdgeInsets.all(8.0),
                child: Text('Appointment'),
              ),
            ),
            MouseRegion(
              cursor: SystemMouseCursors.click,
              child: Padding(
                padding: EdgeInsets.all(8.0),
                child: Text('Schedule'),
              ),
            ),
          ],
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 0),
              child: isLoadingAppointments
                  ? const AppLoading()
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
                            padding: const EdgeInsets.only(
                              left: 24,
                              right: 24,
                              bottom: 24,
                              top: 24,
                            ),
                            itemCount: statuses.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(width: 20),
                            itemBuilder: (context, index) {
                              return _buildKanbanColumn(
                                statuses[index],
                              );
                            },
                          ),
                        ),
            ),
            _buildScheduleTab(),
          ],
        );
      },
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
  final String location;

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
    required this.location,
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
      location: json['location']?.toString() ?? '',
      status: json['appointment_status']?.toString() ?? 'Scheduled',
    );
  }
}
