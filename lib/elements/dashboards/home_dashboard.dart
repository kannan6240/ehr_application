import 'dart:convert';

import 'package:ehr_application/api_connection/api_connection.dart';
import 'package:ehr_application/api_connection/appointment_events.dart';
import 'package:ehr_application/elements/ui_components/app_loading.dart';
import 'package:ehr_application/elements/ui_components/date_picker_button.dart';
import 'package:ehr_application/elements/components/quick_appointment.dart';
import 'package:ehr_application/elements/ui_components/section_divider.dart';
import 'package:ehr_application/users/current_user.dart';
import 'package:figma_squircle_updated/figma_squircle.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:ehr_application/variables/constants.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'dart:async';

class HomeDashboard extends StatefulWidget {
  const HomeDashboard({super.key});

  @override
  State<HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<HomeDashboard> {
  final CurrentUser _currentUser = Get.put(CurrentUser());

  final ScrollController _scrollController1 = ScrollController();

  final ScrollController _scrollController2 = ScrollController();

  final ScrollController _scrollController3 = ScrollController();

  List<dynamic> _appointments = [];

  DateTime? _selectedDate;
  late final Future<void> _userInfoFuture;

  @override
  void initState() {
    super.initState();
    tz.initializeTimeZones();
    _userInfoFuture = _currentUser.getUserInfo();
    AppointmentEvents.refreshTrigger.addListener(_onAppointmentsChanged);
    fetchAppointments();
  }

  void _onAppointmentsChanged() {
    fetchAppointments(
      date: _selectedDate?.toIso8601String().split('T')[0],
    );
  }

  @override
  void dispose() {
    AppointmentEvents.refreshTrigger.removeListener(_onAppointmentsChanged);
    _scrollController1.dispose();
    _scrollController2.dispose();
    _scrollController3.dispose();
    super.dispose();
  }

  Future<void> fetchAppointments({String? date}) async {
    try {
      final cacheBuster = DateTime.now().millisecondsSinceEpoch;
      final response = await http.get(
        Uri.parse('${API.patientAppointment}?_t=$cacheBuster'),
      );
      if (!mounted) return;
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data is Map &&
            data['success'] == true &&
            data['appointments'] is List) {
          final allAppointments = List<dynamic>.from(data['appointments'] as List);
          setState(() {
            _appointments = allAppointments.where((appointment) {
              return date == null || appointment['appointment_date'] == date;
            }).toList();
          });
        } else {
          final message = (data is Map ? data['message'] : null)?.toString() ??
              'Failed to load data';
          _showError(message);
        }
      } else {
        _showError('Failed to load data (${response.statusCode})');
      }
    } catch (e) {
      if (!mounted) return;
      _showError(e.toString());
    }
  }

  Map<String, int> _groupCountsByField(String field, String fallback) {
    final Map<String, int> counts = {};
    for (final appointment in _appointments) {
      if (appointment is! Map) continue;
      final raw = (appointment[field] ?? '').toString().trim();
      final key = raw.isEmpty ? fallback : raw;
      counts[key] = (counts[key] ?? 0) + 1;
    }
    return counts;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final providerAppointments =
        _groupCountsByField('provider_name', 'Unknown Provider');
    final statusAppointments =
        _groupCountsByField('appointment_status', 'Scheduled');
    final caseTypeAppointments =
        _groupCountsByField('case_type', 'Unspecified');

    return FutureBuilder<void>(
      future: _userInfoFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const AppLoading();
        } else if (snapshot.hasError) {
          return const Center(child: Text("Error loading user data"));
        } else {
          return Container(
            width: double.infinity,
            height: MediaQuery.of(context).size.height - AppSize.headerHeight,
            color: Colors.white,
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  height: AppSize.filterbarHeight,
                  color: AppColor.uiLightGrey,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        DatePickerButton(
                          initialDate: _selectedDate ?? DateTime.now(),
                          onDateChanged: (newDate) {
                            if (newDate != _selectedDate) {
                              setState(() {
                                _selectedDate = newDate;
                              });
                              fetchAppointments(
                                date: newDate.toIso8601String().split('T')[0],
                              );
                            }
                          },
                        ),
                        const QuickAppointment(),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(48, 48, 48, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Obx(
                                  () => Text(
                                    'Hi, ${_currentUser.user.user_name}',
                                    style: const TextStyle(
                                      color: AppColor.textColorDark,
                                      fontSize: 24,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                const SizedBox(
                                  width: 200,
                                  child: Divider(
                                    color: AppColor.uiLightGrey,
                                    height: 16,
                                    thickness: 1,
                                  ),
                                ),
                                const BlinkingTime(
                                  timeZone: 'Asia/Kolkata',
                                  isDate: true,
                                  isNamed: true,
                                  isTime: true,
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 16,
                              ),
                              decoration: BoxDecoration(
                                color: AppColor.dropZoneColor,
                                border: Border.fromBorderSide(
                                  BorderSide(
                                    color: AppColor.uiLightGrey,
                                    width: 1,
                                  ),
                                ),
                                borderRadius: SmoothBorderRadius.all(
                                  SmoothRadius(
                                    cornerRadius: 20,
                                    cornerSmoothing: .6,
                                  ),
                                ),
                              ),
                              child: const BlinkingTime(
                                isTime: true,
                                timeZone: 'America/New_York',
                                isDate: true,
                                isNamed: true,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 48),
                        const Row(
                          children: [
                            Expanded(
                              child: SectionDivider(
                                sectionTitle: 'Schedule Snapshot',
                              ),
                            ),
                          ],
                        ),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final cards = [
                              _buildSnapshotCard(
                                title: 'Provider',
                                controller: _scrollController1,
                                counts: providerAppointments,
                                emptyMessage: 'No provider appointments',
                                enableRefresh: true,
                              ),
                              _buildSnapshotCard(
                                title: 'Appointment Status',
                                controller: _scrollController2,
                                counts: statusAppointments,
                                emptyMessage: 'No status data',
                              ),
                              _buildSnapshotCard(
                                title: 'Case Type',
                                controller: _scrollController3,
                                counts: caseTypeAppointments,
                                emptyMessage: 'No case type data',
                              ),
                            ];

                            if (constraints.maxWidth < 760) {
                              return Column(
                                spacing: 16,
                                children: cards,
                              );
                            }

                            return Row(
                              spacing: 24,
                              children: cards
                                  .map((card) => Expanded(child: card))
                                  .toList(),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }
      },
    );
  }

  Widget _buildSnapshotCard({
    required String title,
    required ScrollController controller,
    required Map<String, int> counts,
    required String emptyMessage,
    bool enableRefresh = false,
  }) {
    final entries = counts.entries.toList();

    Widget listView = entries.isEmpty
        ? Center(
            child: Text(
              emptyMessage,
              style: const TextStyle(
                fontSize: 13,
                color: AppColor.textColorGrey,
              ),
            ),
          )
        : Scrollbar(
            interactive: true,
            controller: controller,
            thumbVisibility: true,
            child: ListView.builder(
              controller: controller,
              itemCount: entries.length,
              itemBuilder: (context, index) {
                final entry = entries[index];
                return Material(
                  color: Colors.transparent,
                  child: ListTile(
                    title: Row(
                      children: [
                        Flexible(
                          child: Text(
                            entry.key,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                        const Expanded(
                          child: Divider(
                            indent: 20,
                            endIndent: 20,
                            color: Colors.grey,
                            thickness: 1,
                            height: 1,
                          ),
                        ),
                        Text(
                          '${entry.value}',
                          style: const TextStyle(fontSize: 14),
                        ),
                      ],
                    ),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${entry.key}: ${entry.value}'),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          );

    if (enableRefresh) {
      listView = RefreshIndicator(
        onRefresh: () async => fetchAppointments(
          date: _selectedDate?.toIso8601String().split('T')[0],
        ),
        child: listView,
      );
    }

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColor.uiLightGrey.withAlpha(64),
        border: Border.all(color: AppColor.uiLightGrey),
        borderRadius: SmoothBorderRadius.all(
          SmoothRadius(
            cornerRadius: 20,
            cornerSmoothing: .6,
          ),
        ),
      ),
      height: 200,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            width: double.infinity,
            decoration: BoxDecoration(
              border: const Border(
                bottom: BorderSide(color: Colors.black12),
              ),
              color: AppColor.textColorLight.withAlpha(24),
            ),
            child: Text(
              title,
              style: const TextStyle(fontSize: 16),
            ),
          ),
          Expanded(child: listView),
        ],
      ),
    );
  }
}

class BlinkingTime extends StatefulWidget {
  final String timeZone;
  final bool isNamed;
  final bool isDate;
  final bool isTime;

  const BlinkingTime({
    super.key,
    required this.timeZone,
    required this.isNamed,
    required this.isDate,
    required this.isTime,
  });

  @override
  State<BlinkingTime> createState() => _BlinkingTimeState();
}

class _BlinkingTimeState extends State<BlinkingTime> {
  Timer? _timer;
  bool _showColon = true;
  late tz.Location _location;

  @override
  void initState() {
    super.initState();
    _location = tz.getLocation(widget.timeZone);
    _timer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      if (!mounted) return;
      setState(() {
        _showColon = !_showColon;
      });
    });
  }

  @override
  void didUpdateWidget(covariant BlinkingTime oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.timeZone != widget.timeZone) {
      _location = tz.getLocation(widget.timeZone);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now().toUtc();
    final time = tz.TZDateTime.from(now, _location);
    final hour = DateFormat('hh').format(time);
    final minute = DateFormat('mm').format(time);
    final period = DateFormat('a').format(time);
    final formattedDate = DateFormat('EEEE, MMMM dd, yyyy').format(time);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.isNamed)
          Text(
            widget.timeZone.split('/').last.replaceAll('_', ' '),
            style: const TextStyle(
              color: AppColor.textColorGrey,
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
          ),
        if (widget.isTime)
          RichText(
            text: TextSpan(
              style: const TextStyle(
                color: AppColor.textColorGrey,
                fontFamily: 'DMSans',
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
              children: [
                TextSpan(text: hour),
                TextSpan(
                  text: ':',
                  style: TextStyle(
                    color: _showColon ? AppColor.textColorGrey : Colors.transparent,
                  ),
                ),
                TextSpan(text: minute),
                TextSpan(text: ' $period'),
              ],
            ),
          ),
        if (widget.isDate)
          Text(
            formattedDate,
            style: const TextStyle(color: AppColor.textColorGrey),
          ),
      ],
    );
  }
}
