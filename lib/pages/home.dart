import 'package:ehr_application/elements/dashboards/home_dashboard.dart';
import 'package:ehr_application/variables/constants.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';


class YourDrsHome extends StatelessWidget {
  const YourDrsHome({super.key});

  @override
  Widget build(BuildContext context) {
    final sidebarWidth = AppSize.sidebarWidth(context).clamp(240.0, 360.0);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Expanded(child: HomeDashboard()),
        Container(
          width: sidebarWidth,
          height: AppSize.bodyHeightMinusHeader(context),
          color: AppColor.secondaryColor,
          child: DefaultTabController(
            length: 2,
            child: Column(
              children: [
                const TabBar(
                  tabs: [
                    Tab(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.task_alt_rounded, size: 16),
                          SizedBox(width: 4),
                          Text('Tasks'),
                        ],
                      ),
                    ),
                    Tab(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.alarm_add_rounded, size: 16),
                          SizedBox(width: 4),
                          Text('Reminders'),
                        ],
                      ),
                    ),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _buildEmptySidebarTab(
                        icon: Icons.task_alt_rounded,
                        title: 'No pending tasks',
                        subtitle: 'Assigned tasks will appear here.',
                      ),
                      _buildEmptySidebarTab(
                        icon: Icons.alarm_add_rounded,
                        title: 'No active reminders',
                        subtitle: 'Upcoming follow-up reminders will appear here.',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptySidebarTab({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 36, color: AppColor.tertiaryColor),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColor.textColorDark,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 13,
                color: AppColor.textColorGrey,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
