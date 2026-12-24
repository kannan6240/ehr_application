import 'dart:convert';

import 'package:data_table_2/data_table_2.dart';
import 'package:ehr_application/api_connection/api_connection.dart';
import 'package:ehr_application/api_connection/appointment_events.dart';
import 'package:ehr_application/elements/components/filter_dropdown.dart';
import 'package:ehr_application/elements/components/quick_appointment.dart';
import 'package:ehr_application/elements/ui_components/app_loading.dart';
import 'package:ehr_application/variables/constants.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:http/http.dart' as http;
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:like_button/like_button.dart';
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
  int? _sortColumnIndex;
  bool _sortAscending = true;
  List<Map<String, dynamic>> _allAppointments = [];
  bool isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _dataSource = CustomDataTableSource([], _updateSelectedCount);
    AppointmentEvents.refreshTrigger.addListener(_onAppointmentsChanged);
    _fetchData(); // Call the method to fetch data
  }

  void _onAppointmentsChanged() {
    _fetchData();
  }

  @override
  void dispose() {
    AppointmentEvents.refreshTrigger.removeListener(_onAppointmentsChanged);
    super.dispose();
  }

  Future<void> _fetchData() async {
    setState(() {
      isLoading = true;
      _errorMessage = null;
    });

    try {
      final cacheBuster = DateTime.now().millisecondsSinceEpoch;
      final response = await http.get(
        Uri.parse('${API.patientAppointment}?_t=$cacheBuster'),
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data is Map && data['success'] == true && data['appointments'] is List) {
          final List<dynamic> appointments = data['appointments'] as List<dynamic>;

          final List<Map<String, dynamic>> appointmentsList =
              List<Map<String, dynamic>>.from(
            appointments.map(
              (appointment) => Map<String, dynamic>.from(
                appointment as Map,
              ),
            ),
          );

          // Success Block
          setState(() {
            // Keep untouched copy
            _allAppointments = List<Map<String, dynamic>>.from(
              appointmentsList,
            );

            // Data currently displayed
            _dataSource = CustomDataTableSource(
              List<Map<String, dynamic>>.from(
                appointmentsList,
              ),
              _updateSelectedCount,
            );
            isLoading = false;
            _errorMessage = null;
          });
        } else {
          final message = (data is Map ? data['message'] : null)?.toString() ??
              'Unable to load appointments.';
          setState(() {
            isLoading = false;
            _errorMessage = message;
          });
          debugPrint('Error: $message');
        }
      } else {
        setState(() {
          isLoading = false;
          _errorMessage = 'Failed to fetch data (${response.statusCode})';
        });

        debugPrint(
          'Failed to fetch data: '
          '${response.statusCode}',
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
        _errorMessage = 'Failed to fetch appointments: $e';
      });

      debugPrint(
        'Exception caught: $e',
      );
    }
  }

  void _updateSelectedCount(int count) {
    setState(() => _selectedRowCount = count);
  }

  void _clearSelectedRows() {
    setState(() => _dataSource.clearSelection());
  }

  void _sort(
    String Function(Map<String, dynamic> row) getField,
    int columnIndex,
    bool ascending,
  ) {
    _dataSource.sort(
      getField,
      ascending,
    );

    setState(() {
      _sortColumnIndex = columnIndex;
      _sortAscending = ascending;
    });
  }

  void _sortNumber(
    num Function(Map<String, dynamic> row) getField,
    int columnIndex,
    bool ascending,
  ) {
    _dataSource.sortNumber(
      getField,
      ascending,
    );

    setState(() {
      _sortColumnIndex = columnIndex;
      _sortAscending = ascending;
    });
  }

  static DateTime _parseSortableDate(String raw) {
    final value = raw.trim();
    if (value.isEmpty) return DateTime.fromMillisecondsSinceEpoch(0);
    final iso = DateTime.tryParse(value);
    if (iso != null) return iso;

    final slashOrDash = value.split(RegExp(r'[-/]'));
    if (slashOrDash.length == 3) {
      final a = int.tryParse(slashOrDash[0]);
      final b = int.tryParse(slashOrDash[1]);
      final c = int.tryParse(slashOrDash[2].split(' ').first);
      if (a != null && b != null && c != null) {
        if (c > 31) {
          // dd-MM-yyyy or MM-dd-yyyy -> prefer dd-MM-yyyy when a > 12
          final day = a > 12 ? a : b;
          final month = a > 12 ? b : a;
          return DateTime(c, month, day);
        }
      }
    }
    return DateTime.fromMillisecondsSinceEpoch(0);
  }

  static int _parseSortableMinutes(String raw) {
    final value = raw.trim().toUpperCase();
    if (value.isEmpty) return -1;
    final parts = value.replaceAll(RegExp(r'[^0-9:]'), '').split(':');
    if (parts.length < 2) return -1;
    var hour = int.tryParse(parts[0]) ?? 0;
    final minute = int.tryParse(parts[1]) ?? 0;
    if (value.contains('PM') && hour < 12) hour += 12;
    if (value.contains('AM') && hour == 12) hour = 0;
    return hour * 60 + minute;
  }

  void _sortDate(
    String Function(Map<String, dynamic> row) getField,
    int columnIndex,
    bool ascending,
  ) {
    _sortNumber(
      (row) => _parseSortableDate(getField(row)).millisecondsSinceEpoch,
      columnIndex,
      ascending,
    );
  }

  void _sortTime(
    String Function(Map<String, dynamic> row) getField,
    int columnIndex,
    bool ascending,
  ) {
    _sortNumber(
      (row) => _parseSortableMinutes(getField(row)),
      columnIndex,
      ascending,
    );
  }

  void _applyFilters(
    String? provider,
    String? location,
    String? favorite,
  ) {
    List<Map<String, dynamic>> filtered = List<Map<String, dynamic>>.from(
      _allAppointments,
    );

    // PROVIDER
    if (provider != null && provider.isNotEmpty) {
      filtered = filtered.where((row) {
        final providerName = (row['provider_name'] ?? '').toString().trim().toLowerCase();

        return providerName == provider.trim().toLowerCase();
      }).toList();
    }

    // LOCATION (or favorite fallback when location not explicitly picked)
    final effectiveLocation =
        (location != null && location.isNotEmpty) ? location : favorite;
    if (effectiveLocation != null && effectiveLocation.isNotEmpty) {
      filtered = filtered.where((row) {
        final rowLocation = (row['location'] ?? '').toString().trim().toLowerCase();

        return rowLocation == effectiveLocation.trim().toLowerCase();
      }).toList();
    }

    setState(() {
      _dataSource = CustomDataTableSource(
        filtered,
        _updateSelectedCount,
      );

      _selectedRowCount = 0;

      // Reset sort indicator after filtering
      _sortColumnIndex = null;
      _sortAscending = true;
    });

    // Return to first page
    _paginatorController.goToFirstPage();
  }

  void _clearFilters() {
    setState(() {
      _dataSource = CustomDataTableSource(
        List<Map<String, dynamic>>.from(
          _allAppointments,
        ),
        _updateSelectedCount,
      );

      _selectedRowCount = 0;

      _sortColumnIndex = null;
      _sortAscending = true;
    });

    _paginatorController.goToFirstPage();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        FilterBar(
          selectedRowCount: _selectedRowCount,
          onClearSelection: _clearSelectedRows,
          onApplyFilter: _applyFilters,
          onClearFilter: _clearFilters,
          onRefresh: _fetchData,
        ),
        Padding(
          padding: const EdgeInsets.only(top: 48),
          child: PaginatedDataTable2(
            sortColumnIndex: _sortColumnIndex,
            sortAscending: _sortAscending,
            columns: _columns,
            source: _dataSource,
            rowsPerPage: _rowsPerPage,
            columnSpacing: 24,
            horizontalMargin: 24,
            headingRowHeight: 36,
            minWidth: 4000,
            autoRowsToHeight: false,
            wrapInCard: false,
            availableRowsPerPage: const [10, 20, 30, 40, 50],
            controller: _paginatorController,
            headingRowColor: WidgetStateColor.resolveWith((_) => Colors.blueGrey[50]!),
            isHorizontalScrollBarVisible: true,
            isVerticalScrollBarVisible: true,
            fit: FlexFit.tight,
            onRowsPerPageChanged: (value) {
              if (value != null) {
                setState(() {
                  _rowsPerPage = value;
                });
              }
            },
            initialFirstRowIndex: 0,
            onPageChanged: (rowIndex) {},
            datarowCheckboxTheme: primaryTheme.checkboxTheme,
            headingCheckboxTheme: primaryTheme.checkboxTheme,
            border: TableBorder(
              top: BorderSide(color: Colors.grey[300]!),
              right: BorderSide(color: Colors.grey[300]!),
              left: BorderSide(color: Colors.grey[300]!),
              bottom: BorderSide(color: Colors.grey[300]!),
              verticalInside: BorderSide(color: Colors.grey[200]!),
              horizontalInside: BorderSide(color: Colors.grey[300]!, width: 1),
            ),
          ),
        ),
        if (_errorMessage != null && !isLoading)
          Positioned.fill(
            top: 48,
            child: Container(
              color: Colors.white.withValues(alpha: 0.92),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _errorMessage!,
                      style: const TextStyle(color: Colors.red, fontSize: 14),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _fetchData,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        if (isLoading)
          Positioned.fill(
            top: 48,
            child: Container(
              color: Colors.white.withValues(alpha: 0.85),
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 400,
                      height: 400,
                      child: AppLoading(
                      ),
                    ),
                    SizedBox(height: 20),
                    Text(
                      "Loading appointments...",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  List<DataColumn> get _columns => [
        DataColumn2(
          label: const Text('Case #'),
          fixedWidth: 90,
          numeric: true,
          onSort: (columnIndex, ascending) {
            _sortNumber(
              (row) =>
                  int.tryParse(
                    (row['patient_id'] ?? '0').toString(),
                  ) ??
                  0,
              columnIndex,
              ascending,
            );
          },
        ),

        DataColumn2(
          label: const Text('Patient Name'),
          size: ColumnSize.L,
          onSort: (columnIndex, ascending) {
            _sort(
              (row) => '${row['patient_first_name'] ?? ''} ${row['patient_last_name'] ?? ''}',
              columnIndex,
              ascending,
            );
          },
        ),

        DataColumn2(
          label: const Text('Date of birth'),
          size: ColumnSize.M,
          onSort: (columnIndex, ascending) {
            _sortDate(
              (row) => (row['patient_dob'] ?? '').toString(),
              columnIndex,
              ascending,
            );
          },
        ),

        DataColumn2(
          label: const Text('Gender'),
          size: ColumnSize.S,
          onSort: (columnIndex, ascending) {
            _sort(
              (row) => (row['patient_gender'] ?? '').toString(),
              columnIndex,
              ascending,
            );
          },
        ),

        DataColumn2(
          label: const Text('Cell Number'),
          onSort: (columnIndex, ascending) {
            _sort(
              (row) => (row['patient_cell_num'] ?? '').toString(),
              columnIndex,
              ascending,
            );
          },
        ),

        DataColumn2(
          label: const Text('Home Number'),
          onSort: (columnIndex, ascending) {
            _sort(
              (row) => (row['patient_home_num'] ?? '').toString(),
              columnIndex,
              ascending,
            );
          },
        ),

        DataColumn2(
          label: const Text('Work Number'),
          onSort: (columnIndex, ascending) {
            _sort(
              (row) => (row['patient_work_num'] ?? '').toString(),
              columnIndex,
              ascending,
            );
          },
        ),

        DataColumn2(
          label: const Text('Email Address'),
          onSort: (columnIndex, ascending) {
            _sort(
              (row) => (row['patient_email'] ?? '').toString().toLowerCase(),
              columnIndex,
              ascending,
            );
          },
        ),

        DataColumn2(
          label: const Text('Authorization'),
          onSort: (columnIndex, ascending) {
            _sort(
              (row) => (row['patient_auth'] ?? '').toString(),
              columnIndex,
              ascending,
            );
          },
        ),

        DataColumn2(
          label: const Text('Case Type'),
          onSort: (columnIndex, ascending) {
            _sort(
              (row) => (row['case_type'] ?? '').toString().toLowerCase(),
              columnIndex,
              ascending,
            );
          },
        ),

        DataColumn2(
          label: const Text('Incident Type'),
          onSort: (columnIndex, ascending) {
            _sort(
              (row) => (row['incident_type'] ?? '').toString().toLowerCase(),
              columnIndex,
              ascending,
            );
          },
        ),

        DataColumn2(
          label: const Text('Date of Incident'),
          onSort: (columnIndex, ascending) {
            _sortDate(
              (row) => (row['date_of_incident'] ?? '').toString(),
              columnIndex,
              ascending,
            );
          },
        ),

        DataColumn2(
          label: const Text('Provider'),
          onSort: (columnIndex, ascending) {
            _sort(
              (row) => (row['provider_name'] ?? '').toString(),
              columnIndex,
              ascending,
            );
          },
        ),

        DataColumn2(
          label: const Text('Appointment Type'),
          onSort: (columnIndex, ascending) {
            _sort(
              (row) => (row['appointment_type'] ?? '').toString().toLowerCase(),
              columnIndex,
              ascending,
            );
          },
        ),

        DataColumn2(
          label: const Text('Appointment Date'),
          onSort: (columnIndex, ascending) {
            _sortDate(
              (row) => (row['appointment_date'] ?? '').toString(),
              columnIndex,
              ascending,
            );
          },
        ),

        DataColumn2(
          label: const Text('Appointment time'),
          onSort: (columnIndex, ascending) {
            _sortTime(
              (row) => (row['appointment_time'] ?? '').toString(),
              columnIndex,
              ascending,
            );
          },
        ),

        DataColumn2(
          label: const Text('Reason of Visit'),
          onSort: (columnIndex, ascending) {
            _sort(
              (row) => (row['reason_of_visit'] ?? '').toString().toLowerCase(),
              columnIndex,
              ascending,
            );
          },
        ),

        DataColumn2(
          label: const Text('Appointment Memo'),
          onSort: (columnIndex, ascending) {
            _sort(
              (row) => (row['appointment_memo'] ?? '').toString().toLowerCase(),
              columnIndex,
              ascending,
            );
          },
        ),

        DataColumn2(
          label: const Text('Appointment Status'),
          onSort: (columnIndex, ascending) {
            _sort(
              (row) => (row['appointment_status'] ?? '').toString().toLowerCase(),
              columnIndex,
              ascending,
            );
          },
        ),

        DataColumn2(
          label: const Text('Dictation Status'),
          onSort: (columnIndex, ascending) {
            _sort(
              (row) => (row['dictation_status'] ?? '').toString().toLowerCase(),
              columnIndex,
              ascending,
            );
          },
        ),

        DataColumn2(
          label: const Text('Superbill Status'),
          onSort: (columnIndex, ascending) {
            _sort(
              (row) => (row['superbill_status'] ?? '').toString().toLowerCase(),
              columnIndex,
              ascending,
            );
          },
        ),

        DataColumn2(
          label: const Text('Created By'),
          onSort: (columnIndex, ascending) {
            _sort(
              (row) => (row['created_by'] ?? '').toString().toLowerCase(),
              columnIndex,
              ascending,
            );
          },
        ),

        DataColumn2(
          label: const Text('Created On'),
          onSort: (columnIndex, ascending) {
            _sortDate(
              (row) => (row['created_on'] ?? '').toString(),
              columnIndex,
              ascending,
            );
          },
        ),

        DataColumn2(
          label: const Text('Last Modified By'),
          onSort: (columnIndex, ascending) {
            _sort(
              (row) => (row['last_modified_by'] ?? '').toString().toLowerCase(),
              columnIndex,
              ascending,
            );
          },
        ),

        DataColumn2(
          label: const Text('Last Modified On'),
          onSort: (columnIndex, ascending) {
            _sortDate(
              (row) => (row['last_modified_on'] ?? '').toString(),
              columnIndex,
              ascending,
            );
          },
        ),

        // Actions doesn't need sorting
        const DataColumn2(
          label: Text('Actions'),
        ),
      ];
}

class CustomDataTableSource extends DataTableSource {
  final List<Map<String, dynamic>> _fullData;
  final Function(int) onSelectionChanged;
  final Set<int> _selectedRows = {};

  CustomDataTableSource(this._fullData, this.onSelectionChanged);

  int get totalRows => _fullData.length;

  void clearSelection() {
    _selectedRows.clear();
    onSelectionChanged(0);
    notifyListeners();
  }

  void sort(
    String Function(Map<String, dynamic> row) getField,
    bool ascending,
  ) {
    _fullData.sort((a, b) {
      final aValue = getField(a).toLowerCase();
      final bValue = getField(b).toLowerCase();

      if (ascending) {
        return aValue.compareTo(bValue);
      } else {
        return bValue.compareTo(aValue);
      }
    });

    notifyListeners();
  }

  void sortNumber(
    num Function(Map<String, dynamic> row) getField,
    bool ascending,
  ) {
    _fullData.sort((a, b) {
      final aValue = getField(a);
      final bValue = getField(b);

      return ascending ? aValue.compareTo(bValue) : bValue.compareTo(aValue);
    });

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
            DataCell(
              Text(
                (_fullData[index]['patient_id'] ?? '').toString(),
              ),
            ), // assuming `case_number` is the field name
            DataCell(Text('${_fullData[index]['patient_first_name'] ?? ''} ${_fullData[index]['patient_last_name'] ?? ''}'.trim())),
            DataCell(Text((_fullData[index]['patient_dob'] ?? '').toString())),
            DataCell(Text((_fullData[index]['patient_gender'] ?? '').toString())),
            DataCell(Text((_fullData[index]['patient_cell_num'] ?? '').toString())),
            DataCell(Text((_fullData[index]['patient_home_num'] ?? '').toString())),
            DataCell(Text((_fullData[index]['patient_work_num'] ?? '').toString())),
            DataCell(Text((_fullData[index]['patient_email'] ?? '').toString())),
            DataCell(Text((_fullData[index]['patient_auth'] ?? '').toString())),
            DataCell(Text((_fullData[index]['case_type'] ?? '').toString())),
            DataCell(Text((_fullData[index]['incident_type'] ?? '').toString())),
            DataCell(Text((_fullData[index]['date_of_incident'] ?? '').toString())),
            DataCell(Text((_fullData[index]['provider_name'] ?? '').toString())),
            DataCell(Text((_fullData[index]['appointment_type'] ?? '').toString())),
            DataCell(Text((_fullData[index]['appointment_date'] ?? '').toString())),
            DataCell(Text((_fullData[index]['appointment_time'] ?? '').toString())),
            DataCell(Text((_fullData[index]['reason_of_visit'] ?? '').toString())),
            DataCell(Text((_fullData[index]['appointment_memo'] ?? '').toString())),
            DataCell(Text((_fullData[index]['appointment_status'] ?? '').toString())),
            DataCell(Text((_fullData[index]['dictation_status'] ?? '').toString())),
            DataCell(Text((_fullData[index]['superbill_status'] ?? '').toString())),
            DataCell(Text((_fullData[index]['created_by'] ?? '').toString())),
            DataCell(Text((_fullData[index]['created_on'] ?? '').toString())),
            DataCell(Text((_fullData[index]['last_modified_by'] ?? '').toString())),
            DataCell(Text((_fullData[index]['last_modified_on'] ?? '').toString())),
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
                    '/episode_activity_statement',
                    parameters: {
                      'patient_id': patientId.toString(),
                      'from': '/provider-dashboard',
                    },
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
  final Function(
    String? provider,
    String? location,
    String? favorite,
  ) onApplyFilter;

  final VoidCallback onClearFilter;
  final VoidCallback onRefresh;

  const FilterBar({
    super.key,
    required this.selectedRowCount,
    required this.onClearSelection,
    required this.onApplyFilter,
    required this.onClearFilter,
    required this.onRefresh,
  });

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
                onApply: (
                  provider,
                  location,
                  favorite,
                ) {
                  onApplyFilter(
                    provider,
                    location,
                    favorite,
                  );
                },
                onClear: () {
                  onClearFilter();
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
                tooltip: 'Refresh Appointments',
                constraints: const BoxConstraints(
                  maxHeight: 48,
                  maxWidth: 48,
                ),
                style: primaryTheme.iconButtonTheme.style,
                iconSize: 18,
                onPressed: onRefresh,
                icon: const Icon(IconsaxPlusLinear.refresh),
              ),
              const SizedBox(width: 16),
              IconButton(
                tooltip: 'Print Schedule',
                constraints: const BoxConstraints(
                  maxHeight: 48,
                  maxWidth: 48,
                ),
                style: primaryTheme.iconButtonTheme.style,
                iconSize: 18,
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Use browser print (Ctrl+P) to print the current table.',
                      ),
                    ),
                  );
                },
                icon: const Icon(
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
