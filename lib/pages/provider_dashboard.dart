import 'package:data_table_2/data_table_2.dart';
import 'package:ehr_application/elements/components/filter_dropdown.dart';
import 'package:ehr_application/elements/components/quick_appointment.dart';
import 'package:ehr_application/variables/constants.dart';
import 'package:figma_squircle_updated/figma_squircle.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:like_button/like_button.dart';
import 'dart:html' as html;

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
    _dataSource =
        CustomDataTableSource(_generateData(), _updateSelectedCount, _onRowTap);
  }

  void _updateSelectedCount(int count) {
    setState(() => _selectedRowCount = count);
  }

  void _clearSelectedRows() {
    setState(() => _dataSource.clearSelection());
  }

  // ✅ Open `EpisodeActivityStatement` in a new tab
  void _onRowTap(int rowIndex) {
    html.window.open(
      '/episode_activity_statement?rowIndex=$rowIndex', // ✅ Opens in new tab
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
            minWidth: 3000,
            autoRowsToHeight: false,
            wrapInCard: false,
            availableRowsPerPage: [10, 20, 30, 40, 50],
            controller: _paginatorController,
            headingRowColor:
                WidgetStateColor.resolveWith((_) => Colors.grey[200]!),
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
        for (var label in [
          'Patient Name',
          'Case Type',
          'Case #',
          'Location',
          'Practice',
          'Provider',
          'Type',
          'Date',
          'Status',
          'Dictation Status',
          'Superbill Status',
          'Created By',
          'Created On',
          'Last Modified By',
          'Last Modified On',
          'Auth Status',
          'Time',
          'Date of Birth',
          'Actions'
        ])
          DataColumn(label: Text(label))
      ];

  List<List<String>> _generateData() => List.generate(
      1000,
      (rowIndex) =>
          List.generate(19, (colIndex) => 'Row $rowIndex, Cell $colIndex'));
}

class CustomDataTableSource extends DataTableSource {
  final List<List<String>> _fullData;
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
            selected == true
                ? _selectedRows.add(index)
                : _selectedRows.remove(index);
            onSelectionChanged(_selectedRows.length);
            notifyListeners();
          },
          cells: _fullData[index]
              .map(
                (cell) => DataCell(
                  Text(cell),
                  onTap: () {
                    onRowTap(index);
                    final url = '/episode_activity_statement?row=$index';
                    html.window.open(url, '_blank');
                  },
                ),
              )
              .toList(),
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
  const FilterBar(
      {super.key,
      required this.selectedRowCount,
      required this.onClearSelection});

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
                  colorFilter:
                      ColorFilter.mode(AppColor.menuIconColor, BlendMode.srcIn),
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
                  label: Text(
                      '$selectedRowCount item${selectedRowCount > 1 ? 's' : ''} selected'),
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
                        isLiked
                            ? IconsaxPlusBold.heart
                            : IconsaxPlusLinear.heart,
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
              IconButton(
                  constraints: BoxConstraints(
                    maxHeight: 48,
                    maxWidth: 48,
                  ),
                  style: primaryTheme.iconButtonTheme.style,
                  iconSize: 18,
                  onPressed: () {},
                  icon: const Icon(IconsaxPlusLinear.printer)),
            ],
          ),
        ],
      ),
    );
  }
}
