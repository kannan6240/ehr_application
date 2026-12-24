import 'package:ehr_application/variables/constants.dart';
import 'package:figma_squircle_updated/figma_squircle.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class EASbody extends StatefulWidget {
  final Map<String, dynamic>? appointment;
  const EASbody({super.key, required this.appointment});

  @override
  State<EASbody> createState() => _EASbodyState();
}

class _EASbodyState extends State<EASbody> {
  bool isSidebarExpanded = false; // Control the state of the sidebar

  void toggleSidebar() {
    setState(() {
      isSidebarExpanded = !isSidebarExpanded;
    });
  }

  String _val(String key, [String fallback = 'N/A']) {
    final v = (widget.appointment?[key] ?? '').toString().trim();
    return v.isEmpty ? fallback : v;
  }

  Widget _buildInfoCard({
    required String title,
    required List<Widget> children,
  }) {
    return Card.filled(
      margin: EdgeInsets.zero,
      color: Colors.white,
      borderOnForeground: true,
      shape: SmoothRectangleBorder(
        side: const BorderSide(color: AppColor.uiLightGrey),
        borderRadius: SmoothBorderRadius.all(
          SmoothRadius(
            cornerRadius: 20,
            cornerSmoothing: .6,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          spacing: AppSpacing.twelve,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(5)),
              ),
              width: 3,
              height: 100,
              child: const ColoredBox(color: AppColor.brandColor),
            ),
            Expanded(
              child: Column(
                spacing: 8,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColor.textColorDark,
                    ),
                  ),
                  Column(
                    spacing: 4,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: children,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRichRow(String label, String value) {
    return RichText(
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      text: TextSpan(
        text: label,
        style: const TextStyle(
          fontSize: 14,
          color: AppColor.textColorDark,
        ),
        children: [
          TextSpan(
            text: value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColor.primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIconRow(IconData icon, String value) {
    return Row(
      spacing: 8,
      children: [
        Icon(icon, size: 16, color: AppColor.textColorGrey),
        Expanded(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 14,
              color: AppColor.textColorDark,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final caseCard = _buildInfoCard(
      title: 'Case Info',
      children: [
        Text(
          _val('case_type'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 14, color: AppColor.textColorDark),
        ),
        _buildRichRow('Case #: ', _val('patient_id')),
        _buildRichRow('DOB: ', _val('patient_dob')),
      ],
    );

    final incidentCard = _buildInfoCard(
      title: 'Incident & Visit',
      children: [
        Text(
          _val('incident_type'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 14,
            color: AppColor.textColorDark,
          ),
        ),
        _buildRichRow('Incident Date: ', _val('date_of_incident')),
        _buildRichRow('Visit Type: ', _val('appointment_type')),
      ],
    );

    final contactCard = _buildInfoCard(
      title: 'Patient Contact',
      children: [
        _buildIconRow(IconsaxPlusLinear.user, _val('patient_auth')),
        _buildIconRow(IconsaxPlusLinear.call, _val('patient_cell_num')),
        _buildIconRow(IconsaxPlusLinear.sms, _val('patient_email')),
      ],
    );

    final providerCard = _buildInfoCard(
      title: 'Provider Info',
      children: [
        _buildIconRow(IconsaxPlusLinear.user, _val('provider_name')),
        _buildIconRow(
          IconsaxPlusLinear.calendar,
          '${_val('appointment_date')} • ${_val('appointment_time')}',
        ),
        _buildIconRow(
          IconsaxPlusLinear.status,
          _val('appointment_status', 'Scheduled'),
        ),
      ],
    );

    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 16, right: 84, top: 8, bottom: 8),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final bool isCompact = constraints.maxWidth < 1200;
              final cards = [caseCard, incidentCard, contactCard, providerCard];

              if (isCompact) {
                return SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 16,
                    children: [
                      SizedBox(
                        height: 360,
                        child: SvgPicture.asset(
                          'assets/images/human_anatomy.svg',
                          fit: BoxFit.contain,
                        ),
                      ),
                      const Divider(color: Colors.grey, height: 1),
                      ...cards,
                    ],
                  ),
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                spacing: 20,
                children: [
                  SizedBox(
                    width: (constraints.maxWidth * 0.35).clamp(280.0, 520.0),
                    height: double.infinity,
                    child: SvgPicture.asset(
                      'assets/images/human_anatomy.svg',
                      width: double.infinity,
                      height: double.infinity,
                    ),
                  ),
                  Container(width: 1, color: Colors.grey.shade300),
                  Expanded(
                    child: SingleChildScrollView(
                      child: LayoutBuilder(
                        builder: (context, cardsConstraints) {
                          if (cardsConstraints.maxWidth >= 900) {
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 12,
                              children: cards
                                  .map((c) => Expanded(child: c))
                                  .toList(),
                            );
                          }
                          return Column(
                            spacing: 12,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 12,
                                children: [
                                  Expanded(child: caseCard),
                                  Expanded(child: incidentCard),
                                ],
                              ),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 12,
                                children: [
                                  Expanded(child: contactCard),
                                  Expanded(child: providerCard),
                                ],
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        Positioned(
          right: 0,
          top: 0,
          bottom: 0,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              AnimatedContainer(
                curve: Curves.easeOutQuad,
                duration: const Duration(milliseconds: 300),
                decoration: BoxDecoration(
                  color: AppColor.uiLightGrey,
                  border: Border(
                    left: BorderSide(
                      color: Colors.grey.shade400,
                      width: 1,
                    ),
                  ),
                ),
                width: isSidebarExpanded
                    ? AppSize.sidebarWidth(context).clamp(220.0, 340.0)
                    : 60,
                height: double.infinity,
                margin: const EdgeInsets.only(left: 12),
                child: Column(
                  children: [
                    AnimatedPadding(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOutQuad,
                      padding: isSidebarExpanded
                          ? const EdgeInsets.only(top: 20.0)
                          : const EdgeInsets.only(top: 72.0),
                      child: AnimatedRotation(
                        turns: isSidebarExpanded ? 0 : 0.25,
                        duration: const Duration(milliseconds: 300),
                        alignment: Alignment.center,
                        curve: Curves.easeOutQuad,
                        child: const SizedBox(
                          width: 130,
                          child: Text(
                            'Appointments',
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.visible,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (isSidebarExpanded) ...[
                      const SizedBox(height: 16),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: ListView(
                            children: [
                              Card(
                                child: ListTile(
                                  title: Text(_val('appointment_type')),
                                  subtitle: Text(
                                    '${_val('appointment_date')} • ${_val('appointment_time')}\n${_val('provider_name')}',
                                  ),
                                  isThreeLine: true,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Positioned(
                left: -4,
                top: 8,
                child: IconButton.outlined(
                  constraints: const BoxConstraints(
                    maxHeight: 48,
                    maxWidth: 48,
                  ),
                  padding: const EdgeInsets.all(8),
                  style: const ButtonStyle(
                    side: WidgetStatePropertyAll(
                      BorderSide(color: Colors.grey),
                    ),
                    backgroundColor: WidgetStatePropertyAll(
                      Colors.white,
                    ),
                  ),
                  onPressed: toggleSidebar,
                  icon: Icon(
                    isSidebarExpanded
                        ? IconsaxPlusLinear.arrow_right_3
                        : IconsaxPlusLinear.arrow_left_1,
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
        )
      ],
    );
  }
}
