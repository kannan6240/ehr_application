import 'package:ehr_application/pages/office_dashboard.dart';
import 'package:ehr_application/pages/provider_dashboard.dart';
import 'package:ehr_application/pages/virtual_office.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:ehr_application/variables/colors.dart';

class MegaMenuScreen extends StatefulWidget {
  final Function(Widget) onNavigate; // Callback for navigation

  const MegaMenuScreen({super.key, required this.onNavigate});

  @override
  MegaMenuScreenState createState() => MegaMenuScreenState();
}

class MegaMenuScreenState extends State<MegaMenuScreen> {
  // Current selected main menu index
  int _selectedMainMenuIndex = 0;

  // Data for main menu and corresponding submenus
  final List<String> mainMenuItems = [
    'EHR',
    'Communications',
    'Reports',
    'Settings',
  ];

  final List<List<Map<String, dynamic>>> subMenuItems = [
    // Submenus for EHR
    [
      {
        'icon': 'assets/icons/menu-icons/office-dashboard.svg',
        'title': 'Office Dashboard',
        'page': OfficeDashboard(),
      },
      {
        'icon': 'assets/icons/menu-icons/virtual-office.svg',
        'title': 'Virtual Office',
        'page': VirtualOffice(),
      },
      {
        'icon': 'assets/icons/menu-icons/provider-dashboard.svg',
        'title': 'Provider Dashboard',
        'page': ProviderDashboard(),
      },
      {
        'icon': 'assets/icons/menu-icons/case-management-dashboard.svg',
        'title': 'Case Management Dashboard'
      },
      {
        'icon': 'assets/icons/menu-icons/surgical-request-dashboard.svg',
        'title': 'Surgical Request Dashboard'
      },
      {
        'icon': 'assets/icons/menu-icons/surgical-dashboard.svg',
        'title': 'Surgical Dashboard'
      },
      {
        'icon': 'assets/icons/menu-icons/asc-scheduler.svg',
        'title': 'ASC Scheduler'
      },
      {
        'icon': 'assets/icons/menu-icons/my-transcription.svg',
        'title': 'My Transcription'
      },
      {
        'icon': 'assets/icons/menu-icons/upload-audio.svg',
        'title': 'Upload Audio / Transcription'
      },
      {
        'icon':
            'assets/icons/menu-icons/associate-manually-uploaded-transcriptions.svg',
        'title': 'Associate Manually Uploaded Transcriptions'
      },
      {
        'icon': 'assets/icons/menu-icons/surgical-transportation-dashboard.svg',
        'title': 'Surgical Transportation Dashboard'
      },
      {
        'icon': 'assets/icons/menu-icons/incident-management-dashboard.svg',
        'title': 'Incident Management Dashboard'
      },
    ],
    // Submenus for Communications
    [
      {
        'icon': 'assets/icons/menu-icons/fax-dashboard.svg',
        'title': 'Fax Dashboard'
      },
      {
        'icon': 'assets/icons/menu-icons/external-file-upload.svg',
        'title': 'External Document Upload'
      },
    ],
    // Submenus for Reports
    [
      {
        'icon': 'assets/icons/menu-icons/asc-performance-report.svg',
        'title': 'ASC Performance Report'
      },
    ],
    // Submenus for Settings
    [
      {
        'icon': 'assets/icons/menu-icons/user-management.svg',
        'title': 'User Management'
      },
      {
        'icon': 'assets/icons/menu-icons/provider-work-schedules.svg',
        'title': 'Provider Work Schedules'
      },
      {
        'icon': 'assets/icons/menu-icons/manage-payors.svg',
        'title': 'Manage Payors'
      },
      {
        'icon': 'assets/icons/menu-icons/asc-performance-report.svg',
        'title': 'Manage Partner Organization'
      },
      {
        'icon': 'assets/icons/menu-icons/communication.svg',
        'title': 'Communication'
      },
      {
        'icon': 'assets/icons/menu-icons/application-menu.svg',
        'title': 'Application Menu'
      },
      {
        'icon': 'assets/icons/menu-icons/member-affiliation.svg',
        'title': 'Member affiliation'
      },
      {
        'icon': 'assets/icons/menu-icons/form-configuration.svg',
        'title': 'Forms Configuration'
      },
      {
        'icon': 'assets/icons/menu-icons/e-prescription.svg',
        'title': 'E-Prescription'
      },
    ],
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.secondaryColor,
      body: Container(
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
        ),
        width: 900,
        height: 474,
        child: Row(
          children: [
            SizedBox(
              width: 250,
              child: ListView.builder(
                itemCount: mainMenuItems.length,
                itemBuilder: (context, index) {
                  return ListTileTheme(
                    selectedColor: AppColor.textColorDark,
                    selectedTileColor: Colors.white,
                    tileColor: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Material(
                        elevation: _selectedMainMenuIndex == index ? 3 : 0,
                        shadowColor: Colors.black54,
                        borderRadius: BorderRadius.circular(10),
                        child: ListTile(
                          isThreeLine: true,
                          title: Text(
                            mainMenuItems[index],
                            style: TextStyle(
                              fontSize: 14,
                              color: _selectedMainMenuIndex == index
                                  ? AppColor.textColorDark
                                  : AppColor.textColorGrey,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          tileColor: _selectedMainMenuIndex == index
                              ? Colors.white
                              : AppColor.secondaryColor, // Default tile color
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                          subtitle: Text(_getMainMenuDescription(index)),
                          subtitleTextStyle: TextStyle(
                            fontSize: 12,
                            height: 1.4,
                            fontWeight: FontWeight.w300,
                            color: AppColor.textColorGrey,
                          ),
                          selected: _selectedMainMenuIndex == index,
                          hoverColor: Colors.white54,
                          onTap: () {
                            setState(() {
                              _selectedMainMenuIndex = index;
                            });
                          },
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(
              width: 10,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(4.0),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.white,
                  ),
                  child: GridView.builder(
                    padding: EdgeInsets.all(12),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2, // Maximum width of each grid item
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 0,
                      childAspectRatio:
                          4.5, // Change this value for different results
                    ),
                    itemCount: subMenuItems[_selectedMainMenuIndex].length,
                    itemBuilder: (context, index) {
                      if (index < subMenuItems[_selectedMainMenuIndex].length) {
                        final submenuItem =
                            subMenuItems[_selectedMainMenuIndex][index];

                        return Container(
                          padding: EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: TextButton(
                            style: TextButton.styleFrom(
                              overlayColor: AppColor.brandColor,
                              padding: EdgeInsets.all(12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: () {
                              Navigator.pop(context);

                              // Dynamically get the selected item based on the index
                              final selectedItem =
                                  subMenuItems[_selectedMainMenuIndex][index];
                              if (selectedItem.containsKey('page') &&
                                  selectedItem['page'] != null) {
                                widget.onNavigate(selectedItem[
                                    'page']); // Navigate to the selected page
                              } else {
                                // Handle cases where 'page' is not defined
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                        '${selectedItem['title']} page is not implemented yet.'),
                                  ),
                                );
                              }
                            },
                            child: Row(
                              children: [
                                SvgPicture.asset(
                                  submenuItem['icon']!,
                                  width: 28,
                                  height: 28,
                                  colorFilter: ColorFilter.mode(
                                      AppColor.menuIconColor, BlendMode.srcIn),
                                ),
                                SizedBox(width: 12),
                                Flexible(
                                  child: Text(
                                    softWrap: true,
                                    overflow: TextOverflow.visible,
                                    submenuItem['title']!,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: AppColor.textColorDark,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      } else {
                        // Return an empty container or handle the invalid index gracefully
                        return Container();
                      }
                    },
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  String _getMainMenuDescription(int index) {
    switch (index) {
      case 0:
        return 'Manage patient records, clinical visits, medical histories, and treatment data.';
      case 1:
        return 'Handle transcription, file uploads, and manage communication workflows.';
      case 2:
        return 'Generate and view reports related to patients, incidents, and transcriptions.';
      case 3:
        return 'Configure settings, user roles, and application menu for the platform.';
      default:
        return '';
    }
  }
}
