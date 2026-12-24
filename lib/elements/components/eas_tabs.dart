import 'package:ehr_application/elements/dashboards/eas_body.dart';
import 'package:ehr_application/variables/constants.dart';
import 'package:figma_squircle_updated/figma_squircle.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:tab_container/tab_container.dart';

class EasTabs extends StatefulWidget {
  final Map<String, dynamic>? appointment;
  final double reservedLeftWidth;

  const EasTabs({
    super.key,
    this.appointment,
    this.reservedLeftWidth = 500,
  });

  @override
  State<EasTabs> createState() => _EasTabsState();
}

class _EasTabsState extends State<EasTabs> {
  String _field(String key, [String fallback = 'N/A']) {
    final val = (widget.appointment?[key] ?? '').toString().trim();
    return val.isEmpty ? fallback : val;
  }

  Widget _buildDetailTab(String title, List<MapEntry<String, String>> rows) {
    return Container(
      color: Colors.white,
      width: double.infinity,
      height: double.infinity,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Card.filled(
          margin: EdgeInsets.zero,
          color: AppColor.dropZoneColor,
          shape: SmoothRectangleBorder(
            side: const BorderSide(color: AppColor.uiLightGrey),
            borderRadius: SmoothBorderRadius.all(
              SmoothRadius(cornerRadius: 16, cornerSmoothing: .6),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColor.primaryColor,
                  ),
                ),
                const SizedBox(height: 16),
                const Divider(height: 1, color: AppColor.uiLightGrey),
                const SizedBox(height: 16),
                ...rows.map(
                  (entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 180,
                          child: Text(
                            entry.key,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColor.textColorGrey,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            entry.value,
                            style: const TextStyle(
                              color: AppColor.textColorDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fullName =
        '${_field('patient_first_name', '')} ${_field('patient_last_name', '')}'
            .trim();

    return Container(
      height: double.infinity,
      width: double.infinity,
      color: const Color.fromRGBO(27, 63, 105, 1),
      padding: const EdgeInsets.only(top: 10),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth > 0 ? constraints.maxWidth : 1200.0;
          final minStart = (widget.reservedLeftWidth + 16) / width;
          final tabsStart = minStart.clamp(0.46, 0.60).toDouble();

          return TabContainer(
            tabBorderRadius: SmoothBorderRadius(
              cornerRadius: 30,
              cornerSmoothing: .9,
            ),
            borderRadius: const BorderRadius.all(Radius.zero),
            tabEdge: TabEdge.top,
            tabExtent: 50,
            tabsStart: tabsStart,
            tabsEnd: .97,
            tabMaxLength: 160,
            curve: Curves.easeInOutQuart,
            transitionBuilder: (child, animation) {
              animation =
                  CurvedAnimation(curve: Curves.easeIn, parent: animation);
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
              Color.fromRGBO(245, 245, 245, 1),
              Colors.white,
              Colors.white,
              Colors.white,
            ],
            selectedTextStyle: const TextStyle(
              fontSize: 14.0,
              color: Colors.black,
              fontWeight: FontWeight.w500,
            ),
            unselectedTextStyle: const TextStyle(
              fontSize: 13.0,
              color: Colors.white70,
            ),
            tabs: const [
              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Text('Case Details'),
                ),
              ),
              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Text('Demographics'),
                ),
              ),
              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Text('Surgery'),
                ),
              ),
              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Text('Documents'),
                ),
              ),
            ],
            children: [
              EASbody(appointment: widget.appointment),
              _buildDetailTab('Patient Demographics', [
                MapEntry('Full Name', fullName.isEmpty ? 'N/A' : fullName),
                MapEntry('Date of Birth', _field('patient_dob')),
                MapEntry('Gender', _field('patient_gender')),
                MapEntry('Cell Number', _field('patient_cell_num')),
                MapEntry('Home Number', _field('patient_home_num')),
                MapEntry('Work Number', _field('patient_work_num')),
                MapEntry('Email', _field('patient_email')),
                MapEntry('Preferred Contact', _field('patient_auth')),
              ]),
              _buildDetailTab('Surgical / Appointment Details', [
                MapEntry('Appointment Type', _field('appointment_type')),
                MapEntry('Provider', _field('provider_name')),
                MapEntry('Appointment Date', _field('appointment_date')),
                MapEntry('Appointment Time', _field('appointment_time')),
                MapEntry('Status', _field('appointment_status')),
                MapEntry('Reason of Visit', _field('reason_of_visit')),
                MapEntry('Memo', _field('appointment_memo')),
              ]),
              _buildDetailTab('Documents & Status', [
                MapEntry('Dictation Status', _field('dictation_status')),
                MapEntry('Superbill Status', _field('superbill_status')),
                MapEntry('Created By', _field('created_by')),
                MapEntry('Created On', _field('created_on')),
                MapEntry('Last Modified By', _field('last_modified_by')),
                MapEntry('Last Modified On', _field('last_modified_on')),
              ]),
            ],
          );
        },
      ),
    );
  }
}
