import 'dart:convert';

import 'package:data_table_2/data_table_2.dart';
import 'package:ehr_application/api_connection/api_connection.dart';
import 'package:ehr_application/elements/components/filter_dropdown.dart';
import 'package:ehr_application/elements/components/quick_appointment.dart';
import 'package:ehr_application/variables/constants.dart';
import 'package:figma_squircle_updated/figma_squircle.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:http/http.dart' as http;
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:like_button/like_button.dart';
import 'package:web/web.dart' as web;
import 'package:get/get.dart';

class ProviderDashboard extends StatefulWidget {
  const ProviderDashboard({super.key});

  @override
  State<ProviderDashboard> createState() => _ProviderDashboardState();
}

class _ProviderDashboardState extends State<ProviderDashboard> {
  final PaginatorController _paginatorController = PaginatorController();
  int _rowsPerPage = 20;
  int _selectedRowCount = 0;
  late CustomDataTableSource _dataSource;

  @override
  void initState() {
    super.initState();
    _dataSource = CustomDataTableSource([], _updateSelectedCount, _onRowTap);
    _fetchData(); // Call the method to fetch data
  }

  Future<void> _fetchData() async {
    try {
      final response = await http.get(Uri.parse(API.patientAppointment));
      //debugPrint('Response status: ${response.statusCode}');
      //debugPrint('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          final List<dynamic> appointments = data['appointments'];
          final List<Map<String, dynamic>> appointmentsList =
              List<Map<String, dynamic>>.from(appointments.map((appointment) => Map<String, dynamic>.from(appointment)));
          setState(() {
            _dataSource = CustomDataTableSource(appointmentsList, _updateSelectedCount, _onRowTap);
          });
          //debugPrint('Data fetched successfully');
        } else {
          debugPrint('Error: ${data['message']}');
        }
      } else {
        debugPrint('Failed to fetch data: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Exception caught: $e');
    }
  }

  void _updateSelectedCount(int count) {
    setState(() => _selectedRowCount = count);
  }

  void _clearSelectedRows() {
    setState(() => _dataSource.clearSelection());
  }

  void _onRowTap(int rowIndex) {
    web.window.open(
      '/episode_activity_statement?rowIndex=$rowIndex',
      '_blank',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        FilterBar(
          selectedRowCount: _selectedRowCount,
          onClearSelection: _clearSelectedRows,
        ),
        Padding(
          padding: const EdgeInsets.only(top: 48),
          child: PaginatedDataTable2(
            columns: _columns,
            source: _dataSource,
            rowsPerPage: _rowsPerPage,
            columnSpacing: 20,
            horizontalMargin: 24,
            headingRowHeight: 48,
            minWidth: 4000,
            autoRowsToHeight: false,
            wrapInCard: false,
            availableRowsPerPage: [10, 20, 30, 40, 50],
            controller: _paginatorController,
            headingRowColor: WidgetStateColor.resolveWith((_) => Colors.blueGrey[50]!),
            isHorizontalScrollBarVisible: true,
            isVerticalScrollBarVisible: true,
            fit: FlexFit.tight,
            onRowsPerPageChanged: (value) {
              _rowsPerPage = value!;
            },
            initialFirstRowIndex: 0,
            onPageChanged: (rowIndex) {
              //print(rowIndex / _rowsPerPage);
            },
            datarowCheckboxTheme: primaryTheme.checkboxTheme,
            headingCheckboxTheme: primaryTheme.checkboxTheme,
            border: TableBorder(
              top: BorderSide(color: Colors.grey[300]!),
              right: BorderSide(color: Colors.grey[300]!),
              left: BorderSide(color: Colors.grey[300]!),
              bottom: BorderSide(color: Colors.grey[300]!),
              verticalInside: BorderSide(color: Colors.grey[200]!),
              horizontalInside: BorderSide(color: Colors.grey[300]!, width: 1),
              borderRadius: SmoothBorderRadius.all(
                SmoothRadius(cornerRadius: 12, cornerSmoothing: .6),
              ),
            ),
          ),
        ),
      ],
    );
  }

  List<DataColumn> get _columns => [
        DataColumn2(
          label: Text('Case #'),
          fixedWidth: 70,
        ),
        DataColumn2(label: Text('Patient Name'), size: ColumnSize.L),
        DataColumn2(label: Text('Date of birth'), size: ColumnSize.M),
        DataColumn2(label: Text('Gender'), size: ColumnSize.S),
        DataColumn2(label: Text('Cell Number')),
        DataColumn2(label: Text('Home Number')),
        DataColumn2(label: Text('Work Number')),
        DataColumn2(label: Text('Email Address')),
        DataColumn2(label: Text('Authorization')),
        DataColumn2(label: Text('Case Type')),
        DataColumn2(label: Text('Incident Type')),
        DataColumn2(label: Text('Date of Incident')),
        DataColumn2(label: Text('Provider')),
        DataColumn2(label: Text('Appointment Type')),
        DataColumn2(label: Text('Appointment Date')),
        DataColumn2(label: Text('Appointment time')),
        DataColumn2(label: Text('Reason of Visit')),
        DataColumn2(label: Text('Appointment Memo')),
        DataColumn2(label: Text('Appointment Status')),
        DataColumn2(label: Text('Dictation Status')),
        DataColumn2(label: Text('Superbill Status')),
        DataColumn2(label: Text('Created By')),
        DataColumn2(label: Text('Created On')),
        DataColumn2(label: Text('Last Modified By')),
        DataColumn2(label: Text('Last Modified On')),
        DataColumn2(label: Text('Actions')),
      ];
}

class CustomDataTableSource extends DataTableSource {
  final List<Map<String, dynamic>> _fullData;
  final Function(int) onSelectionChanged;
  final Set<int> _selectedRows = {};
  final Function(int) onRowTap;

  CustomDataTableSource(this._fullData, this.onSelectionChanged, this.onRowTap);

  int get totalRows => _fullData.length;

  void clearSelection() {
    _selectedRows.clear();
    onSelectionChanged(0);
    notifyListeners();
  }

  @override
  DataRow? getRow(int index) => index >= totalRows
      ? null
      : DataRow(
          selected: _selectedRows.contains(index),
          onSelectChanged: (selected) {
            selected == true ? _selectedRows.add(index) : _selectedRows.remove(index);
            onSelectionChanged(_selectedRows.length);
            notifyListeners();
          },
          cells: [
            DataCell(Text((index + 1).toString())), // assuming `case_number` is the field name
            DataCell(Text('${_fullData[index]['patient_first_name'] ?? ''} ${_fullData[index]['patient_last_name'] ?? ''}')),
            DataCell(Text(_fullData[index]['patient_dob'])),
            DataCell(Text(_fullData[index]['patient_gender'])),
            DataCell(Text(_fullData[index]['patient_cell_num'])),
            DataCell(Text(_fullData[index]['patient_home_num'])),
            DataCell(Text(_fullData[index]['patient_work_num'])),
            DataCell(Text(_fullData[index]['patient_email'])),
            DataCell(Text(_fullData[index]['patient_auth'])),
            DataCell(Text(_fullData[index]['case_type'])),
            DataCell(Text(_fullData[index]['incident_type'])),
            DataCell(Text(_fullData[index]['date_of_incident'])),
            DataCell(Text(_fullData[index]['provider_name'])),
            DataCell(Text(_fullData[index]['appointment_type'])),
            DataCell(Text(_fullData[index]['appointment_date'])),
            DataCell(Text(_fullData[index]['appointment_time'])),
            DataCell(Text(_fullData[index]['reason_of_visit'])),
            DataCell(Text(_fullData[index]['appointment_memo'])),
            DataCell(Text(_fullData[index]['appointment_status'] ?? '')),
            DataCell(Text(_fullData[index]['dictation_status'] ?? '')),
            DataCell(Text(_fullData[index]['superbill_status'] ?? '')),
            DataCell(Text(_fullData[index]['created_by'] ?? '')),
            DataCell(Text(_fullData[index]['created_on'] ?? '')),
            DataCell(Text(_fullData[index]['last_modified_by'] ?? '')),
            DataCell(Text(_fullData[index]['last_modified_on'] ?? '')),
            DataCell(
              IconButton(
                icon: const Icon(Icons.open_in_new),
                onPressed: () {
                  final patientId = _fullData[index]['patient_id'];

                  if (patientId == null) {
                    debugPrint('No patient ID found');
                    return;
                  }

                  Get.toNamed(
                    '/episode_activity_statement?patient_id=$patientId',
                  );
                },
              ),
            ),
          ],
        );

  @override
  bool get isRowCountApproximate => false;
  @override
  int get rowCount => totalRows;
  @override
  int get selectedRowCount => _selectedRows.length;
}

class FilterBar extends StatelessWidget {
  final int selectedRowCount;
  final VoidCallback onClearSelection;
  const FilterBar({super.key, required this.selectedRowCount, required this.onClearSelection});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      color: AppColor.secondaryColor,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              FilterDropdownButton(
                label: 'Filter',
                icon: SvgPicture.asset(
                  'assets/icons/filter-list.svg',
                  colorFilter: ColorFilter.mode(AppColor.menuIconColor, BlendMode.srcIn),
                  width: 20,
                  height: 20,
                ),
                dropdownTitle: 'Filter',
                dropdownItems: [
                  'HEASC @ 54 Dean',
                  'Bronx Cabatu',
                  'West New York',
                  'Staten Island',
                  'HEMA Astoria',
                ],
                onItemSelected: (selectedValue) {
                  debugPrint('Selected location: $selectedValue');
                },
                onApply: (widget) {
                  Navigator.pop(context);
                },
              ),
              SizedBox(
                width: 16,
              ),
              if (selectedRowCount > 0)
                Chip(
                  label: Text('$selectedRowCount item${selectedRowCount > 1 ? 's' : ''} selected'),
                  onDeleted: onClearSelection,
                  labelStyle: TextStyle(
                    color: AppColor.textColorDark,
                    fontSize: 12,
                  ),
                  shape: primaryTheme.chipTheme.shape,
                  backgroundColor: primaryTheme.chipTheme.backgroundColor,
                  visualDensity: VisualDensity(horizontal: -4, vertical: -2),
                  deleteIcon: Icon(Icons.cancel),
                  deleteIconColor: primaryTheme.chipTheme.deleteIconColor,
                ),
            ],
          ),
          Row(
            children: [
              LikeButton(
                  likeBuilder: (isLiked) => Icon(
                        isLiked ? IconsaxPlusBold.heart : IconsaxPlusLinear.heart,
                        color: isLiked ? Colors.redAccent : Colors.grey,
                      )),
              const SizedBox(width: 16),
              const QuickAppointment(),
              const SizedBox(width: 16),
              IconButton(
                  constraints: BoxConstraints(
                    maxHeight: 48,
                    maxWidth: 48,
                  ),
                  style: primaryTheme.iconButtonTheme.style,
                  iconSize: 18,
                  onPressed: () {},
                  icon: const Icon(IconsaxPlusLinear.setting_2)),
              const SizedBox(width: 16),
              IconButton(
                constraints: BoxConstraints(
                  maxHeight: 48,
                  maxWidth: 48,
                ),
                style: primaryTheme.iconButtonTheme.style,
                iconSize: 18,
                onPressed: () {},
                icon: Icon(
                  IconsaxPlusLinear.printer,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
