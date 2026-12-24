import 'package:ehr_application/pages/office_dashboard.dart';
import 'package:ehr_application/pages/provider_dashboard.dart';
import 'package:ehr_application/pages/virtual_office.dart';
import 'package:flutter/widgets.dart';


final List<List<Map<String, dynamic>>> subMenuItems = [
  // Submenus for EHR
  [
    {
      'icon': 'assets/icons/menu-icons/office-dashboard.svg',
      'title': 'Office Dashboard',
      'pageBuilder': () => const OfficeDashboard(),
    },
    {
      'icon': 'assets/icons/menu-icons/virtual-office.svg',
      'title': 'Virtual Office',
      'pageBuilder': () => const VirtualOffice(),
    },
    {
      'icon': 'assets/icons/menu-icons/provider-dashboard.svg',
      'title': 'Provider Dashboard',
      'pageBuilder': () => const ProviderDashboard(),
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
      'icon': 'assets/icons/menu-icons/manage-partner-organizations.svg',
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

String getTitle(int mainIndex, int subIndex) {
  return subMenuItems[mainIndex][subIndex]['title'];
}

String getMainMenuDescription(int index) {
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
